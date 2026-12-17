//! The FlatBuffers protocol of `schema/script.fbs` around a [`Runtime`].

use pipeline_proto as proto;
use pipeline_proto::flatbuffers::{FlatBufferBuilder, UnionWIPOffset, WIPOffset, root};

use crate::config::{CameraKey, Projection, Shading, ViewOptions};
use crate::error::ScriptError;
use crate::files::Files;
use crate::frame::{Callout, Frame, Label, Shape, Stroke};
use crate::mesh::Mesh;
use crate::runtime::{ObjFile, Runtime, ScriptInfo, TimelineSamples};
use crate::timeline::Easing;

/// Answers `ScriptRequest` buffers with `ScriptResponse` buffers.
///
/// Keeps one [`Runtime`] across requests and reuses its builder, so steady
/// evaluation does not reallocate.
pub struct Responder {
    runtime: Runtime,
    builder: FlatBufferBuilder<'static>,
}

impl Default for Responder {
    fn default() -> Responder {
        Responder::new()
    }
}

impl Responder {
    /// A responder with no script loaded; until a `LoadScript` succeeds every
    /// other request is answered with `ScriptError`.
    pub fn new() -> Responder {
        Responder {
            runtime: Runtime::new(),
            builder: FlatBufferBuilder::with_capacity(64 << 10),
        }
    }

    /// The runtime requests are executed on.
    pub fn runtime(&mut self) -> &mut Runtime {
        &mut self.runtime
    }

    /// Executes one finished `ScriptRequest` and returns the finished
    /// `ScriptResponse`, with the same `id` and the lines the script printed.
    pub fn handle(&mut self, request: &[u8]) -> Vec<u8> {
        let b = &mut self.builder;
        b.reset();
        let (id, body) = match root::<proto::ScriptRequest>(request) {
            Ok(request) => (request.id(), execute(&mut self.runtime, b, request)),
            Err(e) => (0, Err(ScriptError::new(format!("invalid request: {e}")))),
        };
        let (body_type, body) = match body {
            Ok(body) => body,
            Err(error) => {
                let message = b.create_string(&error.message);
                let line = error.line.and_then(|l| i32::try_from(l).ok()).unwrap_or(-1);
                let error = proto::ScriptError::create(
                    b,
                    &proto::ScriptErrorArgs {
                        message: Some(message),
                        line,
                    },
                );
                (
                    proto::ScriptResponseBody::ScriptError,
                    error.as_union_value(),
                )
            }
        };
        let logs = self.runtime.take_logs();
        let logs = (!logs.is_empty()).then(|| {
            let lines: Vec<_> = logs.iter().map(|l| b.create_string(l)).collect();
            b.create_vector(&lines)
        });
        let response = proto::ScriptResponse::create(
            b,
            &proto::ScriptResponseArgs {
                id,
                logs,
                body_type,
                body: Some(body),
            },
        );
        b.finish(response, None);
        b.finished_data().to_vec()
    }
}

type Body = (proto::ScriptResponseBody, WIPOffset<UnionWIPOffset>);

fn execute(
    runtime: &mut Runtime,
    b: &mut FlatBufferBuilder<'static>,
    request: proto::ScriptRequest,
) -> Result<Body, ScriptError> {
    use proto::ScriptResponseBody as R;
    if let Some(load) = request.body_as_load_script() {
        runtime.set_files(project_files(load)?);
        let info = runtime.load(load.source())?;
        Ok((R::ScriptInfo, script_info(b, info).as_union_value()))
    } else if let Some(evaluate) = request.body_as_evaluate() {
        let frame = runtime.frame(evaluate.time())?;
        Ok((R::Frame, frame_table(b, frame).as_union_value()))
    } else if let Some(sample) = request.body_as_sample_timeline() {
        let samples = runtime.sample(sample.samples())?;
        Ok((
            R::TimelineSamples,
            timeline_samples(b, &samples).as_union_value(),
        ))
    } else if let Some(export) = request.body_as_export_obj() {
        let file = runtime.export_obj(export.time())?;
        Ok((R::ObjFile, obj_file(b, &file).as_union_value()))
    } else {
        Err(ScriptError::new(format!(
            "unsupported request {:?}",
            request.body_type()
        )))
    }
}

fn project_files(load: proto::LoadScript) -> Result<Files, ScriptError> {
    let mut files = Files::new();
    for file in load.files().iter().flatten() {
        let data = file.data().map(|d| d.bytes()).unwrap_or_default();
        files.insert(file.path(), data).map_err(ScriptError::new)?;
    }
    Ok(files)
}

