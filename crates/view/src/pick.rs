//! Turns primary-button drags into `Pick` events for the annotation tools,
//! and pointer moves with no button held into `Hover` picks for tooltips.

use bevy::math::Affine3A;
use bevy::picking::mesh_picking::ray_cast::{Backfaces, ray_mesh_intersection};
use bevy::prelude::*;
use bevy::window::PrimaryWindow;
use bevy_panorbit_camera::PanOrbitCamera;
use pipeline_proto::PickPhase;

use crate::camera::Tool;
use crate::events::{self, Hit};
use crate::model::Model;

/// The state of whichever pointer is drawing: the mouse or the first finger.
struct Pointer {
    position: Option<Vec2>,
    pressed: bool,
    released: bool,
}

#[derive(Default)]
struct Drag {
    active: bool,
    last: Option<Vec2>,
}

/// What the last `Hover` pick reported.
#[derive(Default)]
struct Hovering {
    position: Option<Vec2>,
    hit: bool,
}

pub fn plugin(app: &mut App) {
    app.add_systems(Update, pick);
}

fn pointer(window: &Window, buttons: &ButtonInput<MouseButton>, touches: &Touches) -> Pointer {
    if let Some(touch) = touches.iter().next() {
        return Pointer {
            position: Some(touch.position()),
            pressed: touches.just_pressed(touch.id()),
            released: false,
        };
    }
    if let Some(touch) = touches.iter_just_released().next() {
        return Pointer {
            position: Some(touch.position()),
            pressed: false,
            released: true,
        };
    }
    Pointer {
        position: window.cursor_position(),
        pressed: buttons.just_pressed(MouseButton::Left),
        released: buttons.just_released(MouseButton::Left) || !buttons.pressed(MouseButton::Left),
    }
}

fn cast(
    position: Option<Vec2>,
    camera: &Camera,
    transform: &GlobalTransform,
    model: &Model,
) -> Option<Hit> {
    let ray = camera.viewport_to_world(transform, position?).ok()?;
    let geometry = &model.geometry;
    let hit = ray_mesh_intersection(
        ray,
        &Affine3A::IDENTITY,
        &geometry.positions,
        Some(&geometry.normals),
        Some(&geometry.indices),
        Some(&geometry.uvs),
        Backfaces::Include,
    )?;
    Some(Hit {
        uv: hit.uv?,
        position: hit.point,
        normal: hit.normal.normalize_or_zero(),
        triangle: hit
            .triangle_index
            .and_then(|i| i32::try_from(i).ok())
            .unwrap_or(-1),
    })
}

/// Reports what lies under a free-moving pointer, once per move.
fn hover(
    position: Option<Vec2>,
    idle: bool,
    state: &mut Hovering,
    cast: impl Fn(Option<Vec2>) -> Option<Hit>,
) {
    if !idle || position == state.position {
        return;
    }
    state.position = position;
    let hit = cast(position);
    if hit.is_some() || state.hit {
        state.hit = hit.is_some();
        events::pick(PickPhase::Hover, hit);
    }
}

#[allow(clippy::too_many_arguments)]
fn pick(
    tool: Res<Tool>,
    buttons: Res<ButtonInput<MouseButton>>,
    touches: Res<Touches>,
    window: Single<&Window, With<PrimaryWindow>>,
    camera: Single<(&Camera, &GlobalTransform), With<PanOrbitCamera>>,
    model: Res<Model>,
    mut drag: Local<Drag>,
    mut hovering: Local<Hovering>,
) {
    let (camera, transform) = *camera;
    let pointer = pointer(&window, &buttons, &touches);
    let cast = |position| cast(position, camera, transform, &model);
    let idle =
        !drag.active && buttons.get_pressed().next().is_none() && touches.iter().next().is_none();
    hover(pointer.position, idle, &mut hovering, cast);

    if *tool == Tool::Orbit {
        if std::mem::take(&mut drag.active) {
            events::pick(PickPhase::Up, None);
        }
        return;
    }

    if pointer.pressed && !drag.active {
        // A press beside the model starts nothing.
        if let Some(hit) = cast(pointer.position) {
            *drag = Drag {
                active: true,
                last: pointer.position,
            };
            events::pick(PickPhase::Down, Some(hit));
        }
    } else if drag.active && pointer.released {
        drag.active = false;
        events::pick(PickPhase::Up, cast(pointer.position));
    } else if drag.active && pointer.position != drag.last {
        drag.last = pointer.position;
        events::pick(PickPhase::Move, cast(pointer.position));
    }
}
