//! The orbit camera and what the pointer buttons mean for each tool.

use bevy::prelude::*;
use bevy::render::view::Tonemapping;
use bevy::window::RequestRedraw;
use bevy_panorbit_camera::{PanOrbitCamera, PanOrbitCameraPlugin, PanOrbitCameraSystemSet};

use crate::model::Model;

/// What the primary pointer button does.
#[derive(Resource, Clone, Copy, PartialEq, Eq, Default)]
pub enum Tool {
    #[default]
    Orbit,
    Draw,
    Label,
}

/// Asks the camera to return to its default angle with the whole model in view.
#[derive(Message)]
pub struct FrameModel;

const YAW: f32 = 0.6;
const PITCH: f32 = 0.45;
const EMPTY_SCENE_RADIUS: f32 = 2.0;

pub fn plugin(app: &mut App) {
    app.add_plugins(PanOrbitCameraPlugin)
        .init_resource::<Tool>()
        .add_message::<FrameModel>()
        .add_systems(Startup, spawn)
        .add_systems(
            Update,
            (assign_buttons.run_if(resource_changed::<Tool>), frame_model),
        )
        .add_systems(PostUpdate, keep_moving.after(PanOrbitCameraSystemSet));
}

fn spawn(mut commands: Commands) {
    commands.spawn((
        Camera3d::default(),
        // Keeps hue and saturation of the base colours, unlike the filmic curves.
        Tonemapping::KhronosPbrNeutral,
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
) {
    if requests.read().count() == 0 {
        return;
    }
    let (center, radius) = model
        .geometry
        .bounds()
        .unwrap_or((Vec3::ZERO, EMPTY_SCENE_RADIUS));
    let (camera, projection) = &mut *camera;

    let half_angle = match projection {
        Projection::Perspective(perspective) => {
            let vertical = perspective.fov / 2.0;
            let horizontal = (vertical.tan() * perspective.aspect_ratio).atan();
            vertical.min(horizontal)
        }
        _ => 0.4,
    };
    camera.target_focus = center;
    camera.target_radius = radius.max(0.01) / half_angle.sin() * 1.15;
    camera.target_yaw = YAW;
    camera.target_pitch = PITCH;
    camera.force_update = true;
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