fn easing(easing: Easing) -> proto::Easing {
    match easing {
        Easing::Linear => proto::Easing::Linear,
        Easing::Step => proto::Easing::Step,
        Easing::Smooth => proto::Easing::Smooth,
        Easing::In => proto::Easing::EaseIn,
        Easing::Out => proto::Easing::EaseOut,
    }
}

fn script_info<'a>(
    b: &mut FlatBufferBuilder<'a>,
    info: &ScriptInfo,
) -> WIPOffset<proto::ScriptInfo<'a>> {
    let tracks: Vec<_> = info
        .tracks
        .iter()
        .map(|track| {
            let keyframes: Vec<_> = track
                .keyframes()
                .iter()
                .map(|k| {
                    proto::Keyframe::create(
                        b,
                        &proto::KeyframeArgs {
                            time: k.time,
                            value: k.value,
                            easing: easing(k.easing),
                        },
                    )
                })
                .collect();
            let keyframes = b.create_vector(&keyframes);
            let name = b.create_string(&track.name);
            let unit = b.create_string(&track.unit);
            proto::Track::create(
                b,
                &proto::TrackArgs {
                    name: Some(name),
                    unit: Some(unit),
                    keyframes: Some(keyframes),
                },
            )
        })
        .collect();
    let tracks = b.create_vector(&tracks);
    let camera: Vec<_> = info
        .config
        .camera
        .iter()
        .map(|key| {
            let pose = camera_pose(key);
            proto::CameraKeyframe::create(
                b,
                &proto::CameraKeyframeArgs {
                    time: key.time,
                    pose: Some(&pose),
                },
            )
        })
        .collect();
    let camera = b.create_vector(&camera);
    let title = b.create_string(&info.config.title);
    proto::ScriptInfo::create(
        b,
        &proto::ScriptInfoArgs {
            title: Some(title),
            duration: info.config.duration,
            fps: info.config.fps,
            looping: info.config.looping,
            tracks: Some(tracks),
            camera: Some(camera),
        },
    )
}

fn camera_pose(key: &CameraKey) -> proto::CameraPose {
    let [x, y, z] = key.focus.map(|v| v as f32);
    proto::CameraPose::new(
        &proto::Vec3::new(x, y, z),
        key.yaw as f32,
        key.pitch as f32,
        key.radius as f32,
    )
}

fn frame_table<'a>(b: &mut FlatBufferBuilder<'a>, frame: &Frame) -> WIPOffset<proto::Frame<'a>> {
    let mesh = mesh_table(b, &frame.mesh);
    let labels: Vec<_> = frame.labels.iter().map(|l| label_table(b, l)).collect();
    let labels = b.create_vector(&labels);
    let strokes: Vec<_> = frame.strokes.iter().map(|s| stroke_table(b, s)).collect();
    let strokes = b.create_vector(&strokes);
    let callouts: Vec<_> = frame.callouts.iter().map(|c| callout_table(b, c)).collect();
    let callouts = b.create_vector(&callouts);
    let shapes: Vec<_> = frame.shapes.iter().map(|s| shape_table(b, s)).collect();
    let shapes = b.create_vector(&shapes);
    let values: Vec<_> = frame
        .values
        .iter()
        .map(|(track, value)| {
            let name = b.create_string(&track.name);
            proto::TrackValue::create(
                b,
                &proto::TrackValueArgs {
                    name: Some(name),
                    value: *value,
                },
            )
        })
        .collect();
    let values = b.create_vector(&values);
    let camera = frame.camera.as_ref().map(camera_pose);
    let drawing = mesh_table(b, &frame.drawing);
    let view = view_table(b, &frame.view);
    proto::Frame::create(
        b,
        &proto::FrameArgs {
            time: frame.time,
            mesh: Some(mesh),
            labels: Some(labels),
            strokes: Some(strokes),
            callouts: Some(callouts),
            shapes: Some(shapes),
            volume: frame.volume,
            area: frame.area,
            values: Some(values),
            camera: camera.as_ref(),
            drawing: Some(drawing),
            view: Some(view),
        },
    )
}

fn view_table<'a>(
    b: &mut FlatBufferBuilder<'a>,
    view: &ViewOptions,
) -> WIPOffset<proto::ViewOptions<'a>> {
    let background = view.background.map(|hex| {
        let channel = |shift: u32| ((hex >> shift) & 0xff) as f32 / 255.0;
        proto::Color::new(channel(16), channel(8), channel(0), 1.0)
    });
    proto::ViewOptions::create(
        b,
        &proto::ViewOptionsArgs {
            projection: match view.projection {
                Projection::Perspective => proto::Projection::Perspective,
                Projection::Orthographic => proto::Projection::Orthographic,
            },
            orbit: view.orbit,
            grid: view.grid,
            background: background.as_ref(),
            shading: match view.shading {
                Shading::Lit => proto::Shading::Lit,
                Shading::Flat => proto::Shading::Flat,
            },
            frame_aspect: view.frame_aspect.unwrap_or(0.0) as f32,
        },
    )
}

