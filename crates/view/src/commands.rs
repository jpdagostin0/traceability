//! Applies the `ViewCommand` buffers queued by the page.

use bevy::prelude::*;
use bevy_panorbit_camera::PanOrbitCamera;
use pipeline_proto as proto;
use pipeline_proto::flatbuffers::root;

use crate::bridge;
use crate::camera::{self, CameraReport, FrameModel, Pose, Tool};
use crate::model::Model;
use crate::scene::Theme;
use crate::still::Stills;

pub fn plugin(app: &mut App) {
    app.add_systems(Update, apply);
}

fn color(color: &proto::Color) -> Color {
    Color::srgba(color.r(), color.g(), color.b(), color.a())
}

/// Converts a wire pose; non-finite or degenerate values give `None`.
pub fn pose(pose: &proto::CameraPose) -> Option<Pose> {
    let focus = pose.focus();
    let pose = Pose {
        focus: Vec3::new(focus.x(), focus.y(), focus.z()),
        yaw: pose.yaw(),
        pitch: pose.pitch(),
        radius: pose.radius(),
    };
    let finite = pose.focus.is_finite()
        && pose.yaw.is_finite()
        && pose.pitch.is_finite()
        && pose.radius.is_finite();
    (finite && pose.radius > 0.0).then_some(pose)
}

/// Applies every command queued since the last update.
#[allow(clippy::too_many_arguments)]
pub fn apply(
    mut model: ResMut<Model>,
    mut images: ResMut<Assets<Image>>,
    mut materials: ResMut<Assets<StandardMaterial>>,
    mut theme: ResMut<Theme>,
    mut tool: ResMut<Tool>,
    mut frame_model: MessageWriter<FrameModel>,
    mut orbit: Single<&mut PanOrbitCamera>,
    mut report: ResMut<CameraReport>,
    mut stills: ResMut<Stills>,
) {
    for bytes in bridge::take_commands() {
        let Ok(command) = root::<proto::ViewCommand>(&bytes) else {
            warn!("ignored a malformed view command");
            continue;
        };
        if let Some(texture) = command.body_as_set_texture() {
            let rgba = texture.rgba().map(|rgba| rgba.bytes()).unwrap_or_default();
            model.set_texture(
                texture.width(),
                texture.height(),
                rgba,
                &mut images,
                &mut materials,
            );
        } else if let Some(set) = command.body_as_set_theme() {
            if let Some(background) = set.background() {
                theme.background = color(background);
            }
            if let Some(grid) = set.grid() {
                theme.grid = color(grid);
            }
        } else if let Some(set) = command.body_as_set_tool() {
            *tool = match set.tool() {
                proto::Tool::Draw => Tool::Draw,
                proto::Tool::Label => Tool::Label,
                _ => Tool::Orbit,
            };
        } else if let Some(reset) = command.body_as_reset_camera() {
            frame_model.write(FrameModel {
                angles: reset
                    .angles()
                    .map(|a| (a.x(), a.y()))
                    .filter(|(yaw, pitch)| yaw.is_finite() && pitch.is_finite()),
                keep_angles: reset.keep_angles(),
                instant: reset.instant(),
            });
        } else if let Some(set) = command.body_as_set_camera() {
            match pose(set.pose()) {
                Some(pose) if set.smooth() => {
                    camera::ease_to(&mut orbit, &pose);
                    model.keep_pose();
                    report.force = true;
                }
                Some(pose) => {
                    camera::set_pose(&mut orbit, &pose);
                    model.keep_pose();
                    report.force = true;
                }
                None => warn!("ignored an invalid camera pose"),
            }
        } else if let Some(still) = command.body_as_render_still() {
            stills.push(&still);
        }
    }
}
