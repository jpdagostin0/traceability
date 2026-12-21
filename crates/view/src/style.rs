//! `t.view` of the frame on screen: projection, orbiting, grid, background
//! and shading, applied to the camera, the clear colour and the materials.

use std::f32::consts::FRAC_PI_4;

use bevy::camera::ScalingMode;
use bevy::prelude::*;
use bevy::render::view::{DebandDither, Tonemapping};
use bevy_panorbit_camera::PanOrbitCamera;
use pipeline_proto as proto;

use crate::model::Model;
use crate::parts::Kind;
use crate::scene::Theme;

/// Vertical field of view of the perspective camera.
pub const FOV: f32 = FRAC_PI_4;

/// How the frame on screen asks to be shown.
#[derive(Resource, Clone, Copy, PartialEq, Debug)]
pub struct Style {
    pub orthographic: bool,
    /// Whether dragging turns the camera.
    pub orbit: bool,
    pub grid: bool,
    /// Replaces the theme background.
    pub background: Option<Color>,
    /// Unlit colours painted in order rather than lit and depth tested.
    pub flat_shading: bool,
    /// Width:height of a frame kept whole on narrower canvases.
    pub frame_aspect: Option<f32>,
}

impl Default for Style {
    fn default() -> Style {
        Style {
            orthographic: false,
            orbit: true,
            grid: true,
            background: None,
            flat_shading: false,
            frame_aspect: None,
        }
    }
}

impl Style {
    /// The style a frame carries; frames without one get the default.
    pub fn of(frame: &proto::Frame) -> Style {
        let Some(view) = frame.view() else {
            return Style::default();
        };
        Style {
            orthographic: view.projection() == proto::Projection::Orthographic,
            orbit: view.orbit(),
            grid: view.grid(),
            background: view
                .background()
                .map(|c| Color::srgba(c.r(), c.g(), c.b(), c.a())),
            flat_shading: view.shading() == proto::Shading::Flat,
            frame_aspect: (view.frame_aspect() > 0.0).then_some(view.frame_aspect()),
        }
    }

    /// Whether every triangle is blended and painted in order.
    pub fn flat(&self) -> bool {
        self.flat_shading
    }

    /// The vertical field of view on a canvas of `aspect` (width / height):
    /// [`FOV`], widened when the canvas is narrower than the frame to keep.
    pub fn fov(&self, aspect: f32) -> f32 {
        let widen = match self.frame_aspect {
            Some(frame) if aspect > 0.0 => (frame / aspect).max(1.0),
            _ => 1.0,
        };
        2.0 * ((FOV / 2.0).tan() * widen).atan()
    }

    /// The camera projection for a canvas of `aspect`: an orthographic
    /// camera shows `2 radius tan(fov / 2)` from top to bottom (the orbit
    /// camera sets its scale to the radius), what the perspective one shows
    /// at its focus.
    pub fn projection(&self, aspect: f32) -> Projection {
        let fov = self.fov(aspect);
        if self.orthographic {
            Projection::Orthographic(OrthographicProjection {
                scaling_mode: ScalingMode::FixedVertical {
                    viewport_height: 2.0 * (fov / 2.0).tan(),
                },
                ..OrthographicProjection::default_3d()
            })
        } else {
            Projection::Perspective(PerspectiveProjection {
                fov,
                aspect_ratio: aspect,
                ..default()
            })
        }
    }

    /// Flat colours go to the screen as given; lit ones are tone mapped.
    pub fn tonemapping(&self) -> Tonemapping {
        if self.flat_shading {
            Tonemapping::None
        } else {
            // Keeps hue and saturation of the base colours, unlike the filmic curves.
            Tonemapping::KhronosPbrNeutral
        }
    }

    /// Dithering only works with tone mapping, so flat colours go without.
    pub fn deband_dither(&self) -> DebandDither {
        if self.flat_shading {
            DebandDither::Disabled
        } else {
            DebandDither::Enabled
        }
    }
}

