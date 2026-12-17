//! Every script in `lua/examples` loads and evaluates across its timeline.

use std::f64::consts::PI;
use std::path::PathBuf;

use pipeline_script::{Frame, Runtime};

fn examples() -> Vec<(String, String)> {
    let dir = PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../../lua/examples");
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
    let mut runtime = Runtime::new();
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
        let mut runtime = Runtime::new();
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
