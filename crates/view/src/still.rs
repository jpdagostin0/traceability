//! Off-screen stills: a frame seen from a given camera, rendered into an
//! image on its own render layer and read back, while the interactive view
//! carries on untouched.

use std::collections::VecDeque;
use std::sync::atomic::{AtomicBool, Ordering};
use std::time::Duration;

use bevy::camera::RenderTarget;
use bevy::camera::visibility::{NoFrustumCulling, RenderLayers};
use bevy::prelude::*;
use bevy::render::render_resource::TextureFormat;
use bevy::render::renderer::{RenderDevice, RenderQueue};
use bevy::render::view::screenshot::{Screenshot, ScreenshotCaptured};
use bevy::render::{Render, RenderApp, RenderSystems};
use pipeline_proto as proto;

use crate::bridge;
use crate::camera::Pose;
use crate::commands;
use crate::events;
use crate::model::{self, Model};
use crate::parts::Kind;
use crate::redraw;
use crate::scene::Theme;

/// The render layer only still cameras and still meshes live on.
pub const LAYER: usize = 1;

/// Updates to let a new camera and mesh reach the renderer before capturing.
const WARM_UP: u32 = 3;
/// Time after which a still that never came back counts as failed; a little
/// under the page's own timeout, so the next still is not stuck behind it.
const GIVE_UP: Duration = Duration::from_secs(12);

/// Whether a still is in progress, so the renderer keeps waking the app.
static IN_PROGRESS: AtomicBool = AtomicBool::new(false);

struct Request {
    id: u32,
    frame: Vec<u8>,
    pose: Pose,
    width: u32,
    height: u32,
}

struct Active {
    id: u32,
    width: u32,
    height: u32,
    entities: Vec<Entity>,
    image: Handle<Image>,
    meshes: Vec<Handle<Mesh>>,
    /// When `advance` first saw it.
    started: Option<Duration>,
    updates: u32,
    /// The `Screenshot` entity, once the capture was asked for.
    shot: Option<Entity>,
}

/// `RenderStill` commands waiting to be served, one at a time in order.
#[derive(Resource, Default)]
pub struct Stills {
    queue: VecDeque<Request>,
    active: Option<Active>,
    /// The newest capture and the `Screenshot` entity it answers.
    captured: Option<(Entity, Image)>,
}

impl Stills {
    /// Queues a `RenderStill` command; an invalid camera fails it at once.
    pub fn push(&mut self, still: &proto::RenderStill) {
        let Some(pose) = commands::pose(still.camera()) else {
            events::still(still.id(), still.width(), still.height(), &[]);
            return;
        };
        self.queue.push_back(Request {
            id: still.id(),
            frame: still.frame().bytes().to_vec(),
            pose,
            width: still.width(),
            height: still.height(),
        });
    }
}

pub fn plugin(app: &mut App) {
    app.init_resource::<Stills>()
        .add_systems(Update, (start, advance).chain().after(commands::apply));
    if let Some(render_app) = app.get_sub_app_mut(RenderApp) {
        render_app.add_systems(Render, wake_when_done.in_set(RenderSystems::Cleanup));
    }
}

/// Asks for the next update once the GPU finished this frame, while a still
/// is in progress.
///
/// The app sleeps between events, so a still has to keep it updating until
/// the readback arrives. Updating on every animation frame instead outruns a
/// software adapter (SwiftShader draws a few frames a second): the queue
/// fills with seconds of frames, and the still's buffer, mapped behind them,
/// never comes back in time. Waking on completed work paces the still's
/// frames to what the GPU manages, on any adapter.
fn wake_when_done(queue: Res<RenderQueue>) {
    if IN_PROGRESS.load(Ordering::Relaxed) {
        queue.on_submitted_work_done(bridge::wake);
    }
}

/// Kept in the main world too: cameras size themselves from the image asset there.
fn target_image(width: u32, height: u32) -> Image {
    Image::new_target_texture(width, height, TextureFormat::Rgba8UnormSrgb, None)
}

