//! Every script in `lua/examples` (and `lua/examples/manim`) loads and
//! evaluates across its timeline.

use std::f64::consts::PI;
use std::path::PathBuf;

use pipeline_script::{Files, Frame, Runtime};

fn examples_dir() -> PathBuf {
    // Cargo sets the variable when it runs the test too. The compile-time
    // value names whichever checkout built the binary, which a target
    // folder shared between worktrees reuses without rebuilding.
    let crate_dir = std::env::var_os("CARGO_MANIFEST_DIR")
        .map_or_else(|| PathBuf::from(env!("CARGO_MANIFEST_DIR")), PathBuf::from);
    crate_dir.join("../../lua/examples")
}

/// The files examples expect in the project: everything in the
/// subfolders of `lua/examples`, by path relative to it.
fn project_files() -> Files {
    fn walk(dir: &std::path::Path, root: &std::path::Path, files: &mut Files) {
        for entry in std::fs::read_dir(dir).unwrap() {
            let path = entry.unwrap().path();
            if path.is_dir() {
                walk(&path, root, files);
            } else if dir != root {
                let relative = path.strip_prefix(root).unwrap().to_string_lossy();
                files
                    .insert(&relative, std::fs::read(&path).unwrap())
                    .unwrap();
            }
        }
    }
    let root = examples_dir();
    let mut files = Files::new();
    walk(&root, &root, &mut files);
    files
}

fn runtime() -> Runtime {
    let mut runtime = Runtime::new();
    runtime.set_files(project_files());
    runtime
}

fn examples() -> Vec<(String, String)> {
    let dir = examples_dir();
    let mut scripts: Vec<_> = std::fs::read_dir(&dir)
        .unwrap()
        .map(|entry| entry.unwrap().path())
        .filter(|path| path.extension().is_some_and(|e| e == "lua"))
        .map(|path| {
            let name = path.file_stem().unwrap().to_string_lossy().into_owned();
            (name, std::fs::read_to_string(&path).unwrap())
        })
        .collect();
    scripts.sort();
    scripts
}

fn load(name: &str) -> Runtime {
    let (_, source) = examples().into_iter().find(|(n, _)| n == name).unwrap();
    let mut runtime = runtime();
    runtime
        .load(&source)
        .unwrap_or_else(|e| panic!("{name}: {e}"));
    runtime
}

fn check_frame(name: &str, frame: &Frame) {
    let mesh = &frame.mesh;
    let n = mesh.vertex_count();
    assert!(n > 0 && mesh.triangle_count() > 0, "{name}: empty mesh");
    assert_eq!(
        (mesh.normals.len(), mesh.uvs.len(), mesh.colors.len()),
        (n, n, n),
        "{name}"
    );
    assert!(
        mesh.indices.iter().all(|&i| (i as usize) < n),
        "{name}: index out of range"
    );
    assert!(
        mesh.positions.iter().flatten().all(|c| c.is_finite()),
        "{name}: position"
    );
    for normal in &mesh.normals {
        let length = normal.iter().map(|c| c * c).sum::<f32>().sqrt();
        assert!((length - 1.0).abs() < 1e-3, "{name}: normal {normal:?}");
    }
    assert!(
        mesh.uvs.iter().flatten().all(|c| (0.0..=1.0).contains(c)),
        "{name}: uv"
    );
    assert!(
        frame.volume.is_finite() && frame.area > 0.0,
        "{name}: measures"
    );
}

#[test]
fn every_example_runs_across_its_timeline() {
    let scripts = examples();
    assert!(scripts.len() >= 5, "{scripts:?}");
    assert!(scripts.iter().any(|(name, _)| name == "default"));
    for (name, source) in scripts {
        let mut runtime = runtime();
        let info = runtime
            .load(&source)
            .unwrap_or_else(|e| panic!("{name}: {e}"))
            .clone();
        assert_ne!(info.config.title, "Untitled", "{name}");
        let frames = 48;
        for i in 0..=frames {
            let time = info.config.duration * f64::from(i) / f64::from(frames);
            let frame = runtime
                .frame(time)
                .unwrap_or_else(|e| panic!("{name} at {time}: {e}"));
            check_frame(&name, frame);
        }
        let samples = runtime
            .sample(128)
            .unwrap_or_else(|e| panic!("{name}: {e}"));
        assert_eq!(samples.volumes.len(), 128);
        assert!(
            samples
                .volumes
                .iter()
                .chain(&samples.areas)
                .all(|v| v.is_finite()),
            "{name}"
        );
        let obj = runtime.export_obj(0.0).unwrap();
        assert!(obj.data.lines().any(|l| l.starts_with("f ")), "{name}");
    }
}

