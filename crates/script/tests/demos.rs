//! Every chapter scene in `demos/` loads with its folder's files and
//! evaluates across its timeline, so a broken chapter fails CI.

use std::path::{Path, PathBuf};

use pipeline_script::{Files, Runtime};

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
