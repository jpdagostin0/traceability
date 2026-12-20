//! Every chapter scene in `demos/` loads with its folder's files and
//! evaluates across its timeline, and its narration fits that timeline, so
//! a broken chapter fails CI. The chapter text's anchors and figures must
//! point into the scene (`chapter_text`).

use std::path::{Path, PathBuf};

use pipeline_script::{Files, Runtime};

mod chapter_text;

fn demos_dir() -> PathBuf {
    // Cargo sets the variable when it runs the test too. The compile-time
    // value names whichever checkout built the binary, which a target
    // folder shared between worktrees reuses without rebuilding.
    let crate_dir = std::env::var_os("CARGO_MANIFEST_DIR")
        .map_or_else(|| PathBuf::from(env!("CARGO_MANIFEST_DIR")), PathBuf::from);
    crate_dir.join("../../demos")
}

/// Chapter folders: `demos/<series>/<chapter>/` holding a `scene.lua`.
fn chapters() -> Vec<PathBuf> {
    let mut chapters = Vec::new();
    for series in std::fs::read_dir(demos_dir()).unwrap() {
        let series = series.unwrap().path();
        if !series.is_dir() {
            continue;
        }
        for chapter in std::fs::read_dir(&series).unwrap() {
            let chapter = chapter.unwrap().path();
            if chapter.join("scene.lua").is_file() {
                chapters.push(chapter);
            }
        }
    }
    chapters.sort();
    chapters
}

/// The chapter's files as a project sees them: by path relative to its folder.
fn chapter_files(root: &Path) -> Files {
    fn walk(dir: &Path, root: &Path, files: &mut Files) {
        for entry in std::fs::read_dir(dir).unwrap() {
            let path = entry.unwrap().path();
            if path.is_dir() {
                walk(&path, root, files);
            } else {
                let relative = path.strip_prefix(root).unwrap().to_string_lossy();
                files
                    .insert(&relative, std::fs::read(&path).unwrap())
                    .unwrap();
            }
        }
    }
    let mut files = Files::new();
    walk(root, root, &mut files);
    files
}

/// Seconds of a WebVTT timestamp, `mm:ss.ttt` or `hh:mm:ss.ttt`.
fn vtt_seconds(stamp: &str) -> Option<f64> {
    stamp.split(':').try_fold(0.0, |total, part| {
        Some(total * 60.0 + part.parse::<f64>().ok()?)
    })
}

/// The end time of every cue in a `narration.vtt` (the web app checks the rest of the format).
fn cue_ends(vtt: &str) -> Vec<f64> {
    vtt.lines()
        .filter_map(|line| line.split_once("-->"))
        .map(|(_, end)| {
            let stamp = end.split_whitespace().next().unwrap_or_default();
            vtt_seconds(stamp).unwrap_or_else(|| panic!("bad cue time {stamp:?}"))
        })
        .collect()
}

#[test]
fn cue_ends_reads_both_timestamp_forms() {
    let vtt = "WEBVTT\n\n00:00.500 --> 00:05.000\nOne.\n\n01:02:03.250 --> 01:02:04.000 align:start\nTwo.\n";
    assert_eq!(cue_ends(vtt), vec![5.0, 3724.0]);
}

#[test]
fn every_chapter_scene_runs_across_its_timeline() {
    let chapters = chapters();
    assert!(!chapters.is_empty(), "no chapters in {:?}", demos_dir());
    for chapter in chapters {
        let name = chapter
            .strip_prefix(demos_dir())
            .unwrap()
            .display()
            .to_string();
        let source = std::fs::read_to_string(chapter.join("scene.lua")).unwrap();
        let mut runtime = Runtime::new();
        runtime.set_files(chapter_files(&chapter));
        let info = runtime
            .load(&source)
            .unwrap_or_else(|e| panic!("{name}: {e}"))
            .clone();
        assert_ne!(info.config.title, "Untitled", "{name}: set t.title");
        assert!(info.config.duration > 0.0, "{name}: empty timeline");
        if let Ok(vtt) = std::fs::read_to_string(chapter.join("narration.vtt")) {
            for end in cue_ends(&vtt) {
                assert!(
                    end <= info.config.duration + 1e-6,
                    "{name}: narration.vtt has a cue ending at {end} s, after the scene's {} s",
                    info.config.duration
                );
            }
        }
        if let Ok(tex) = std::fs::read_to_string(chapter.join("chapter.tex")) {
            check_text(&name, &tex, &info.config.sections, info.config.duration);
        }
        let frames = 24;
        for i in 0..=frames {
            let time = info.config.duration * f64::from(i) / f64::from(frames);
            let frame = runtime
                .frame(time)
                .unwrap_or_else(|e| panic!("{name} at {time}: {e}"));
            assert!(
                frame.mesh.positions.iter().flatten().all(|c| c.is_finite()),
                "{name} at {time}: position"
            );
        }
    }
}

/// The chapter text's anchors and figures point into the scene: every
/// `\atsection` names one of its timeline sections, every time is within
/// its duration, and the anchors' times never go backwards.
fn check_text(name: &str, tex: &str, sections: &[pipeline_script::config::Section], duration: f64) {
    use chapter_text::{Target, same_section, scan};
    let text = scan(tex);
    let mut previous: Option<(usize, f64)> = None;
    for anchor in &text.anchors {
        let line = anchor.line;
        let time =
            match &anchor.target {
                Target::Time(t) => *t,
                Target::Section(section, nth) => sections
                    .iter()
                    .filter(|s| same_section(&s.name, section))
                    .nth(nth - 1)
                    .unwrap_or_else(|| {
                        panic!(
                            "{name}/chapter.tex:{line}: no timeline section {nth} named {section:?}"
                        )
                    })
                    .time,
                Target::Bad(raw) => panic!("{name}/chapter.tex:{line}: unreadable anchor {raw}"),
            };
        assert!(
            (0.0..=duration).contains(&time),
            "{name}/chapter.tex:{line}: anchor at {time} s, outside the scene's {duration} s"
        );
        if let Some((before, t)) = previous {
            assert!(
                time >= t - 1e-6,
                "{name}/chapter.tex:{line}: anchor at {time:.1} s comes before line {before}'s {t:.1} s"
            );
        }
        previous = Some((line, time));
    }
    for figure in &text.figures {
        if let Some(time) = figure.time {
            assert!(
                (0.0..=duration).contains(&time),
                "{name}/chapter.tex:{}: figure at {time} s, outside the scene's {duration} s",
                figure.line
            );
        }
    }
}
