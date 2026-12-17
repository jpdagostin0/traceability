//! Lighting, background and the ground grid.

use std::f32::consts::FRAC_PI_2;

use bevy::camera::visibility::RenderLayers;
use bevy::prelude::*;

use crate::still;
use crate::style::Style;

/// Colours taken from the page's colour mode.
#[derive(Resource)]
pub struct Theme {
    /// Clear colour, unless the frame's `t.view.background` replaces it.
    pub background: Color,
    /// Ground grid lines.
    pub grid: Color,
}

pub fn plugin(app: &mut App) {
    let background = Color::srgb_u8(0x27, 0x28, 0x22);
    app.insert_resource(ClearColor(background))
        .insert_resource(Theme {
            background,
            grid: Color::srgb_u8(0x75, 0x71, 0x5e),
        })
        .insert_resource(GlobalAmbientLight {
            brightness: 450.0,
            ..default()
        })
        .add_systems(Startup, (light, thin_lines))
        .add_systems(Update, grid);
}

/// The interactive view and off-screen stills share lights and grid.
fn shared_layers() -> RenderLayers {
    RenderLayers::layer(0).with(still::LAYER)
}

fn light(mut commands: Commands) {
    // Key light from over the viewer's shoulder, a weaker fill from the other side.
    commands.spawn((
        DirectionalLight {
            illuminance: 5500.0,
            ..default()
        },
        Transform::from_xyz(3.0, 6.0, 4.0).looking_at(Vec3::ZERO, Vec3::Y),
        shared_layers(),
    ));
    commands.spawn((
        DirectionalLight {
            illuminance: 1600.0,
            ..default()
        },
        Transform::from_xyz(-4.0, -1.0, -3.0).looking_at(Vec3::ZERO, Vec3::Y),
        shared_layers(),
    ));
}

fn thin_lines(mut store: ResMut<GizmoConfigStore>) {
    let (config, _) = store.config_mut::<DefaultGizmoConfigGroup>();
    config.line.width = 1.5;
    config.render_layers = shared_layers();
}

const CELLS: u32 = 20;
const SPACING: f32 = 0.5;

fn grid(mut gizmos: Gizmos, theme: Res<Theme>, style: Res<Style>) {
    if !style.grid {
        return;
    }
    let ground = Isometry3d::from_rotation(Quat::from_rotation_x(FRAC_PI_2));
    gizmos
        .grid(
            ground,
            UVec2::splat(CELLS),
            Vec2::splat(SPACING),
            theme.grid.with_alpha(0.35),
        )
        .outer_edges();

    let reach = CELLS as f32 * SPACING / 2.0;
    gizmos.line(Vec3::X * -reach, Vec3::X * reach, theme.grid);
    gizmos.line(Vec3::Z * -reach, Vec3::Z * reach, theme.grid);
}
