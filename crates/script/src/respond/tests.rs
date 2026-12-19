use pipeline_proto as proto;
use pipeline_proto::flatbuffers::{FlatBufferBuilder, root};

use super::Responder;

const SCRIPT: &str = "
function pipeline.conf(t)
  t.title = 'Ring'
  t.description = 'A torus that thickens over two seconds.'
  t.timeline.duration = 2
  t.timeline.loop = false
  t.timeline.sections = { { time = 1, name = 'Thick' } }
end

function pipeline.load()
  print('loaded')
  size = pipeline.timeline.track('size', { { 0, 0.2 }, { 2, 0.4, 'out' } }, { unit = 'u' })
end

function pipeline.draw(pl)
  pl:setColor(0x66d9ef)
  pl:torus(0, 0, 0, 1, size:get())
  pl:label(0.5, 0.25, 'ring')
end
";

enum Body<'a> {
    Load(&'a str),
    Evaluate(f64),
    Sample(u32),
    Export(f64),
}

fn request(id: u32, body: Body) -> Vec<u8> {
    let mut b = FlatBufferBuilder::new();
    let (body_type, body) = match body {
        Body::Load(source) => {
            let source = b.create_string(source);
            let load = proto::LoadScript::create(
                &mut b,
                &proto::LoadScriptArgs {
                    source: Some(source),
                    ..Default::default()
                },
            );
            (proto::ScriptRequestBody::LoadScript, load.as_union_value())
        }
        Body::Evaluate(time) => {
            let evaluate = proto::Evaluate::create(
                &mut b,
                &proto::EvaluateArgs {
                    time,
                    ..Default::default()
                },
            );
            (
                proto::ScriptRequestBody::Evaluate,
                evaluate.as_union_value(),
            )
        }
        Body::Sample(samples) => {
            let sample = proto::SampleTimeline::create(
                &mut b,
                &proto::SampleTimelineArgs {
                    samples,
                    ..Default::default()
                },
            );
            (
                proto::ScriptRequestBody::SampleTimeline,
                sample.as_union_value(),
            )
        }
        Body::Export(time) => {
            let export = proto::ExportObj::create(
                &mut b,
                &proto::ExportObjArgs {
                    time,
                    ..Default::default()
                },
            );
            (proto::ScriptRequestBody::ExportObj, export.as_union_value())
        }
    };
    let request = proto::ScriptRequest::create(
        &mut b,
        &proto::ScriptRequestArgs {
            id,
            body_type,
            body: Some(body),
        },
    );
    b.finish(request, None);
    b.finished_data().to_vec()
}

fn logs(response: &proto::ScriptResponse) -> Vec<String> {
    response
        .logs()
        .map(|l| l.iter().map(str::to_owned).collect())
        .unwrap_or_default()
}