#[test]
fn default_volume_follows_its_track() {
    let mut runtime = load("default");
    let samples = runtime.sample(33).unwrap();
    for (time, volume) in samples.times.iter().zip(&samples.volumes) {
        let frame = runtime.frame(*time).unwrap();
        let target = frame
            .values
            .iter()
            .find(|(t, _)| t.name == "volume")
            .unwrap()
            .1;
        assert!(
            (volume - target).abs() / target < 0.01,
            "t = {time}: {volume} vs {target}"
        );
        assert!(!frame.labels.is_empty());
    }
}

#[test]
fn default_params_move_the_ring_and_drop_the_labels() {
    use pipeline_script::config::ParamValue;
    let mut runtime = load("default");
    let names: Vec<_> = runtime
        .info()
        .unwrap()
        .config
        .params
        .iter()
        .map(|p| p.name.clone())
        .collect();
    assert_eq!(names, ["R", "color", "formulas"]);
    let width = |frame: &Frame| frame.shapes[0].max[0] - frame.shapes[0].min[0];
    let before = width(runtime.frame(4.0).unwrap());
    runtime.set_params(vec![
        ("R".into(), ParamValue::Number(1.8)),
        ("formulas".into(), ParamValue::Boolean(false)),
    ]);
    let frame = runtime.frame(4.0).unwrap();
    assert!(width(frame) > before + 1.0, "{before} -> {}", width(frame));
    assert!(frame.labels.is_empty());
    // The tube shrinks as the ring grows, so the volume still follows the track.
    let target = frame
        .values
        .iter()
        .find(|(t, _)| t.name == "volume")
        .unwrap()
        .1;
    assert!((frame.volume - target).abs() / target < 0.01);
}

#[test]
fn ellipsoid_keeps_its_volume() {
    let samples = load("ellipsoid").sample(25).unwrap();
    for volume in samples.volumes {
        assert!(
            (volume - 4.0 / 3.0 * PI).abs() / (4.0 / 3.0 * PI) < 0.01,
            "{volume}"
        );
    }
}

#[test]
fn twisted_torus_keeps_its_volume() {
    let exact = 2.0 * PI * PI * 1.4 * 0.18;
    let samples = load("twisted-torus").sample(25).unwrap();
    for volume in samples.volumes {
        assert!((volume - exact).abs() / exact < 0.01, "{volume} vs {exact}");
    }
}

#[test]
fn vase_reads_its_profile_and_module() {
    let mut runtime = load("vase");
    let logs = runtime.take_logs();
    // Frustums of the profile in lua/examples/data/vase.csv.
    let csv = std::fs::read_to_string(examples_dir().join("data/vase.csv")).unwrap();
    let points: Vec<(f64, f64)> = csv
        .lines()
        .filter_map(|line| {
            let (r, y) = line.split_once(',')?;
            Some((r.parse().ok()?, y.parse().ok()?))
        })
        .collect();
    let exact: f64 = points
        .windows(2)
        .map(|w| {
            PI * (w[1].1 - w[0].1) * (w[0].0 * w[0].0 + w[0].0 * w[1].0 + w[1].0 * w[1].0) / 3.0
        })
        .sum();
    assert_eq!(
        logs,
        [format!(
            "profile: {} points, rest volume {exact:.4}",
            points.len()
        )]
    );
    let samples = runtime.sample(25).unwrap();
    for (time, volume) in samples.times.iter().zip(&samples.volumes) {
        let swell = runtime.frame(*time).unwrap().values[0].1;
        let target = exact * swell * swell;
        assert!(
            (volume - target).abs() / target < 0.01,
            "t = {time}: {volume} vs {target}"
        );
    }
    assert!(
        Runtime::new()
            .load(&examples().into_iter().find(|(n, _)| n == "vase").unwrap().1)
            .is_err()
    );
}

