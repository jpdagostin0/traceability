//! Off-screen stills: a frame seen from a given camera, rendered into an
//! image on its own render layer and read back, while the interactive view
//! carries on untouched.

use std::collections::VecDeque;
use std::sync::atomic::Ordering;

use bevy::asset::RenderAssetUsages;
use bevy::camera::RenderTarget;
use bevy::camera::visibility::{NoFrustumCulling, RenderLayers};
use bevy::mesh::PrimitiveTopology;
use bevy::prelude::*;
use bevy::render::render_resource::TextureFormat;
use bevy::render::renderer::RenderDevice;
use bevy::render::view::Tonemapping;
use bevy::render::view::screenshot::{Screenshot, ScreenshotCaptured};
use bevy::window::RequestRedraw;
use pipeline_proto as proto;

use crate::camera::Pose;
use crate::commands;
use crate::events;
use crate::model::{self, Model};
use crate::redraw;

/// The render layer only still cameras and still meshes live on.
pub const LAYER: usize = 1;

/// Updates to let a new camera and mesh reach the renderer before capturing.
const WARM_UP: u32 = 3;
/// Updates after which a still that never came back counts as failed.
const GIVE_UP: u32 = 600;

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
    mesh: Option<Handle<Mesh>>,
    updates: u32,
    shot: bool,
}

/// `RenderStill` commands waiting to be served, one at a time in order.
#[derive(Resource, Default)]
pub struct Stills {
    queue: VecDeque<Request>,
    active: Option<Active>,
    captured: Option<Image>,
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
}

fn target_image(width: u32, height: u32) -> Image {
    let mut image = Image::new_target_texture(width, height, TextureFormat::Rgba8UnormSrgb, None);
    // Read back through a screenshot, so the main world never needs the pixels.
    image.asset_usage = RenderAssetUsages::RENDER_WORLD;
    image
}

/// Sets up the camera and mesh for the next queued still.
#[allow(clippy::too_many_arguments)]
fn start(
    mut commands: Commands,
    mut stills: ResMut<Stills>,
    model: Res<Model>,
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
            warn!(
                "cannot render a {}x{} still",
                request.width, request.height
            );
            fail();
            continue;
        }
        let (geometry, colors) = match model::decode(&request.frame) {
            Ok(decoded) => decoded,
            Err(problem) => {
                warn!("cannot render a still of {problem}");
                fail();
                continue;
            }
        };

        let layer = RenderLayers::layer(LAYER);
        let image = images.add(target_image(request.width, request.height));
        let camera = commands
            .spawn((
                Camera3d::default(),
                Camera {
                    // Before the window camera, so the view on screen is drawn last.
                    order: -1,
                    ..default()
                },
                RenderTarget::Image(image.clone().into()),
                Tonemapping::KhronosPbrNeutral,
                request.pose.transform(),
                layer.clone(),
            ))
            .id();
        let mut entities = vec![camera];

        // An empty mesh asset is an error to the renderer: an empty frame is just the background.
        let mesh = (!geometry.indices.is_empty()).then(|| {
            let mut mesh = Mesh::new(
                PrimitiveTopology::TriangleList,
                RenderAssetUsages::RENDER_WORLD,
            );
            model::fill(&mut mesh, &geometry, colors);
            meshes.add(mesh)
        });
        if let Some(mesh) = &mesh {
            entities.push(
                commands
                    .spawn((
                        Mesh3d(mesh.clone()),
                        MeshMaterial3d(model.material.clone()),
                        NoFrustumCulling,
                        Pickable::IGNORE,
                        layer,
                    ))
                    .id(),
            );
        }

        stills.captured = None;
        stills.active = Some(Active {
            id: request.id,
            width: request.width,
            height: request.height,
            entities,
            image,
            mesh,
            updates: 0,
            shot: false,
        });
        return;
    }
}

fn capture(captured: On<ScreenshotCaptured>, mut stills: ResMut<Stills>) {
    stills.captured = Some(captured.image.clone());
}

/// Tightly packed RGBA8 sRGB rows, top row first, as `Still` carries them.
fn rgba(image: &Image) -> Option<Vec<u8>> {
    let mut data = image.data.clone()?;
    match image.texture_descriptor.format {
        TextureFormat::Rgba8UnormSrgb | TextureFormat::Rgba8Unorm => {}
        TextureFormat::Bgra8UnormSrgb | TextureFormat::Bgra8Unorm => {
            data.chunks_exact_mut(4).for_each(|pixel| pixel.swap(0, 2));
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
    mut redraw: MessageWriter<RequestRedraw>,
) {
    let captured = stills.captured.take();
    let Some(active) = &mut stills.active else {
        return;
    };
    // The app sleeps between events: keep it updating until the still is done.
    redraw.write(RequestRedraw);
    active.updates += 1;

    let pixels = match captured {
        Some(image) => rgba(&image).unwrap_or_default(),
        None if active.updates > GIVE_UP => {
            warn!("a still was not captured in time");
            Vec::new()
        }
        None => {
            if !active.shot
                && active.updates >= WARM_UP
                && !redraw::COMPILING.load(Ordering::Relaxed)
            {
                active.shot = true;
                commands
                    .spawn(Screenshot::image(active.image.clone()))
                    .observe(capture);
            }
            return;
        }
    };

    let active = stills.active.take().expect("checked above");
    for entity in active.entities {
        commands.entity(entity).despawn();
    }
    images.remove(&active.image);
    if let Some(mesh) = &active.mesh {
        meshes.remove(mesh);
    }
    events::still(active.id, active.width, active.height, &pixels);
}