#[test]
fn answers_every_request() {
    let mut responder = Responder::new();

    let bytes = responder.handle(&request(1, Body::Load(SCRIPT)));
    let response = root::<proto::ScriptResponse>(&bytes).unwrap();
    assert_eq!(response.id(), 1);
    assert_eq!(logs(&response), ["loaded"]);
    let info = response.body_as_script_info().unwrap();
    assert_eq!(info.title(), Some("Ring"));
    assert_eq!(
        info.description(),
        Some("A torus that thickens over two seconds.")
    );
    assert_eq!(
        (info.duration(), info.fps(), info.looping()),
        (2.0, 30.0, false)
    );
    let section = info.sections().unwrap().get(0);
    assert_eq!((section.time(), section.name()), (1.0, "Thick"));
    let track = info.tracks().unwrap().get(0);
    assert_eq!((track.name(), track.unit()), ("size", Some("u")));
    let keyframes = track.keyframes().unwrap();
    assert_eq!(keyframes.len(), 2);
    assert_eq!(keyframes.get(1).easing(), proto::Easing::EaseOut);
    assert_eq!(
        (keyframes.get(1).time(), keyframes.get(1).value()),
        (2.0, 0.4)
    );

    let bytes = responder.handle(&request(2, Body::Evaluate(2.0)));
    let response = root::<proto::ScriptResponse>(&bytes).unwrap();
    assert_eq!(response.id(), 2);
    assert!(response.logs().is_none());
    let frame = response.body_as_frame().unwrap();
    assert_eq!(frame.time(), 2.0);
    let mesh = frame.mesh().unwrap();
    let n = mesh.positions().unwrap().len();
    assert_eq!(n, 65 * 33);
    assert_eq!(mesh.normals().unwrap().len(), n);
    assert_eq!(mesh.uvs().unwrap().len(), n);
    assert_eq!(mesh.colors().unwrap().len(), n);
    assert_eq!(mesh.indices().unwrap().len(), 64 * 32 * 6);
    let color = mesh.colors().unwrap().get(0);
    let expected = (
        0x66 as f32 / 255.0,
        0xd9 as f32 / 255.0,
        0xef as f32 / 255.0,
        1.0,
    );
    assert_eq!((color.r(), color.g(), color.b(), color.a()), expected);
    let exact = 2.0 * std::f64::consts::PI.powi(2) * 0.4 * 0.4;
    assert!(
        (frame.volume() - exact).abs() / exact < 0.01,
        "{}",
        frame.volume()
    );
    assert!(frame.area() > 0.0);
    let label = frame.labels().unwrap().get(0);
    assert_eq!((label.u(), label.v(), label.text()), (0.5, 0.25, "ring"));
    let value = frame.values().unwrap().get(0);
    assert_eq!((value.name(), value.value()), ("size", 0.4));

    let bytes = responder.handle(&request(3, Body::Sample(5)));
    let response = root::<proto::ScriptResponse>(&bytes).unwrap();
    let samples = response.body_as_timeline_samples().unwrap();
    let times: Vec<f64> = samples.times().unwrap().iter().collect();
    assert_eq!(times, [0.0, 0.5, 1.0, 1.5, 2.0]);
    assert_eq!(samples.volumes().unwrap().len(), 5);
    assert_eq!(samples.areas().unwrap().len(), 5);

    let bytes = responder.handle(&request(4, Body::Export(1.0)));
    let response = root::<proto::ScriptResponse>(&bytes).unwrap();
    let obj = response.body_as_obj_file().unwrap();
    assert_eq!(obj.name(), Some("ring.obj"));
    assert!(obj.data().unwrap().starts_with("# Ring\no ring\n"));
}

#[test]
fn reports_errors_with_lines_and_recovers() {
    let mut responder = Responder::new();
    let bytes = responder.handle(&request(7, Body::Evaluate(0.0)));
    let response = root::<proto::ScriptResponse>(&bytes).unwrap();
    assert_eq!(response.id(), 7);
    let error = response.body_as_script_error().unwrap();
    assert_eq!((error.message(), error.line()), ("no script is loaded", -1));

    let source = "function pipeline.draw(pl)
  print('drawing')
  if pipeline.timeline.getTime() > 1 then error('too late') end
  pl:sphere(0, 0, 0, 1)
end";
    responder.handle(&request(8, Body::Load(source)));
    for _ in 0..3 {
        let bytes = responder.handle(&request(9, Body::Evaluate(2.0)));
        let response = root::<proto::ScriptResponse>(&bytes).unwrap();
        let error = response.body_as_script_error().unwrap();
        assert_eq!((error.message(), error.line()), ("script:3: too late", 3));
        assert_eq!(logs(&response), ["drawing"]);
        let bytes = responder.handle(&request(10, Body::Evaluate(0.5)));
        assert!(
            root::<proto::ScriptResponse>(&bytes)
                .unwrap()
                .body_as_frame()
                .is_some()
        );
    }

    let bytes = responder.handle(&request(11, Body::Load("local = 1")));
    let error = root::<proto::ScriptResponse>(&bytes)
        .unwrap()
        .body_as_script_error()
        .unwrap();
    assert_eq!(error.line(), 1);
}

#[test]
fn info_carries_camera_keyframes() {
    let source = "function pipeline.conf(t)
  t.camera = {
    { time = 1.5, focus = { 0, 1, 0 }, yaw = 0.6, pitch = 0.45, radius = 6 },
    { time = 0, yaw = 0, pitch = 0, radius = 4 },
  }
end
function pipeline.draw(pl) end";
    let bytes = Responder::new().handle(&request(1, Body::Load(source)));
    let response = root::<proto::ScriptResponse>(&bytes).unwrap();
    let camera = response.body_as_script_info().unwrap().camera().unwrap();
    assert_eq!(camera.len(), 2);
    assert_eq!(camera.get(0).time(), 0.0);
    let key = camera.get(1);
    let pose = key.pose().unwrap();
    assert_eq!(key.time(), 1.5);
    assert_eq!(
        (pose.focus().y(), pose.yaw(), pose.pitch(), pose.radius()),
        (1.0, 0.6, 0.45, 6.0)
    );
}

