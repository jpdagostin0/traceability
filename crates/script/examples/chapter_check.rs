//! Reports how a chapter's text lines up with its scene, for the authors
//! writing chapter text for ported videos (demos/README.md, "Chapter text
//! for ported videos"): the scene's timeline sections with their times, the
//! text's anchors, figures, headings and problems in document order, the
//! problems the text does not place, and the sections no passage covers.
//!
//! cargo run -p pipeline-script --example chapter_check -- demos/<series>/<nn-slug>
//! (`just chapter-check <series>/<nn-slug>`)

use std::path::{Path, PathBuf};

use pipeline_script::{Files, Runtime};

#[path = "../tests/chapter_text/mod.rs"]
mod chapter_text;

use chapter_text::{Target, same_section, scan, word_count};

/// Words per minute of scene the guide asks for (at least).
const TARGET_WPM: f64 = 150.0;

fn project_files(root: &Path) -> Files {
    fn walk(dir: &Path, root: &Path, files: &mut Files) {
        for entry in std::fs::read_dir(dir).expect("the chapter folder") {
            let path = entry.expect("a folder entry").path();
            if path.is_dir() {
                walk(&path, root, files);
            } else {
                let relative = path.strip_prefix(root).expect("under the root");
                let bytes = std::fs::read(&path).expect("a chapter file");
                files
                    .insert(&relative.to_string_lossy(), bytes)
                    .expect("a file path");
            }
        }
    }
    let mut files = Files::new();
    walk(root, root, &mut files);
    files
}

fn clock(seconds: f64) -> String {
    let s = seconds.max(0.0).floor() as u64;
    format!("{}:{:02}", s / 60, s % 60)
}