/// Sets up the camera and mesh for the next queued still.
fn start(
    mut commands: Commands,
    mut stills: ResMut<Stills>,
    model: Res<Model>,
    theme: Res<Theme>,
    device: Option<Res<RenderDevice>>,
    mut images: ResMut<Assets<Image>>,
    mut meshes: ResMut<Assets<Mesh>>,
) {
    if stills.active.is_some() {
        return;
    }
    let max = device.map_or(8192, |device| device.limits().max_texture_dimension_2d);
    while let Some(request) = stills.queue.pop_front() {
        let fail = || events::still(request.id, request.width, request.height, &[]);
        if request.width == 0 || request.height == 0 || request.width > max || request.height > max
        {
            warn!("cannot render a {}x{} still", request.width, request.height);
            fail();
            continue;
        }
        let decoded = match model::decode(&request.frame) {
            Ok(decoded) => decoded,
            Err(problem) => {
                warn!("cannot render a still of {problem}");
                fail();
                continue;
            }
        };

        let layer = RenderLayers::layer(LAYER);
        let image = images.add(target_image(request.width, request.height));
        let style = decoded.style;
        let mut projection = style.projection(request.width as f32 / request.height as f32);
        if let Projection::Orthographic(orthographic) = &mut projection {
            // As `PanOrbitCamera` zooms an orthographic camera.
            orthographic.scale = request.pose.radius;
        }
        let camera = commands
            .spawn((
                Camera3d::default(),
                Camera {
                    // Before the window camera, so the view on screen is drawn last.
                    order: -1,
                    clear_color: ClearColorConfig::Custom(
                        style.background.unwrap_or(theme.background),
                    ),
                    ..default()
                },
                RenderTarget::Image(image.clone().into()),
                projection,
                style.tonemapping(),
                request.pose.transform(style.orthographic),
                layer.clone(),
            ))
            .id();
        let mut entities = vec![camera];

        // An empty frame is just the background.
        let mut handles = Vec::new();
        for (kind, part) in Kind::ALL.into_iter().zip(decoded.parts().meshes) {
            let Some(part) = part else { continue };
            let handle = meshes.add(part);
            if kind == Kind::ModelBlend && !style.flat() {
                entities.push(
                    commands
                        .spawn((
                            Mesh3d(handle.clone()),
                            MeshMaterial3d(model.depth_material().clone()),
                            NoFrustumCulling,
                            Pickable::IGNORE,
                            layer.clone(),
                        ))
                        .id(),
                );
            }
            entities.push(
                commands
                    .spawn((
                        Mesh3d(handle.clone()),
                        MeshMaterial3d(model.material(kind).clone()),
                        NoFrustumCulling,
                        Pickable::IGNORE,
                        layer.clone(),
                    ))
                    .id(),
            );
            handles.push(handle);
        }

        stills.captured = None;
        stills.active = Some(Active {
            id: request.id,
            width: request.width,
            height: request.height,
            entities,
            image,
            meshes: handles,
            started: None,
            updates: 0,
            shot: None,
        });
        return;
    }
}

fn capture(captured: On<ScreenshotCaptured>, mut stills: ResMut<Stills>) {
    stills.captured = Some((captured.entity, captured.image.clone()));
}

/// Tightly packed RGBA8 sRGB rows, top row first, as `Still` carries them.
fn rgba(image: &Image) -> Option<Vec<u8>> {
    let mut data = image.data.clone()?;
    match image.texture_descriptor.format {
        TextureFormat::Rgba8UnormSrgb | TextureFormat::Rgba8Unorm => {}
        TextureFormat::Bgra8UnormSrgb | TextureFormat::Bgra8Unorm => {
            data.as_chunks_mut::<4>()
                .0
                .iter_mut()
                .for_each(|pixel| pixel.swap(0, 2));
        }
        format => {
            warn!("cannot read back a still in {format:?}");
            return None;
        }
    }
    let size = image.texture_descriptor.size;
    (data.len() == size.width as usize * size.height as usize * 4).then_some(data)
}

/// Captures the active still once it had time to render, then answers and cleans up.
fn advance(
    mut commands: Commands,
    mut stills: ResMut<Stills>,
    mut images: ResMut<Assets<Image>>,
    mut meshes: ResMut<Assets<Mesh>>,
    mut cameras: Query<&mut Camera>,
    time: Res<Time<Real>>,
) {
    let captured = stills.captured.take();
    IN_PROGRESS.store(stills.active.is_some(), Ordering::Relaxed);
    let Some(active) = &mut stills.active else {
        return;
    };
    active.updates += 1;
    let started = *active.started.get_or_insert(time.elapsed());

    // A capture of an earlier still that gave up is not this one.
    let image = captured.and_then(|(shot, image)| (active.shot == Some(shot)).then_some(image));
    let pixels = match image {
        Some(image) => rgba(&image).unwrap_or_default(),
        None if time.elapsed() - started > GIVE_UP => {
            warn!("a still was not captured in time");
            Vec::new()
        }
        None => {
            if active.shot.is_some() {
                // The capture copied the image last frame; only the readback is left.
                if let Ok(mut camera) = cameras.get_mut(active.entities[0]) {
                    camera.is_active = false;
                }
            } else if active.updates >= WARM_UP && !redraw::COMPILING.load(Ordering::Relaxed) {
                let shot = commands
                    .spawn(Screenshot::image(active.image.clone()))
                    .observe(capture)
                    .id();
                active.shot = Some(shot);
            }
            return;
        }
    };

    // The next queued still starts on the next update.
    IN_PROGRESS.store(!stills.queue.is_empty(), Ordering::Relaxed);
    let active = stills.active.take().expect("checked above");
    for entity in active.entities {
        commands.entity(entity).despawn();
    }
    images.remove(&active.image);
    for mesh in &active.meshes {
        meshes.remove(mesh);
    }
    events::still(active.id, active.width, active.height, &pixels);
}