fn mesh_table<'a>(b: &mut FlatBufferBuilder<'a>, m: &Mesh) -> WIPOffset<proto::Mesh<'a>> {
    let positions = b.create_vector_from_iter(m.positions.iter().copied().map(vec3));
    let normals = b.create_vector_from_iter(m.normals.iter().copied().map(vec3));
    let uvs = b.create_vector_from_iter(m.uvs.iter().map(|&[u, v]| proto::Vec2::new(u, v)));
    let colors = b.create_vector_from_iter(
        m.colors
            .iter()
            .map(|&[r, g, bl, a]| proto::Color::new(r, g, bl, a)),
    );
    let indices = b.create_vector(&m.indices);
    let unlit = (!m.unlit.is_empty()).then(|| b.create_vector(m.unlit.as_flattened()));
    proto::Mesh::create(
        b,
        &proto::MeshArgs {
            positions: Some(positions),
            normals: Some(normals),
            uvs: Some(uvs),
            colors: Some(colors),
            indices: Some(indices),
            unlit,
        },
    )
}

fn label_table<'a>(b: &mut FlatBufferBuilder<'a>, l: &Label) -> WIPOffset<proto::Label<'a>> {
    let text = b.create_string(&l.text);
    let color = l.color.as_deref().map(|c| b.create_string(c));
    proto::Label::create(
        b,
        &proto::LabelArgs {
            u: l.u,
            v: l.v,
            text: Some(text),
            color,
        },
    )
}

fn stroke_table<'a>(b: &mut FlatBufferBuilder<'a>, s: &Stroke) -> WIPOffset<proto::Stroke<'a>> {
    let color = b.create_string(&s.color);
    let points = b.create_vector(&s.points);
    proto::Stroke::create(
        b,
        &proto::StrokeArgs {
            color: Some(color),
            width: s.width,
            points: Some(points),
        },
    )
}

fn callout_table<'a>(b: &mut FlatBufferBuilder<'a>, c: &Callout) -> WIPOffset<proto::Callout<'a>> {
    let text = b.create_string(&c.text);
    let color = c.color.as_deref().map(|c| b.create_string(c));
    let anchor = vec3(c.anchor);
    let offset = c.offset.map(vec3);
    proto::Callout::create(
        b,
        &proto::CalloutArgs {
            anchor: Some(&anchor),
            offset: offset.as_ref(),
            text: Some(text),
            color,
            auto: c.auto,
        },
    )
}

fn shape_table<'a>(b: &mut FlatBufferBuilder<'a>, s: &Shape) -> WIPOffset<proto::Shape<'a>> {
    let dimensions: Vec<_> = s
        .dimensions
        .iter()
        .map(|&(name, value)| {
            let name = b.create_string(name);
            proto::Dimension::create(
                b,
                &proto::DimensionArgs {
                    name: Some(name),
                    value,
                },
            )
        })
        .collect();
    let dimensions = b.create_vector(&dimensions);
    let kind = b.create_string(s.kind);
    let name = b.create_string(&s.name);
    let (min, max) = (vec3(s.min), vec3(s.max));
    proto::Shape::create(
        b,
        &proto::ShapeArgs {
            kind: Some(kind),
            name: Some(name),
            first_triangle: s.first_triangle,
            triangle_count: s.triangle_count,
            dimensions: Some(dimensions),
            min: Some(&min),
            max: Some(&max),
            volume: s.volume,
        },
    )
}

fn vec3([x, y, z]: [f32; 3]) -> proto::Vec3 {
    proto::Vec3::new(x, y, z)
}

fn timeline_samples<'a>(
    b: &mut FlatBufferBuilder<'a>,
    s: &TimelineSamples,
) -> WIPOffset<proto::TimelineSamples<'a>> {
    let times = b.create_vector(&s.times);
    let volumes = b.create_vector(&s.volumes);
    let areas = b.create_vector(&s.areas);
    proto::TimelineSamples::create(
        b,
        &proto::TimelineSamplesArgs {
            times: Some(times),
            volumes: Some(volumes),
            areas: Some(areas),
        },
    )
}

fn obj_file<'a>(b: &mut FlatBufferBuilder<'a>, file: &ObjFile) -> WIPOffset<proto::ObjFile<'a>> {
    let name = b.create_string(&file.name);
    let data = b.create_string(&file.data);
    proto::ObjFile::create(
        b,
        &proto::ObjFileArgs {
            name: Some(name),
            data: Some(data),
        },
    )
}

#[cfg(test)]
mod tests;