fn main() {
    let Some(arg) = std::env::args().nth(1) else {
        eprintln!("usage: chapter_check <demos/series/nn-slug | series/nn-slug>");
        std::process::exit(2);
    };
    let crate_dir = std::env::var_os("CARGO_MANIFEST_DIR")
        .map_or_else(|| PathBuf::from(env!("CARGO_MANIFEST_DIR")), PathBuf::from);
    let dir = [
        PathBuf::from(&arg),
        Path::new("demos").join(&arg),
        crate_dir.join("../../demos").join(&arg),
    ]
    .into_iter()
    .find(|d| d.join("scene.lua").is_file())
    .unwrap_or_else(|| PathBuf::from(&arg));
    let source = std::fs::read_to_string(dir.join("scene.lua"))
        .unwrap_or_else(|e| panic!("{}: {e}", dir.display()));
    let tex = std::fs::read_to_string(dir.join("chapter.tex")).expect("chapter.tex");
    let mut runtime = Runtime::new();
    runtime.set_files(project_files(&dir));
    let info = runtime
        .load(&source)
        .unwrap_or_else(|e| panic!("the scene loads: {e}"))
        .clone();
    let sections = &info.config.sections;
    let duration = info.config.duration;
    let text = scan(&tex);
    let mut problems_found = 0;

    // Each section's end in scene time and its length in video seconds.
    let video_end = |i: usize| {
        let next = sections.iter().skip(i + 1).find_map(|s| s.source);
        next.zip(sections[i].source).map(|(b, a)| b - a)
    };

    println!(
        "Scene: {} ({} s = {}), {} sections",
        info.config.title,
        duration.round(),
        clock(duration),
        sections.len()
    );
    println!();
    println!("SECTIONS (scene time, video time, name)");
    for (i, s) in sections.iter().enumerate() {
        let video = s
            .source
            .map_or("     ".to_string(), |v| format!("{:>5}", clock(v)));
        let length = video_end(i).map_or(String::new(), |l| format!("  [{l:.0} s of video]"));
        println!("  {:>6}  {video}  {}{length}", clock(s.time), s.name);
    }

    // Anchors resolved to scene times.
    let mut resolved: Vec<(usize, usize, f64, String)> = Vec::new();
    let mut problems: Vec<String> = Vec::new();
    for a in &text.anchors {
        match &a.target {
            Target::Time(t) => resolved.push((a.at, a.line, *t, format!("\\at{{{t}}}"))),
            Target::Section(name, nth) => {
                match sections
                    .iter()
                    .filter(|s| same_section(&s.name, name))
                    .nth(nth - 1)
                {
                    Some(s) => {
                        let count = if *nth > 1 {
                            format!("[{nth}]")
                        } else {
                            String::new()
                        };
                        resolved.push((
                            a.at,
                            a.line,
                            s.time,
                            format!("\\atsection{count}{{{name}}}"),
                        ))
                    }
                    None => {
                        problems.push(format!("line {}: no section {nth} named {name:?}", a.line))
                    }
                }
            }
            Target::Bad(raw) => problems.push(format!("line {}: unreadable {raw}", a.line)),
        }
    }
    for w in resolved.windows(2) {
        if w[1].2 < w[0].2 {
            problems.push(format!(
                "line {}: anchor at {} goes back before line {}'s {}",
                w[1].1,
                clock(w[1].2),
                w[0].1,
                clock(w[0].2)
            ));
        }
    }

    println!();
    println!("TEXT (document order: headings, anchors, figures, questions; words per passage)");
    enum Item<'a> {
        Heading(&'a chapter_text::Heading),
        Anchor(usize, f64, &'a str),
        Figure(&'a chapter_text::Figure),
        Problem(&'a chapter_text::Problem),
        Exercise(usize),
    }
    let mut items: Vec<(usize, Item)> = Vec::new();
    for h in &text.headings {
        items.push((h.at, Item::Heading(h)));
    }
    for (at, line, t, raw) in &resolved {
        items.push((*at, Item::Anchor(*line, *t, raw)));
    }
    for f in &text.figures {
        items.push((f.at, Item::Figure(f)));
    }
    for p in &text.problems {
        items.push((p.at, Item::Problem(p)));
    }
    for (line, at) in &text.exercises {
        items.push((*at, Item::Exercise(*line)));
    }
    items.sort_by_key(|(at, _)| *at);
    let body_start = text.text.find("\\begin{document}").unwrap_or(0);
    let body_end = text
        .text
        .rfind("\\end{document}")
        .unwrap_or(text.text.len());
    // Passage bounds: anchor offsets.
    let starts: Vec<(usize, f64)> = resolved.iter().map(|(at, _, t, _)| (*at, *t)).collect();
    let passage_words = |i: usize| {
        let from = starts[i].0;
        let to = starts.get(i + 1).map_or(body_end, |s| s.0);
        word_count(&text.text[from..to])
    };
    let passage_of = |at: usize| starts.iter().rposition(|s| s.0 <= at);
    let mut figure_warnings = Vec::new();
    for (at, item) in &items {
        match item {
            Item::Heading(h) => println!(
                "  {:>4}  {} {}",
                h.line,
                if h.level == "section" { "§" } else { "  ·" },
                h.title
            ),
            Item::Anchor(line, t, raw) => {
                let i = starts.iter().position(|s| s.0 == *at).unwrap_or(0);
                let next = starts.get(i + 1).map_or(duration, |s| s.1);
                let minutes = (next - t) / 60.0;
                let words = passage_words(i);
                let rate = if minutes > 0.0 {
                    words as f64 / minutes
                } else {
                    0.0
                };
                println!(
                    "  {line:>4}      ▸ {:>6}  {raw}   {words} words / {:.1} min = {:.0} wpm",
                    clock(*t),
                    minutes,
                    rate
                );
            }
            Item::Figure(f) => {
                let time = f.time.map_or("(no time)".to_string(), clock);
                println!("  {:>4}        fig {time:>6}  {}", f.line, f.caption);
                if let (Some(t), Some(p)) = (f.time, passage_of(*at)) {
                    let next = starts.get(p + 1).map_or(duration, |s| s.1);
                    if t + 1e-6 < starts[p].1 || t > next + 1e-6 {
                        figure_warnings.push(format!(
                            "line {}: figure at {} is outside its passage ({} to {})",
                            f.line,
                            clock(t),
                            clock(starts[p].1),
                            clock(next)
                        ));
                    }
                }
                if f.time.is_some_and(|t| t > duration) {
                    problems.push(format!("line {}: figure after the scene's end", f.line));
                }
            }
            Item::Problem(p) => {
                problems_found += 1;
                println!("  {:>4}        ?  \\pgproblem{{{}}}", p.line, p.name);
            }
            Item::Exercise(line) => println!("  {line:>4}        ?  exercise"),
        }
    }

    // Problems in the folder that the text does not place.
    let mut unplaced: Vec<String> = std::fs::read_dir(dir.join("problems"))
        .map(|d| {
            d.filter_map(|e| e.ok())
                .filter_map(|e| {
                    e.file_name()
                        .to_str()
                        .and_then(|n| n.strip_suffix(".pg"))
                        .map(str::to_string)
                })
                .filter(|n| !text.problems.iter().any(|p| &p.name == n))
                .collect()
        })
        .unwrap_or_default();
    unplaced.sort();

    // Sections whose stretch of scene time has no anchor in it.
    let uncovered: Vec<&str> = sections
        .iter()
        .enumerate()
        .filter(|(i, s)| {
            let end = sections.get(i + 1).map_or(duration, |n| n.time);
            !starts
                .iter()
                .any(|(_, t)| *t >= s.time - 1e-6 && *t < end - 1e-6)
        })
        .map(|(_, s)| s.name.as_str())
        .collect();

    let words = word_count(&text.text[body_start..body_end]);
    let figures_per_minute = text.figures.len() as f64 / (duration / 60.0);
    println!();
    println!("SUMMARY");
    println!(
        "  words {words} ({:.0} per scene minute; target {TARGET_WPM:.0}+), anchors {}, figures {} ({figures_per_minute:.2}/min), problems placed {problems_found}, exercises {}",
        words as f64 / (duration / 60.0),
        resolved.len(),
        text.figures.len(),
        text.exercises.len()
    );
    if !unplaced.is_empty() {
        println!(
            "  unplaced problems (shown at the end): {}",
            unplaced.join(", ")
        );
    }
    if !uncovered.is_empty() {
        println!(
            "  sections with no anchor of their own ({}): {}",
            uncovered.len(),
            uncovered.join("; ")
        );
    }
    for w in &figure_warnings {
        println!("  warning: {w}");
    }
    for p in &problems {
        println!("  ERROR: {p}");
    }
    if !problems.is_empty() {
        std::process::exit(1);
    }
}
