//! The model: one mesh and one material, updated in place for every frame.

use bevy::asset::RenderAssetUsages;
use bevy::camera::visibility::NoFrustumCulling;
use bevy::mesh::{Indices, PrimitiveTopology};
use bevy::prelude::*;
use bevy::render::render_resource::{Extent3d, Face, TextureDimension, TextureFormat};
use bevy_panorbit_camera::PanOrbitCamera;
use pipeline_proto as proto;
use pipeline_proto::flatbuffers::root;

use crate::bridge;
use crate::camera::{self, CameraReport, FrameModel, Pose};
use crate::commands;

/// Vertex data of the frame on screen, kept for ray casts.
#[derive(Default)]
pub struct Geometry {
    /// World-space vertex positions.
    pub positions: Vec<[f32; 3]>,
    /// One normal per vertex.
    pub normals: Vec<[f32; 3]>,
    /// One UV per vertex.
    pub uvs: Vec<[f32; 2]>,
    /// Triangle list into the vertices.
    pub indices: Vec<u32>,
}

impl Geometry {
    /// Centre and radius of a sphere around the model, if there is one.
    pub fn bounds(&self) -> Option<(Vec3, f32)> {
        let first = Vec3::from(*self.positions.first()?);
        let (min, max) = self
            .positions
            .iter()
            .map(|p| Vec3::from(*p))
            .fold((first, first), |(min, max), p| (min.min(p), max.max(p)));
        Some(((min + max) / 2.0, (max - min).length() / 2.0))
    }
}

/// The model entity and the assets it is drawn with.
#[derive(Resource)]
pub struct Model {
    entity: Entity,
    /// Created with the first frame: an empty mesh asset is an error to the renderer.
    mesh: Option<Handle<Mesh>>,
    /// The annotation-textured material, shared with off-screen stills.
    pub material: Handle<StandardMaterial>,
    texture: Handle<Image>,
    /// The frame on screen.
    pub geometry: Geometry,
    seen: bool,
    /// Time of the last frame that carried a keyframed camera.
    camera_time: Option<f64>,
}

/// Marks the entity that shows the model.
#[derive(Component)]
pub struct ModelMesh;

pub fn plugin(app: &mut App) {
    app.add_systems(Startup, spawn)
        .add_systems(Update, show_frame);
}

fn annotation_image(width: u32, height: u32, rgba: Vec<u8>) -> Image {
    Image::new(
        Extent3d {
            width,
            height,
            depth_or_array_layers: 1,
        },
        TextureDimension::D2,
        rgba,
        TextureFormat::Rgba8UnormSrgb,
        RenderAssetUsages::default(),
    )
}

fn spawn(
    mut commands: Commands,
    mut materials: ResMut<Assets<StandardMaterial>>,
    mut images: ResMut<Assets<Image>>,
) {
    let texture = images.add(annotation_image(1, 1, vec![255; 4]));
    let material = materials.add(StandardMaterial {
        base_color_texture: Some(texture.clone()),
        perceptual_roughness: 0.55,
        // Open surfaces show their inside too.
        double_sided: true,
        cull_mode: None::<Face>,
        ..default()
    });
    let entity = commands
        .spawn((
            ModelMesh,
            MeshMaterial3d(material.clone()),
            // The bounds change with every frame; culling a single mesh saves nothing.
            NoFrustumCulling,
            Visibility::Hidden,
        ))
        .id();
    commands.insert_resource(Model {
        entity,
        mesh: None,
        material,
        texture,
        geometry: Geometry::default(),
        seen: false,
        camera_time: None,
    });
}

/// Colours arrive as sRGB components; vertex colours are linear.
fn linear(color: &proto::Color) -> [f32; 4] {
    Color::srgba(color.r(), color.g(), color.b(), color.a())
        .to_linear()
        .to_f32_array()
}

/// Vertex data and colours of a `ScriptResponse` buffer holding a frame.
pub fn decode(bytes: &[u8]) -> Result<(Geometry, Vec<[f32; 4]>), &'static str> {
    let frame = root::<proto::ScriptResponse>(bytes)
        .ok()
        .and_then(|r| r.body_as_frame())
        .ok_or("a buffer that does not hold a frame")?;
    read(frame.mesh()).ok_or("a frame whose indices do not match its vertices")
}

/// The frame's time and the camera `t.camera` gives for it, if the script has keyframes.
fn frame_camera(bytes: &[u8]) -> Option<(f64, Pose)> {
    let frame = root::<proto::ScriptResponse>(bytes).ok()?.body_as_frame()?;
    Some((frame.time(), commands::pose(frame.camera()?)?))
}

