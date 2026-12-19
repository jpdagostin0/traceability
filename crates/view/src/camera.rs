//! The orbit camera and what the pointer buttons mean for each tool.

use std::f32::consts::{PI, TAU};

use bevy::prelude::*;
use bevy::window::RequestRedraw;
use bevy_panorbit_camera::{PanOrbitCamera, PanOrbitCameraPlugin, PanOrbitCameraSystemSet};

use crate::events;
use crate::model::Model;
use crate::style;

/// What the primary pointer button does.
#[derive(Resource, Clone, Copy, PartialEq, Eq, Default)]
pub enum Tool {
    /// Turns the camera.
    #[default]
    Orbit,
    /// Draws strokes on the model.
    Draw,
    /// Places labels on the model.
    Label,
}

/// Asks the camera to bring the whole model into view, from `angles` (yaw,
/// pitch) or the default angle, or from where it is with `keep_angles`.
#[derive(Message, Default)]
pub struct FrameModel {
    /// Yaw and pitch to frame from.
    pub angles: Option<(f32, f32)>,
    /// Keep the current angles and only refocus.
    pub keep_angles: bool,
    /// Jump there instead of easing.
    pub instant: bool,
}

/// An orbit camera as in the wire `CameraPose`: it looks at `focus` from
/// `radius` away, turned by `yaw` about the world `y` axis and tilted up from
/// the horizon by `pitch`.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct Pose {
    pub focus: Vec3,
    pub yaw: f32,
    pub pitch: f32,
    pub radius: f32,
}

impl Pose {
    /// The camera transform, computed the way `PanOrbitCamera` places its
    /// camera: an orthographic one stands halfway between its clip planes.
    pub fn transform(&self, orthographic: bool) -> Transform {
        let rotation = Quat::from_rotation_y(self.yaw) * Quat::from_rotation_x(-self.pitch);
        let distance = if orthographic {
            style::orthographic_distance()
        } else {
            self.radius
        };
        Transform {
            translation: self.focus + rotation * Vec3::new(0.0, 0.0, distance),
            rotation,
            ..default()
        }
    }

    fn close_to(&self, other: &Pose) -> bool {
        const EPSILON: f32 = 1e-4;
        self.focus.distance(other.focus) < EPSILON
            && (self.yaw - other.yaw).abs() < EPSILON
            && (self.pitch - other.pitch).abs() < EPSILON
            && (self.radius - other.radius).abs() < EPSILON
    }
}

/// The pose last sent as `CameraMoved`.
#[derive(Resource, Default)]
struct MovedReport(Option<Pose>);

/// What the page last heard about the interactive camera.
#[derive(Resource, Default)]
pub struct CameraReport {
    last: Option<Pose>,
    /// Set once the page has been told the view is ready.
    pub ready: bool,
    /// Report the next settled pose even if it equals the last one.
    pub force: bool,
}

const YAW: f32 = 0.6;
const PITCH: f32 = 0.45;
const EMPTY_SCENE_RADIUS: f32 = 2.0;
/// Room left around the model when framing it, as a factor of its radius.
const FRAME_MARGIN: f32 = 1.15;
/// Steepest pitch framing turns to, just short of straight up or down.
const MAX_PITCH: f32 = 1.55;

pub fn plugin(app: &mut App) {
    app.add_plugins(PanOrbitCameraPlugin)
        .init_resource::<Tool>()
        .init_resource::<CameraReport>()
        .init_resource::<MovedReport>()
        .add_message::<FrameModel>()
        .add_systems(Startup, spawn)
        .add_systems(
            Update,
            (
                assign_buttons.run_if(resource_changed::<Tool>),
                // Same frame as the command, before the app goes back to sleep.
                frame_model
                    .after(crate::commands::apply)
                    .after(crate::model::show_frame),
            ),
        )
        .add_systems(
            PostUpdate,
            (keep_moving, report, report_moves).after(PanOrbitCameraSystemSet),
        );
}

fn spawn(mut commands: Commands) {
    commands.spawn((
        Camera3d::default(),
        style::Style::default().projection(1.0),
        style::Style::default().tonemapping(),
        style::Style::default().deband_dither(),
        PanOrbitCamera {
            yaw: Some(YAW),
            pitch: Some(PITCH),
            radius: Some(6.0),
            zoom_lower_limit: 0.2,
            zoom_upper_limit: Some(200.0),
            ..default()
        },
    ));
}

fn assign_buttons(tool: Res<Tool>, mut camera: Single<&mut PanOrbitCamera>) {
    let orbiting = *tool == Tool::Orbit;
    // While drawing, the primary button belongs to the annotation tools.
    camera.button_orbit = if orbiting {
        MouseButton::Left
    } else {
        MouseButton::Right
    };
    camera.button_pan = if orbiting {
        MouseButton::Right
    } else {
        MouseButton::Middle
    };
    camera.touch_enabled = orbiting;
}