#[test]
fn config_errors_point_at_conf() {
    let source = "-- camera
function pipeline.conf(t)
  t.camera = { { time = 0, yaw = 0, pitch = 0, radius = -1 } }
end
function pipeline.draw(pl) end";
    let bytes = Responder::new().handle(&request(1, Body::Load(source)));
    let error = root::<proto::ScriptResponse>(&bytes)
        .unwrap()
        .body_as_script_error()
        .unwrap();
    assert_eq!(
        (error.message(), error.line()),
        (
            "script:2: t.camera[1].radius must be a positive number, got -1",
            2
        )
    );
}

#[test]
fn rejects_garbage() {
    let bytes = Responder::new().handle(&[1, 2, 3]);
    let response = root::<proto::ScriptResponse>(&bytes).unwrap();
    assert_eq!(response.id(), 0);
    assert!(
        response
            .body_as_script_error()
            .unwrap()
            .message()
            .starts_with("invalid request")
    );
}

#[test]
fn frames_carry_strokes_callouts_and_shapes() {
    let mut responder = Responder::new();
    let source = "function pipeline.conf(t) t.annotations.auto = true end
function pipeline.draw(pl) pl:cylinder(0, 0, 0, 1, 2, { name = 'can' }) end
function pipeline.annotate(pl)
  pl:stroke({ 0.1, 0.2, 0.3, 0.4 }, { color = 0xa6e22e, width = 2 })
  pl:label(0.5, 0.5, 'side', { color = 0xf92672 })
  pl:callout(0, 1, 0, 'top')
end";
    responder.handle(&request(1, Body::Load(source)));
    let bytes = responder.handle(&request(2, Body::Evaluate(0.0)));
    let frame = root::<proto::ScriptResponse>(&bytes)
        .unwrap()
        .body_as_frame()
        .unwrap();
    let stroke = frame.strokes().unwrap().get(0);
    assert_eq!((stroke.color(), stroke.width()), (Some("#a6e22e"), 2.0));
    assert_eq!(
        stroke.points().unwrap().iter().collect::<Vec<_>>(),
        [0.1, 0.2, 0.3, 0.4]
    );
    assert_eq!(frame.labels().unwrap().get(0).color(), Some("#f92672"));
    let callouts = frame.callouts().unwrap();
    assert_eq!(callouts.len(), 3);
    assert_eq!(callouts.get(0).text(), "top");
    assert!(callouts.get(0).offset().is_none() && !callouts.get(0).auto());
    assert!(callouts.get(1).auto() && callouts.get(1).offset().is_some());
    assert_eq!(callouts.get(1).text(), "can (cylinder): $r = 1$, $h = 2$");
    let shape = frame.shapes().unwrap().get(0);
    assert_eq!((shape.kind(), shape.name()), ("cylinder", "can"));
    assert_eq!(
        shape.triangle_count() as usize * 3,
        frame.mesh().unwrap().indices().unwrap().len()
    );
    assert_eq!(shape.dimensions().unwrap().get(1).name(), "h");
    assert_eq!(shape.max().unwrap().y(), 1.0);
}

#[test]
fn frames_carry_the_drawing_and_the_view() {
    let mut responder = Responder::new();
    let source = "function pipeline.conf(t)
  t.view = { projection = 'orthographic', orbit = false, grid = false, shading = 'flat',
    background = 0xff0000 }
end
function pipeline.draw(pl) pl:line(0, 0, 0, 1, 0, 0) end";
    responder.handle(&request(1, Body::Load(source)));
    let bytes = responder.handle(&request(2, Body::Evaluate(0.0)));
    let frame = root::<proto::ScriptResponse>(&bytes)
        .unwrap()
        .body_as_frame()
        .unwrap();
    assert_eq!(frame.mesh().unwrap().indices().unwrap().len(), 0);
    assert_eq!(frame.drawing().unwrap().indices().unwrap().len(), 6);
    let view = frame.view().unwrap();
    assert_eq!(view.projection(), proto::Projection::Orthographic);
    assert_eq!(view.shading(), proto::Shading::Flat);
    assert!(!view.orbit() && !view.grid());
    let background = view.background().unwrap();
    assert_eq!(
        (background.r(), background.g(), background.a()),
        (1.0, 0.0, 1.0)
    );
}