/// Writes the vertex attributes and indices of a frame into `mesh`.
pub fn fill(mesh: &mut Mesh, geometry: &Geometry, colors: Vec<[f32; 4]>) {
    mesh.insert_attribute(Mesh::ATTRIBUTE_POSITION, geometry.positions.clone());
    mesh.insert_attribute(Mesh::ATTRIBUTE_NORMAL, geometry.normals.clone());
    mesh.insert_attribute(Mesh::ATTRIBUTE_UV_0, geometry.uvs.clone());
    mesh.insert_attribute(Mesh::ATTRIBUTE_COLOR, colors);
    mesh.insert_indices(Indices::U32(geometry.indices.clone()));
}

fn read(mesh: Option<proto::Mesh>) -> Option<(Geometry, Vec<[f32; 4]>)> {
    let Some(mesh) = mesh else {
        return Some(Default::default());
    };
    let positions: Vec<_> = mesh
        .positions()
        .into_iter()
        .flatten()
        .map(|p| [p.x(), p.y(), p.z()])
        .collect();
    let count = positions.len();

    let mut normals: Vec<_> = mesh
        .normals()
        .into_iter()
        .flatten()
        .map(|n| [n.x(), n.y(), n.z()])
        .collect();
    let mut uvs: Vec<_> = mesh
        .uvs()
        .into_iter()
        .flatten()
        .map(|uv| [uv.x(), uv.y()])
        .collect();
    let mut colors: Vec<_> = mesh.colors().into_iter().flatten().map(linear).collect();
    normals.resize(count, [0.0, 1.0, 0.0]);
    uvs.resize(count, [0.0; 2]);
    colors.resize(count, [1.0; 4]);

    let indices: Vec<u32> = mesh.indices().into_iter().flatten().collect();
    if !indices.len().is_multiple_of(3) || indices.iter().any(|&i| i as usize >= count) {
        return None;
    }
    Some((
        Geometry {
            positions,
            normals,
            uvs,
            indices,
        },
        colors,
    ))
}

/// Puts the newest queued frame on screen, and moves the camera along the
/// script's keyframes when the frame's time changed and no button holds it.
#[allow(clippy::too_many_arguments)]
pub fn show_frame(
    mut commands: Commands,
    mut model: ResMut<Model>,
    mut meshes: ResMut<Assets<Mesh>>,
    mut visibility: Single<&mut Visibility, With<ModelMesh>>,
    mut frame_model: MessageWriter<FrameModel>,
    mut orbit: Single<&mut PanOrbitCamera>,
    buttons: Res<ButtonInput<MouseButton>>,
    mut report: ResMut<CameraReport>,
) {
    let Some(bytes) = bridge::take_frame() else {
        return;
    };
    let keyed = frame_camera(&bytes);
    if let Some((time, pose)) = keyed {
        let held = buttons.pressed(orbit.button_orbit) || buttons.pressed(orbit.button_pan);
        // Reloading the script at the same time leaves an orbited camera alone.
        if !held && model.camera_time != Some(time) {
            camera::set_pose(&mut orbit, &pose);
            report.force = true;
        }
    }
    model.camera_time = keyed.map(|(time, _)| time);
    let (geometry, colors) = match decode(&bytes) {
        Ok(decoded) => decoded,
        Err(problem) => {
            warn!("ignored {problem}");
            return;
        }
    };
    let empty = geometry.indices.is_empty();
    match &model.mesh {
        // Updating the asset in place keeps its GPU buffers and the entity as they are.
        Some(handle) => {
            if let Some(mut mesh) = meshes.get_mut(handle) {
                fill(&mut mesh, &geometry, colors);
            }
        }
        None if !empty => {
            let mut mesh = Mesh::new(
                PrimitiveTopology::TriangleList,
                RenderAssetUsages::default(),
            );
            fill(&mut mesh, &geometry, colors);
            let handle = meshes.add(mesh);
            commands.entity(model.entity).insert(Mesh3d(handle.clone()));
            model.mesh = Some(handle);
        }
        None => {}
    }

    **visibility = if empty {
        Visibility::Hidden
    } else {
        Visibility::Visible
    };
    model.geometry = geometry;

    if !empty && !model.seen {
        model.seen = true;
        if keyed.is_none() {
            frame_model.write(FrameModel::default());
        }
    }
}

impl Model {
    /// Replaces the annotation texture with tightly packed RGBA rows, top row first.
    pub fn set_texture(
        &self,
        width: u32,
        height: u32,
        rgba: &[u8],
        images: &mut Assets<Image>,
        materials: &mut Assets<StandardMaterial>,
    ) {
        if width == 0 || height == 0 || rgba.len() != width as usize * height as usize * 4 {
            warn!(
                "ignored a {width}x{height} texture with {} bytes",
                rgba.len()
            );
            return;
        }
        let Some(mut image) = images.get_mut(&self.texture) else {
            return;
        };
        *image = annotation_image(width, height, rgba.to_vec());
        // A resized image gets a new GPU texture; touching the material rebinds it.
        let _ = materials.get_mut(&self.material);
    }
}
