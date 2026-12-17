//! Times the requests the playground sends most often, on `default.lua` or
//! the script given (project files are read from `lua/examples`).
//!
//! cargo run --release -p pipeline-script --example bench [script.lua]

use std::time::Instant;

use pipeline_script::Runtime;

fn main() {
    let default = concat!(
        env!("CARGO_MANIFEST_DIR"),
        "/../../lua/examples/default.lua"
    );
    let path = std::env::args().nth(1).unwrap_or_else(|| default.to_owned());
    let source = std::fs::read_to_string(&path).expect("the script");
    let mut runtime = Runtime::new();
    runtime.load(&source).expect("the script loads");
    let duration = runtime.info().map_or(1.0, |i| i.config.duration);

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
    responder
        .runtime()
        .load(&source)
        .expect("the script loads");
    let request = evaluate_request(duration / 2.0);
    let start = Instant::now();
    for _ in 0..evaluations {
        std::hint::black_box(responder.handle(&request));
    }
    let per_request = start.elapsed().as_secs_f64() * 1e3 / f64::from(evaluations);
    println!("Evaluate request with encoding: {per_request:.3} ms");
}

fn evaluate_request(time: f64) -> Vec<u8> {
    use pipeline_proto as proto;
    let mut b = proto::flatbuffers::FlatBufferBuilder::new();
    let evaluate = proto::Evaluate::create(&mut b, &proto::EvaluateArgs { time });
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