fn frame_model(
    mut requests: MessageReader<FrameModel>,
    model: Res<Model>,
    mut camera: Single<(&mut PanOrbitCamera, &Projection)>,
    mut report: ResMut<CameraReport>,
) {
    let Some(request) = requests.read().last() else {
        return;
    };
    let (angles, keep_angles, instant) = (request.angles, request.keep_angles, request.instant);
    // Reported once the camera arrives, even where it already was.
    report.force = true;
    let (center, radius) = model.bounds.unwrap_or((Vec3::ZERO, EMPTY_SCENE_RADIUS));
    let (camera, projection) = &mut *camera;

    let half_angle = match projection {
        Projection::Perspective(perspective) => {
            let vertical = perspective.fov / 2.0;
            let horizontal = (vertical.tan() * perspective.aspect_ratio).atan();
            vertical.min(horizontal)
        }
        // Shows what a perspective camera shows at its focus.
        Projection::Orthographic(orthographic) => {
            let aspect = orthographic.area.width() / orthographic.area.height().max(1e-6);
            let vertical = style::projection_fov(projection) / 2.0;
            vertical.min((vertical.tan() * aspect).atan())
        }
        _ => 0.4,
    };
    camera.target_focus = center;
    camera.target_radius = radius.max(0.01) / half_angle.sin() * FRAME_MARGIN;
    if !keep_angles {
        let (yaw, pitch) = angles.unwrap_or((YAW, PITCH));
        // Turn the short way round from wherever orbiting left the yaw.
        let current = camera.target_yaw;
        camera.target_yaw = current + wrap_angle(yaw - current);
        camera.target_pitch = pitch.clamp(-MAX_PITCH, MAX_PITCH);
    }
    if instant {
        camera.focus = camera.target_focus;
        camera.yaw = Some(camera.target_yaw);
        camera.pitch = Some(camera.target_pitch);
        camera.radius = Some(camera.target_radius);
    }
    camera.force_update = true;
}

/// The angle equivalent to `angle` in `[-pi, pi)`.
fn wrap_angle(angle: f32) -> f32 {
    (angle + PI).rem_euclid(TAU) - PI
}

/// Eases the camera towards `pose`, turning the short way round from
/// wherever orbiting left the yaw.
pub fn ease_to(camera: &mut PanOrbitCamera, pose: &Pose) {
    camera.target_focus = pose.focus;
    let current = camera.target_yaw;
    camera.target_yaw = current + wrap_angle(pose.yaw - current);
    camera.target_pitch = pose.pitch.clamp(-MAX_PITCH, MAX_PITCH);
    camera.target_radius = pose.radius;
    camera.force_update = true;
}

/// Moves the camera to `pose` at once, skipping the easing.
pub fn set_pose(camera: &mut PanOrbitCamera, pose: &Pose) {
    camera.focus = pose.focus;
    camera.target_focus = pose.focus;
    camera.yaw = Some(pose.yaw);
    camera.target_yaw = pose.yaw;
    camera.pitch = Some(pose.pitch);
    camera.target_pitch = pose.pitch;
    camera.radius = Some(pose.radius);
    camera.target_radius = pose.radius;
    camera.force_update = true;
}

fn settled(camera: &PanOrbitCamera) -> Option<Pose> {
    let pose = Pose {
        focus: camera.focus,
        yaw: camera.yaw?,
        pitch: camera.pitch?,
        radius: camera.radius?,
    };
    let target = Pose {
        focus: camera.target_focus,
        yaw: camera.target_yaw,
        pitch: camera.target_pitch,
        radius: camera.target_radius,
    };
    pose.close_to(&target).then_some(pose)
}

/// Sends `CameraChanged` once a movement has come to rest and no button or
/// finger still holds the camera, so a drag is reported once, not per frame.
fn report(
    camera: Single<&PanOrbitCamera>,
    buttons: Res<ButtonInput<MouseButton>>,
    touches: Res<Touches>,
    mut state: ResMut<CameraReport>,
) {
    if !state.ready || !camera.initialized || camera.force_update {
        return;
    }
    let held = buttons.pressed(camera.button_orbit)
        || buttons.pressed(camera.button_pan)
        || touches.iter().next().is_some();
    let Some(mut pose) = settled(&camera).filter(|_| !held) else {
        return;
    };
    if !state.force && state.last.is_some_and(|last| last.close_to(&pose)) {
        return;
    }
    // Orbiting accumulates whole turns; the page gets the equivalent angle.
    pose.yaw = wrap_angle(pose.yaw);
    state.force = false;
    state.last = Some(pose);
    events::camera_changed(&pose);
}

/// Sends `CameraMoved` for every frame in which the camera pose changed, so
/// page overlays can follow the model.
fn report_moves(
    camera: Single<(&PanOrbitCamera, &Projection)>,
    state: Res<CameraReport>,
    mut last: ResMut<MovedReport>,
) {
    let (camera, projection) = *camera;
    if !state.ready || !camera.initialized {
        return;
    }
    let (Some(yaw), Some(pitch), Some(radius)) = (camera.yaw, camera.pitch, camera.radius) else {
        return;
    };
    let pose = Pose {
        focus: camera.focus,
        yaw,
        pitch,
        radius,
    };
    if last.0 == Some(pose) {
        return;
    }
    last.0 = Some(pose);
    let fov = style::projection_fov(projection);
    let orthographic = matches!(projection, Projection::Orthographic(_));
    events::camera_moved(&pose, fov, orthographic);
}

/// The app sleeps between events, so a camera still easing towards its target
/// has to ask for the next frame itself.
fn keep_moving(camera: Single<&PanOrbitCamera>, mut redraw: MessageWriter<RequestRedraw>) {
    let settled = camera.yaw == Some(camera.target_yaw)
        && camera.pitch == Some(camera.target_pitch)
        && camera.radius == Some(camera.target_radius)
        && camera.focus == camera.target_focus;
    if !settled {
        redraw.write(RequestRedraw);
    }
}
