//! Encoding of the `ViewEvent` messages sent to the page.

use bevy::prelude::*;
use bevy::render::renderer::RenderAdapterInfo;
use pipeline_proto as proto;
use pipeline_proto::flatbuffers::{FlatBufferBuilder, UnionWIPOffset, WIPOffset};

use crate::bridge;
use crate::camera::{CameraReport, Pose};

fn send(
    mut builder: FlatBufferBuilder,
    body_type: proto::ViewEventBody,
    body: WIPOffset<UnionWIPOffset>,
) {
    let event = proto::ViewEvent::create(
        &mut builder,
        &proto::ViewEventArgs {
            body_type,
            body: Some(body),
        },
    );
    builder.finish(event, None);
    bridge::emit(builder.finished_data());
}

/// A point on the model under the pointer.
pub struct Hit {
    /// Surface parameters at the hit.
    pub uv: Vec2,
    /// World-space point.
    pub position: Vec3,
    /// Unit surface normal.
    pub normal: Vec3,
    /// Index of the triangle hit, -1 when unknown.
    pub triangle: i32,
}

/// Sends a `Pick`; `hit` is `None` when the pointer is off the model.
pub fn pick(phase: proto::PickPhase, hit: Option<Hit>) {
    let mut builder = FlatBufferBuilder::new();
    let triangle = hit.as_ref().map_or(-1, |hit| hit.triangle);
    let structs = hit.map(|hit| {
        (
            proto::Vec2::new(hit.uv.x, hit.uv.y),
            vec3(hit.position),
            vec3(hit.normal),
        )
    });
    let pick = proto::Pick::create(
        &mut builder,
        &proto::PickArgs {
            phase,
            hit: structs.is_some(),
            uv: structs.as_ref().map(|s| &s.0),
            position: structs.as_ref().map(|s| &s.1),
            normal: structs.as_ref().map(|s| &s.2),
            triangle,
        },
    );
    send(builder, proto::ViewEventBody::Pick, pick.as_union_value());
}

fn vec3(v: Vec3) -> proto::Vec3 {
    proto::Vec3::new(v.x, v.y, v.z)
}

fn wire_pose(pose: &Pose) -> proto::CameraPose {
    proto::CameraPose::new(&vec3(pose.focus), pose.yaw, pose.pitch, pose.radius)
}

/// Tells the page where the camera came to rest.
pub fn camera_changed(pose: &Pose) {
    let mut builder = FlatBufferBuilder::new();
    let pose = wire_pose(pose);
    let changed = proto::CameraChanged::create(
        &mut builder,
        &proto::CameraChangedArgs { pose: Some(&pose) },
    );
    send(
        builder,
        proto::ViewEventBody::CameraChanged,
        changed.as_union_value(),
    );
}

/// Tells overlays where the camera is this frame.
pub fn camera_moved(pose: &Pose, fov: f32, orthographic: bool) {
    let mut builder = FlatBufferBuilder::new();
    let pose = wire_pose(pose);
    let moved = proto::CameraMoved::create(
        &mut builder,
        &proto::CameraMovedArgs {
            pose: Some(&pose),
            fov,
            orthographic,
        },
    );
    send(
        builder,
        proto::ViewEventBody::CameraMoved,
        moved.as_union_value(),
    );
}

/// Answers `RenderStill`; `rgba` is empty when the render failed.
pub fn still(id: u32, width: u32, height: u32, rgba: &[u8]) {
    let mut builder = FlatBufferBuilder::with_capacity(rgba.len() + 64);
    let rgba = builder.create_vector(rgba);
    let still = proto::Still::create(
        &mut builder,
        &proto::StillArgs {
            id,
            width,
            height,
            rgba: Some(rgba),
        },
    );
    send(builder, proto::ViewEventBody::Still, still.as_union_value());
}

/// Reports the adapter once the renderer has put a first frame on screen.
pub fn announce(
    adapter: Option<Res<RenderAdapterInfo>>,
    mut report: ResMut<CameraReport>,
    mut updates: Local<u32>,
) {
    let Some(adapter) = adapter else {
        return;
    };
    *updates += 1;
    if *updates != 2 {
        return;
    }
    let name = if adapter.name.is_empty() {
        "WebGPU"
    } else {
        adapter.name.as_str()
    };
    let mut builder = FlatBufferBuilder::new();
    let name = builder.create_string(name);
    let ready = proto::ViewReady::create(
        &mut builder,
        &proto::ViewReadyArgs {
            adapter: Some(name),
        },
    );
    send(
        builder,
        proto::ViewEventBody::ViewReady,
        ready.as_union_value(),
    );
    report.ready = true;
    report.force = true;
}
