//! Times the requests the playground sends most often, on `default.lua` or
//! the script given. Every file under the script's folder (or `--files
//! <dir>`) is a project file, by path relative to that folder, so `require`
//! finds a chapter's modules as the app does.
//!
//! `--at t1,t2` prints how many triangles the frames at those times draw.
//!
//! cargo run --release -p pipeline-script --example bench [--files <dir>] [--at <times>] [script.lua]

use std::path::{Path, PathBuf};
use std::time::Instant;

use pipeline_script::{Files, Runtime};

fn main() {
    let mut script = None;
    let mut root = None;
    let mut at: Vec<f64> = Vec::new();
    let mut args = std::env::args().skip(1);
    while let Some(arg) = args.next() {
        if arg == "--at" {
            let list = args.next().expect("times after --at");
            at = list
                .split(',')
                .map(|t| t.parse().expect("a time"))
                .collect();
        } else if arg == "--files" {
            root = Some(PathBuf::from(args.next().expect("a folder after --files")));
        } else {
            script = Some(PathBuf::from(arg));
        }
    }
    let path = script.unwrap_or_else(|| {
        PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../../lua/examples/default.lua")
    });
    let root = root.unwrap_or_else(|| path.parent().unwrap_or(Path::new(".")).to_path_buf());
    let source = std::fs::read_to_string(&path).expect("the script");
    let files = project_files(&root);
    let mut runtime = Runtime::new();
    runtime.set_files(files.clone());
    let start = Instant::now();
    runtime.load(&source).expect("the script loads");
    let load = start.elapsed().as_secs_f64() * 1e3;
    for line in runtime.take_logs() {
        println!("{line}");
    }
    let duration = runtime.info().map_or(1.0, |i| i.config.duration);
    println!(
        "Load: {load:.1} ms, duration {duration:.1} s, Lua heap {:.1} MiB",
        mib(runtime.memory())
    );
    for &time in &at {
        let frame = runtime.frame(time).expect("frame");
        println!(
            "At {time} s: {} drawn triangles",
            frame.drawing.triangle_count()
        );
    }
    let mut slowest = (0.0, 0.0);
    let start = Instant::now();
    let steps = (duration * 10.0).ceil() as u32;
    for i in 0..=steps {
        let time = (f64::from(i) / 10.0).min(duration);
        let frame = Instant::now();
        runtime.frame(time).expect("frame");
        let ms = frame.elapsed().as_secs_f64() * 1e3;
        if ms > slowest.0 {
            slowest = (ms, time);
        }
    }
    let mean = start.elapsed().as_secs_f64() * 1e3 / f64::from(steps + 1);
    println!(
        "Play at 10 fps: {mean:.3} ms per frame, slowest {:.2} ms at {:.1} s, Lua heap {:.1} MiB",
        slowest.0,
        slowest.1,
        mib(runtime.memory())
    );

    let evaluations = 2000;
    let start = Instant::now();
    for i in 0..evaluations {
        runtime
            .frame(duration * f64::from(i % 100) / 100.0)
            .expect("frame");
    }
    let per_frame = start.elapsed().as_secs_f64() * 1e3 / f64::from(evaluations);
    println!("Evaluate: {per_frame:.3} ms");

    let rounds = 20;
    let start = Instant::now();
    for _ in 0..rounds {
        runtime.sample(128).expect("samples");
    }
    let per_sample = start.elapsed().as_secs_f64() * 1e3 / f64::from(rounds);
    println!("SampleTimeline(128): {per_sample:.3} ms");

    let mut responder = pipeline_script::Responder::new();
    responder.runtime().set_files(files);
    responder.runtime().load(&source).expect("the script loads");
    let request = evaluate_request(duration / 2.0);
    let start = Instant::now();
    for _ in 0..evaluations {
        std::hint::black_box(responder.handle(&request));
    }
    let per_request = start.elapsed().as_secs_f64() * 1e3 / f64::from(evaluations);
    println!("Evaluate request with encoding: {per_request:.3} ms");
}

fn mib(bytes: usize) -> f64 {
    bytes as f64 / f64::from(1 << 20)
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

fn evaluate_request(time: f64) -> Vec<u8> {
    use pipeline_proto as proto;
    let mut b = proto::flatbuffers::FlatBufferBuilder::new();
    let evaluate = proto::Evaluate::create(
        &mut b,
        &proto::EvaluateArgs {
            time,
            ..Default::default()
        },
    );
    let request = proto::ScriptRequest::create(
        &mut b,
        &proto::ScriptRequestArgs {
            id: 1,
            body_type: proto::ScriptRequestBody::Evaluate,
            body: Some(evaluate.as_union_value()),
        },
    );
    b.finish(request, None);
    b.finished_data().to_vec()
}