/// An `Evaluate` at time 0 with `params` as (name, kind, number, flag, choice).
fn evaluate_with(id: u32, params: &[(&str, proto::ParamKind, f64, bool, Option<&str>)]) -> Vec<u8> {
    let mut b = FlatBufferBuilder::new();
    let values: Vec<_> = params
        .iter()
        .map(|&(name, kind, number, flag, choice)| {
            let name = b.create_string(name);
            let choice = choice.map(|c| b.create_string(c));
            proto::ParamValue::create(
                &mut b,
                &proto::ParamValueArgs {
                    name: Some(name),
                    kind,
                    number,
                    flag,
                    choice,
                },
            )
        })
        .collect();
    let values = b.create_vector(&values);
    let evaluate = proto::Evaluate::create(
        &mut b,
        &proto::EvaluateArgs {
            time: 0.0,
            params: Some(values),
        },
    );
    let request = proto::ScriptRequest::create(
        &mut b,
        &proto::ScriptRequestArgs {
            id,
            body_type: proto::ScriptRequestBody::Evaluate,
            body: Some(evaluate.as_union_value()),
        },
    );
    b.finish(request, None);
    b.finished_data().to_vec()
}

#[test]
fn carries_scene_parameters() {
    let mut responder = Responder::new();
    let script = "
        function pipeline.conf(t)
          t.params = {
            { 'r', label = 'Radius', min = 0, max = 2, step = 0.5, default = 1 },
            { 'show', default = true },
            { 'mode', choices = { 'wire', 'solid' }, default = 'solid' },
          }
        end
        function pipeline.load() print('load', pipeline.params.r) end
        function pipeline.draw(pl)
          local p = pipeline.params
          print(p.r, p.show, p.mode)
        end";
    let bytes = responder.handle(&request(1, Body::Load(script)));
    let response = root::<proto::ScriptResponse>(&bytes).unwrap();
    assert_eq!(logs(&response), ["load\t1"]);
    let params = response.body_as_script_info().unwrap().params().unwrap();
    assert_eq!(params.len(), 3);
    let r = params.get(0);
    assert_eq!(
        (r.name(), r.label(), r.kind()),
        ("r", Some("Radius"), proto::ParamKind::Number)
    );
    assert_eq!(
        (r.min(), r.max(), r.step(), r.default().number()),
        (0.0, 2.0, 0.5, 1.0)
    );
    assert!(params.get(1).default().flag());
    let mode = params.get(2);
    assert_eq!(mode.kind(), proto::ParamKind::Choice);
    assert_eq!(
        mode.choices().unwrap().iter().collect::<Vec<_>>(),
        ["wire", "solid"]
    );
    assert_eq!(mode.default().choice(), Some("solid"));

    let run = |responder: &mut Responder, bytes: Vec<u8>| {
        let bytes = responder.handle(&bytes);
        logs(&root::<proto::ScriptResponse>(&bytes).unwrap())
    };
    const NUMBER: proto::ParamKind = proto::ParamKind::Number;
    const BOOLEAN: proto::ParamKind = proto::ParamKind::Boolean;
    const CHOICE: proto::ParamKind = proto::ParamKind::Choice;
    assert_eq!(
        run(&mut responder, evaluate_with(2, &[])),
        ["1\ttrue\tsolid"]
    );
    let set = [
        ("r", NUMBER, 1.4, false, None),
        ("show", BOOLEAN, 0.0, false, None),
        ("mode", CHOICE, 0.0, false, Some("wire")),
    ];
    assert_eq!(
        run(&mut responder, evaluate_with(3, &set)),
        ["1.5\tfalse\twire"]
    );
    // Wrong kinds, unknown choices and names fall back to the defaults.
    let wrong = [
        ("r", BOOLEAN, 0.0, true, None),
        ("mode", CHOICE, 0.0, false, Some("dots")),
        ("gone", NUMBER, 3.0, false, None),
    ];
    assert_eq!(
        run(&mut responder, evaluate_with(4, &wrong)),
        ["1\ttrue\tsolid"]
    );
}
