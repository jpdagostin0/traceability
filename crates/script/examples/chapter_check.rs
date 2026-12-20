//! Reports how a chapter's text lines up with its scene, for the authors
//! writing chapter text for ported videos (demos/README.md, "Chapter text
//! for ported videos"): the scene's timeline sections with their times, the
//! text's headings, anchors, figures, theorem-like blocks and questions in
//! document order, structure counts (definitions, theorems, proofs,
//! examples, exercises), the problems the text does not place, and which
//! video sections the anchors reach (information: a textbook chapter
//! anchors only the start of each (sub)section the video covers).
//!
//! cargo run -p pipeline-script --example chapter_check -- demos/<series>/<nn-slug>
//! (`just chapter-check <series>/<nn-slug>`)

use std::path::{Path, PathBuf};

use pipeline_script::{Files, Runtime};

#[path = "../tests/chapter_text/mod.rs"]
mod chapter_text;

use chapter_text::{Target, same_section, scan, word_count};

/// The guide's minimum of exercise boxes (`\pgproblem` + `exercise`) per chapter.
const MIN_EXERCISES: usize = 10;

/// More anchors than this means the text still follows the video beat by beat.
const MAX_ANCHORS: usize = 30;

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
    let mut runtime = Runtime::new();
    runtime.set_files(project_files(&dir));
    let info = runtime
        .load(&source)
        .unwrap_or_else(|e| panic!("the scene loads: {e}"))
        .clone();
    let sections = &info.config.sections;
    let duration = info.config.duration;
    // `--sections`: exact "scene_time<TAB>video_time<TAB>name" lines for tools (the
    // video-comparison montage maps scene times to video times with them).
    if std::env::args().nth(2).as_deref() == Some("--sections") {
        println!("{duration}\t\tduration");
        for s in sections {
            let video = s.source.map_or(String::new(), |v| v.to_string());
            println!("{}\t{video}\t{}", s.time, s.name);
        }
        return;
    }
    let tex = std::fs::read_to_string(dir.join("chapter.tex")).expect("chapter.tex");
    let text = scan(&tex);

    // Each section's length in video seconds.
    let video_length = |i: usize| {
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
        let length = video_length(i).map_or(String::new(), |l| format!("  [{l:.0} s of video]"));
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
    println!(
        "TEXT (document order; a passage runs from its anchor to the next anchor or to a heading without one)"
    );
    enum Item<'a> {
        Heading(&'a chapter_text::Heading),
        Anchor(usize, f64, &'a str),
        Figure(&'a chapter_text::Figure),
        Problem(&'a chapter_text::Problem),
        Exercise(usize),
        Block(&'a chapter_text::Block),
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
    for b in &text.blocks {
        items.push((b.at, Item::Block(b)));
    }
    items.sort_by_key(|(at, _)| *at);
    let body_start = text.text.find("\\begin{document}").unwrap_or(0);
    let body_end = text
        .text
        .rfind("\\end{document}")
        .unwrap_or(text.text.len());
    // Passages: from each anchor to the next anchor or an unanchored heading.
    let starts: Vec<(usize, f64)> = resolved.iter().map(|(at, _, t, _)| (*at, *t)).collect();
    let ends: Vec<usize> = starts
        .iter()
        .map(|(at, _)| text.passage_end(*at).min(body_end))
        .collect();
    let passage_of = |at: usize| (0..starts.len()).rev().find(|&i| starts[i].0 <= at && at < ends[i]);
    let mut figure_warnings = Vec::new();
    for (at, item) in &items {
        match item {
            Item::Heading(h) => {
                let marker = if h.level == "section" { "§" } else { "  ·" };
                let note = if text.heading_anchored(h) || passage_of(h.at).is_some() {
                    ""
                } else {
                    "   (not in the video)"
                };
                println!("  {:>4}  {marker} {}{note}", h.line, h.title)
            }
            Item::Anchor(line, t, raw) => {
                let i = starts.iter().position(|s| s.0 == *at).unwrap_or(0);
                let next = starts.get(i + 1).map_or(duration, |s| s.1);
                let words = word_count(&text.text[starts[i].0..ends[i]]);
                println!(
                    "  {line:>4}      ▸ {:>6}  {raw}   {words} words, {:.1} min of video",
                    clock(*t),
                    (next - t) / 60.0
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
            Item::Problem(p) => println!("  {:>4}        ?  \\pgproblem{{{}}}", p.line, p.name),
            Item::Exercise(line) => println!("  {line:>4}        ?  exercise"),
            Item::Block(b) => println!("  {:>4}        ■  {}", b.line, b.kind),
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

    // Video sections reached by an anchor (information only).
    let covered = sections
        .iter()
        .enumerate()
        .filter(|(i, s)| {
            let end = sections.get(i + 1).map_or(duration, |n| n.time);
            starts
                .iter()
                .any(|(_, t)| *t >= s.time - 1e-6 && *t < end - 1e-6)
        })
        .count();

    // Structure counts.
    let count = |kinds: &[&str]| text.blocks.iter().filter(|b| kinds.contains(&b.kind.as_str())).count();
    let exercise_set = text
        .headings
        .iter()
        .find(|h| h.level == "section" && h.title.trim() == "Exercises")
        .map(|h| h.at);
    let questions = text.problems.len() + text.exercises.len();
    let in_set = exercise_set.map_or(0, |set| {
        text.problems.iter().filter(|p| p.at > set).count()
            + text.exercises.iter().filter(|(_, at)| *at > set).count()
    });
    let words = word_count(&text.text[body_start..body_end]);
    let uncovered_words: usize = {
        let mut covered_words = 0;
        for i in 0..starts.len() {
            covered_words += word_count(&text.text[starts[i].0..ends[i]]);
        }
        words.saturating_sub(covered_words)
    };
    println!();
    println!("SUMMARY");
    println!(
        "  words {words} ({uncovered_words} in text the video does not cover), sections {}, figures {}",
        text.headings.iter().filter(|h| h.level == "section").count(),
        text.figures.len()
    );
    println!(
        "  definitions {}, theorems {} (theorem/proposition/lemma/corollary), proofs {}, examples {}, remarks {}",
        count(&["definition"]),
        count(&["theorem", "proposition", "lemma", "corollary"]),
        count(&["proof"]),
        count(&["example"]),
        count(&["remark", "note"])
    );
    println!(
        "  exercise boxes {questions} (problems {}, exercises {}; {in_set} in the end-of-chapter set)",
        text.problems.len(),
        text.exercises.len()
    );
    println!(
        "  anchors {}, reaching {covered} of {} video sections (information: one anchor per covered (sub)section is enough)",
        resolved.len(),
        sections.len()
    );
    if !unplaced.is_empty() {
        println!(
            "  warning: unplaced problems (shown at the end): {}",
            unplaced.join(", ")
        );
    }
    if questions < MIN_EXERCISES {
        println!("  warning: {questions} exercise boxes; the guide asks for at least {MIN_EXERCISES}");
    }
    if exercise_set.is_none() {
        println!("  warning: no \\section*{{Exercises}} set at the end");
    }
    if count(&["definition"]) == 0 || count(&["theorem", "proposition", "lemma", "corollary"]) == 0 {
        println!("  warning: no definition or no theorem block: state the chapter's results in theorem-like environments");
    }
    if resolved.len() > MAX_ANCHORS {
        println!(
            "  warning: {} anchors; anchor (sub)sections, not every beat of the video (about 10-25)",
            resolved.len()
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