#[test]
fn normal_modes_match_the_closed_form() {
    let mut runtime = load("normal-modes");
    let logs = runtime.take_logs();
    let error: f64 = logs
        .last()
        .and_then(|line| line.rsplit('\t').next())
        .and_then(|n| n.parse().ok())
        .unwrap_or_else(|| panic!("{logs:?}"));
    assert!(error < 1e-12, "{logs:?}");
    assert!(logs.iter().any(|l| l.starts_with("   0.3129")), "{logs:?}");
    // Nine masses, two walls and the springs.
    assert_eq!(runtime.frame(1.0).unwrap().shapes.len(), 12);
}

fn manim_examples() -> Vec<(String, String)> {
    let dir = examples_dir().join("manim");
    let mut scripts: Vec<_> = std::fs::read_dir(&dir)
        .unwrap()
        .map(|entry| entry.unwrap().path())
        .filter(|path| path.extension().is_some_and(|e| e == "lua"))
        .map(|path| {
            let name = path.file_stem().unwrap().to_string_lossy().into_owned();
            (name, std::fs::read_to_string(&path).unwrap())
        })
        .collect();
    scripts.sort();
    scripts
}

fn check_drawing(name: &str, frame: &Frame) {
    let d = &frame.drawing;
    let n = d.vertex_count();
    assert_eq!(
        (d.normals.len(), d.uvs.len(), d.colors.len()),
        (n, n, n),
        "{name}"
    );
    assert!(d.indices.iter().all(|&i| (i as usize) < n), "{name}");
    assert!(
        d.positions.iter().flatten().all(|c| c.is_finite()),
        "{name}: position"
    );
    assert!(
        d.colors.iter().flatten().all(|c| (0.0..=1.0).contains(c)),
        "{name}: colour"
    );
}

#[test]
fn every_manim_example_runs_across_its_timeline() {
    let scripts = manim_examples();
    assert_eq!(scripts.len(), 4, "{scripts:?}");
    for (name, source) in scripts {
        let mut runtime = runtime();
        let info = runtime
            .load(&source)
            .unwrap_or_else(|e| panic!("{name}: {e}"))
            .clone();
        assert_ne!(info.config.title, "Untitled", "{name}");
        assert!(!info.config.description.is_empty(), "{name}: description");
        assert!(
            info.config.duration > 5.0,
            "{name}: {}",
            info.config.duration
        );
        assert!(!info.config.camera.is_empty(), "{name}");
        let frames = 60;
        let mut drawn = 0;
        for i in 0..=frames {
            let time = info.config.duration * f64::from(i) / f64::from(frames);
            let frame = runtime
                .frame(time)
                .unwrap_or_else(|e| panic!("{name} at {time}: {e}"));
            check_drawing(&name, frame);
            if frame.drawing.triangle_count() > 0 {
                drawn += 1;
            }
        }
        assert!(drawn > frames / 2, "{name}: {drawn} frames drew something");
    }
}

#[test]
fn the_linear_transformation_moves_the_basis_vectors() {
    let (_, source) = manim_examples()
        .into_iter()
        .find(|(n, _)| n == "linear-transformation")
        .unwrap();
    let mut runtime = runtime();
    let info = runtime.load(&source).unwrap().clone();
    let view = info.config.view;
    assert_eq!(
        (view.projection, view.orbit, view.background),
        (
            pipeline_script::config::Projection::Orthographic,
            false,
            Some(0)
        )
    );
    // At the end i-hat points at (1, -2): some green vertex lies near there.
    let frame = runtime.frame(info.config.duration).unwrap();
    let green = [
        0x83 as f32 / 255.0,
        0xc1 as f32 / 255.0,
        0x67 as f32 / 255.0,
    ];
    let near = frame
        .drawing
        .positions
        .iter()
        .zip(&frame.drawing.colors)
        .filter(|(_, c)| (0..3).all(|k| (c[k] - green[k]).abs() < 0.01))
        .any(|(p, _)| (p[0] - 1.0).abs() < 0.05 && (p[1] + 2.0).abs() < 0.05);
    assert!(near);
}
