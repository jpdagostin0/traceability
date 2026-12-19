//! Retimes a video's captions onto a scene that ports it: a skeleton
//! `narration.vtt` for an adapted chapter.
//!
//! The scene marks where each ported part starts in the video with
//! `scene:section(name, { source = seconds })` (`t.timeline.sections`). Every
//! caption cue in a section's stretch of the video is moved, stretched
//! linearly, onto that section's stretch of the scene. Cues that break a
//! sentence are joined (up to 200 characters), music and caption notes
//! dropped, and captions after `--end` (outros) left out.
//!
//! cargo run -p pipeline-script --example narrate -- <scene.lua> <captions.vtt> [--end <seconds>]

use std::path::{Path, PathBuf};

use pipeline_script::{Files, Runtime};

/// Longest cue text, as the narration check allows.
const MAX_CUE: usize = 200;
/// Fastest speech the check allows in adapted chapters
/// (`adaptedWordsPerSecond` in web/src/narration/vtt.ts).
const MAX_RATE: f64 = 4.5;

#[derive(Clone, Debug)]
struct Cue {
    start: f64,
    end: f64,
    text: String,
}

fn main() {
    let mut args = std::env::args().skip(1);
    let mut positional = Vec::new();
    let mut end_at = f64::INFINITY;
    while let Some(arg) = args.next() {
        if arg == "--end" {
            end_at = args
                .next()
                .and_then(|s| s.parse().ok())
                .expect("seconds after --end");
        } else {
            positional.push(PathBuf::from(arg));
        }
    }
    let [scene, captions] = positional.as_slice() else {
        eprintln!("usage: narrate <scene.lua> <captions.vtt> [--end <seconds>]");
        std::process::exit(2);
    };
    let source = std::fs::read_to_string(scene).expect("the scene");
    let mut runtime = Runtime::new();
    runtime.set_files(project_files(scene.parent().unwrap_or(Path::new("."))));
    runtime
        .load(&source)
        .unwrap_or_else(|e| panic!("the scene loads: {e}"));
    let config = &runtime.info().expect("a loaded scene").config;
    // (scene time, video time) at each section start with a source, then the ends.
    let mut anchors: Vec<(f64, f64)> = config
        .sections
        .iter()
        .filter_map(|s| s.source.map(|v| (s.time, v)))
        .collect();
    if anchors.is_empty() {
        eprintln!("the scene has no sections with a `source` time");
        std::process::exit(1);
    }
    let cues = read_vtt(&std::fs::read_to_string(captions).expect("the captions"));
    let video_end = cues.iter().map(|c| c.end).fold(0.0, f64::max).min(end_at);
    anchors.push((config.duration, video_end));

    let mut out: Vec<Cue> = Vec::new();
    for cue in cues {
        if cue.start >= end_at || cue.start < anchors[0].1 {
            continue;
        }
        let text = clean(&cue.text);
        if text.is_empty() {
            continue;
        }
        let k = anchors
            .windows(2)
            .position(|w| cue.start >= w[0].1 && cue.start < w[1].1)
            .unwrap_or(anchors.len() - 2);
        let (a, b) = (anchors[k], anchors[k + 1]);
        let map = |v: f64| a.0 + (v - a.1) * (b.0 - a.0) / (b.1 - a.1).max(1e-9);
        let start = map(cue.start);
        let end = map(cue.end.min(b.1)).min(b.0);
        match out.last_mut() {
            Some(last)
                if !ends_sentence(&last.text) && last.text.len() + 1 + text.len() <= MAX_CUE =>
            {
                last.end = end;
                last.text = format!("{} {text}", last.text);
            }
            _ => out.push(Cue { start, end, text }),
        }
    }
    // No overlaps: a cue ends where the next starts at the latest.
    for i in 1..out.len() {
        let next = out[i].start;
        if out[i - 1].end > next {
            out[i - 1].end = next;
        }
    }
    // A section shorter than the video's squeezes its cues: a cue too fast
    // takes the gap before the next one; any still too fast are reported
    // (lengthen that part's waits, or rerun after the scene changes).
    for i in 0..out.len() {
        let limit = out.get(i + 1).map_or(config.duration, |c| c.start);
        let cue = &mut out[i];
        let words = cue.text.split_whitespace().count() as f64;
        // A little over, so millisecond stamps round to a legal rate.
        let needed = cue.start + words / MAX_RATE + 0.05;
        if cue.end < needed {
            cue.end = needed.min(limit);
        }
        if cue.end - cue.start < words / MAX_RATE - 1e-6 {
            eprintln!(
                "{}: {:.1} words per second, at most {MAX_RATE}: {}",
                stamp(cue.start),
                words / (cue.end - cue.start),
                cue.text
            );
        }
    }
    println!("WEBVTT");
    for cue in out.iter().filter(|c| c.end > c.start) {
        println!(
            "\n{} --> {}\n{}",
            stamp(cue.start),
            stamp(cue.end),
            cue.text
        );
    }
}