/// Where an orthographic camera sits along its view direction, as
/// `PanOrbitCamera` places it: halfway between the clip planes.
pub fn orthographic_distance() -> f32 {
    let p = OrthographicProjection::default_3d();
    (p.near + p.far) / 2.0
}

pub fn plugin(app: &mut App) {
    app.init_resource::<Style>()
        .insert_resource(RenderScale(1.0))
        .add_systems(
            Update,
            (
                read_render_scale.before(apply),
                apply
                    .after(crate::model::show_frame)
                    .after(crate::commands::apply)
                    .run_if(
                        |style: Res<Style>, theme: Res<Theme>, scale: Res<RenderScale>| {
                            style.is_changed() || theme.is_changed() || scale.is_changed()
                        },
                    ),
                fit_frame.after(apply),
            ),
        );
}

/// The page's render scale (see [`crate::render_scale`]): the canvas is
/// that much smaller than it looks, so its pixels are that much wider.
#[derive(Resource, PartialEq)]
struct RenderScale(f32);

fn read_render_scale(mut scale: ResMut<RenderScale>) {
    scale.set_if_neq(RenderScale(crate::bridge::render_scale()));
}

/// The vertical field of view `projection` shows, as the page's overlay
/// projects with it.
pub fn projection_fov(projection: &Projection) -> f32 {
    match projection {
        Projection::Perspective(perspective) => perspective.fov,
        Projection::Orthographic(OrthographicProjection {
            scaling_mode: ScalingMode::FixedVertical { viewport_height },
            ..
        }) => 2.0 * (viewport_height / 2.0).atan(),
        _ => FOV,
    }
}

/// Keeps the field of view fitting the frame as the canvas changes shape.
fn fit_frame(
    style: Res<Style>,
    mut camera: Single<(&Camera, &mut Projection), With<PanOrbitCamera>>,
) {
    let (camera, projection) = &mut *camera;
    let Some(size) = camera.logical_viewport_size() else {
        return;
    };
    let fov = style.fov(size.x / size.y.max(1.0));
    if (projection_fov(projection.bypass_change_detection()) - fov).abs() < 1e-5 {
        return;
    }
    match &mut **projection {
        Projection::Perspective(perspective) => perspective.fov = fov,
        Projection::Orthographic(orthographic) => {
            orthographic.scaling_mode = ScalingMode::FixedVertical {
                viewport_height: 2.0 * (fov / 2.0).tan(),
            };
        }
        _ => {}
    }
}

/// Applies the style to the interactive camera, the background and the
/// model's materials.
fn apply(
    style: Res<Style>,
    theme: Res<Theme>,
    scale: Res<RenderScale>,
    model: Res<Model>,
    mut clear: ResMut<ClearColor>,
    mut materials: ResMut<Assets<StandardMaterial>>,
    mut camera: Single<(
        &mut PanOrbitCamera,
        &mut Projection,
        &mut Tonemapping,
        &mut DebandDither,
    )>,
) {
    clear.0 = style.background.unwrap_or(theme.background);
    let (orbit, projection, tonemapping, dither) = &mut *camera;
    // `fit_frame` sets the field of view for the canvas.
    let wanted = style.projection(1.0);
    if std::mem::discriminant(&**projection) != std::mem::discriminant(&wanted) {
        **projection = wanted;
        orbit.force_update = true;
    }
    **tonemapping = style.tonemapping();
    **dither = style.deband_dither();
    // Mouse moves arrive in screen pixels but are measured against the
    // window's size, which the render scale shrinks: slow them down to match.
    orbit.orbit_sensitivity = if style.orbit { scale.0 } else { 0.0 };
    orbit.pan_sensitivity = scale.0;
    for kind in Kind::ALL {
        if let Some(mut material) = materials.get_mut(model.material(kind)) {
            material.unlit = style.flat_shading || kind.unlit();
        }
    }
}