/// The cues of a WebVTT file (header, notes and cue settings skipped).
/// YouTube's rolling automatic captions (inline `<c>` word timings; each
/// cue repeats the line before the new one, between 10 ms cues holding the
/// old line) become one cue per new line.
fn read_vtt(source: &str) -> Vec<Cue> {
    let rolling = source.contains("<c>");
    let mut cues = Vec::new();
    for block in source.replace("\r\n", "\n").split("\n\n") {
        let mut lines = block.lines().skip_while(|l| !l.contains("-->"));
        let Some(timing) = lines.next() else { continue };
        let mut times = timing
            .split("-->")
            .map(|s| seconds(s.split_whitespace().next().unwrap_or("")));
        let (Some(Some(start)), Some(Some(end))) = (times.next(), times.next()) else {
            continue;
        };
        let text = if rolling {
            if end - start < 0.05 {
                continue;
            }
            let Some(last) = lines.filter(|l| !l.trim().is_empty()).last() else {
                continue;
            };
            last.to_string()
        } else {
            lines.collect::<Vec<_>>().join(" ")
        };
        cues.push(Cue { start, end, text });
    }
    cues
}

/// `hh:mm:ss.mmm` or `mm:ss.mmm` in seconds.
fn seconds(stamp: &str) -> Option<f64> {
    stamp.split(':').try_fold(0.0, |acc, part| {
        Some(acc * 60.0 + part.parse::<f64>().ok()?)
    })
}

/// Rounded down, so a cue ending with the scene never ends after it.
fn stamp(t: f64) -> String {
    let ms = (t * 1000.0 + 1e-6).floor() as u64;
    format!("{:02}:{:02}.{:03}", ms / 60_000, ms / 1000 % 60, ms % 1000)
}

/// Caption text without inline tags, `[Music]`-style notes and characters
/// the narration check rejects.
fn clean(text: &str) -> String {
    let mut out = String::new();
    let mut depth = (0, 0);
    for c in text.chars() {
        match c {
            '<' => depth.0 += 1,
            '>' => depth.0 -= 1,
            '[' => depth.1 += 1,
            ']' => depth.1 -= 1,
            '\\' | '$' | '{' | '}' | '^' | '_' => out.push(' '),
            c if depth == (0, 0) => out.push(c),
            _ => {}
        }
    }
    out.split_whitespace().collect::<Vec<_>>().join(" ")
}

fn ends_sentence(text: &str) -> bool {
    text.trim_end_matches(['"', '\'', ')'])
        .ends_with(['.', '?', '!'])
}

/// Every file under `root`, by path relative to it.
fn project_files(root: &Path) -> Files {
    fn walk(dir: &Path, root: &Path, files: &mut Files) {
        for entry in std::fs::read_dir(dir).expect("the files folder") {
            let path = entry.expect("a folder entry").path();
            if path.is_dir() {
                walk(&path, root, files);
            } else {
                let relative = path.strip_prefix(root).expect("under the root");
                let bytes = std::fs::read(&path).expect("a project file");
                files
                    .insert(&relative.to_string_lossy(), bytes)
                    .expect("a project file path");
            }
        }
    }
    let mut files = Files::new();
    walk(root, root, &mut files);
    files
}
