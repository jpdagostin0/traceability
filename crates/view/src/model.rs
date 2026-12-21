//! The model: the frame's meshes, updated in place for every frame.

use bevy::asset::RenderAssetUsages;
use bevy::camera::visibility::NoFrustumCulling;
use bevy::prelude::*;
use bevy::render::render_resource::{Extent3d, Face, TextureDimension, TextureFormat};
use bevy_panorbit_camera::PanOrbitCamera;
use pipeline_proto as proto;
use pipeline_proto::flatbuffers::{Vector, root};

use crate::bridge;
use crate::camera::{self, CameraReport, FrameModel, Pose};
use crate::commands;
use crate::parts::{Kind, Parts, Viewer};
use crate::style::Style;

pub use crate::parts::Geometry;

/// Drawings render this much closer than surfaces at the same depth, so a
/// line drawn on a surface does not fight with it.
const DRAWING_DEPTH_BIAS: f32 = 16.0;

/// One of the meshes a frame is drawn with.
struct Layer {
    entity: Entity,
    /// Created with the first frame that has triangles for it.
    mesh: Option<Handle<Mesh>>,
    material: Handle<StandardMaterial>,
}

/// The model entities and the assets they are drawn with.
#[derive(Resource)]
pub struct Model {
    /// In [`Kind::ALL`] order.
    layers: Vec<Layer>,
    texture: Handle<Image>,
    /// The model mesh of the frame on screen, for picking (drawings are not picked).
    pub geometry: Geometry,
    /// Centre and radius of a sphere around the model and its drawings.
    pub bounds: Option<(Vec3, f32)>,
    /// Set once a model was framed or a camera pose was given: later frames
    /// leave the camera where it is.
    seen: bool,
    /// Time of the last frame that carried a keyframed camera.
    camera_time: Option<f64>,
}

/// Marks the entities that show the model and its drawings.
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
    let layers = Kind::ALL
        .map(|kind| {
            let textured = matches!(kind, Kind::Model | Kind::ModelBlend);
            let blend = matches!(
                kind,
                Kind::ModelBlend | Kind::DrawingBlend | Kind::UnlitBlend
            );
            let material = materials.add(StandardMaterial {
                base_color_texture: textured.then(|| texture.clone()),
                perceptual_roughness: 0.55,
                // Open surfaces show their inside too.
                double_sided: true,
                cull_mode: None::<Face>,
                alpha_mode: if blend {
                    AlphaMode::Blend
                } else {
                    AlphaMode::Opaque
                },
                unlit: kind.unlit(),
                depth_bias: match kind {
                    Kind::Model | Kind::ModelBlend => 0.0,
                    _ => DRAWING_DEPTH_BIAS,
                },
                ..default()
            });
            let entity = commands
                .spawn((
                    ModelMesh,
                    MeshMaterial3d(material.clone()),
                    // The bounds change with every frame; culling saves nothing.
                    NoFrustumCulling,
                    Visibility::Hidden,
                ))
                .id();
            Layer {
                entity,
                mesh: None,
                material,
            }
        })
        .into();
    commands.insert_resource(Model {
        layers,
        texture,
        geometry: Geometry::default(),
        bounds: None,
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

/// A decoded frame: its model and drawing meshes and how to show them.
pub struct Decoded {
    pub model: Geometry,
    pub model_colors: Vec<[f32; 4]>,
    pub drawing: Geometry,
    pub drawing_colors: Vec<[f32; 4]>,
    pub style: Style,
}

impl Decoded {
    pub fn parts(&self, viewer: Option<Viewer>) -> Parts {
        Parts::new(
            &self.model,
            &self.model_colors,
            &self.drawing,
            &self.drawing_colors,
            &self.style,
            viewer,
        )
    }
}

/// The meshes and style of a `ScriptResponse` buffer holding a frame.
pub fn decode(bytes: &[u8]) -> Result<Decoded, &'static str> {
    let frame = root::<proto::ScriptResponse>(bytes)
        .ok()
        .and_then(|r| r.body_as_frame())
        .ok_or("a buffer that does not hold a frame")?;
    let invalid = "a frame whose indices do not match its vertices";
    let (model, model_colors) = read(frame.mesh()).ok_or(invalid)?;
    let (drawing, drawing_colors) = read(frame.drawing()).ok_or(invalid)?;
    Ok(Decoded {
        model,
        model_colors,
        drawing,
        drawing_colors,
        style: Style::of(&frame),
    })
}

/// Whether two `ScriptResponse` frame buffers look the same in the view:
/// the same meshes, view options and keyframed camera. Their times, measures
/// and annotations (drawn by the page) may differ.
pub fn same_picture(a: &[u8], b: &[u8]) -> bool {
    let frame = |bytes| {
        root::<proto::ScriptResponse>(bytes)
            .ok()
            .and_then(|r| r.body_as_frame())
    };
    let (Some(a), Some(b)) = (frame(a), frame(b)) else {
        return false;
    };
    a.camera() == b.camera()
        && Style::of(&a) == Style::of(&b)
        && same_mesh(a.mesh(), b.mesh())
        && same_mesh(a.drawing(), b.drawing())
}

fn same_mesh(a: Option<proto::Mesh>, b: Option<proto::Mesh>) -> bool {
    fn bytes<T>(vector: Option<Vector<'_, T>>) -> &[u8] {
        vector.map_or(&[], |v| v.bytes())
    }
    match (a, b) {
        (None, None) => true,
        (Some(a), Some(b)) => {
            bytes(a.indices()) == bytes(b.indices())
                && bytes(a.positions()) == bytes(b.positions())
                && bytes(a.colors()) == bytes(b.colors())
                && bytes(a.normals()) == bytes(b.normals())
                && bytes(a.uvs()) == bytes(b.uvs())
                && bytes(a.unlit()) == bytes(b.unlit())
        }
        _ => false,
    }
}

/// The frame's time and the camera `t.camera` gives for it, if the script has keyframes.
fn frame_camera(bytes: &[u8]) -> Option<(f64, Pose)> {
    let frame = root::<proto::ScriptResponse>(bytes).ok()?.body_as_frame()?;
    Some((frame.time(), commands::pose(frame.camera()?)?))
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
    let unlit: Vec<u32> = mesh.unlit().into_iter().flatten().collect();
    let unlit = unlit
        .as_chunks::<2>()
        .0
        .iter()
        .map(|&[start, end]| {
            [
                start.min(end) as usize,
                end.min(indices.len() as u32) as usize,
            ]
        })
        .collect();
    Some((
        Geometry {
            positions,
            normals,
            uvs,
            indices,
            unlit,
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
    mut visibility: Query<&mut Visibility, With<ModelMesh>>,
    mut frame_model: MessageWriter<FrameModel>,
    mut orbit: Single<&mut PanOrbitCamera>,
    camera: Single<&Transform, With<PanOrbitCamera>>,
    buttons: Res<ButtonInput<MouseButton>>,
    mut report: ResMut<CameraReport>,
    mut style: ResMut<Style>,
) {
    let Some(bytes) = bridge::take_frame() else {
        return;
    };
    let keyed = frame_camera(&bytes);
    // Translucent triangles are sorted for where the camera will stand.
    let mut viewer = Viewer::of(&camera);
    if let Some((time, pose)) = keyed {
        let held = buttons.pressed(orbit.button_orbit) || buttons.pressed(orbit.button_pan);
        // Reloading the script at the same time leaves an orbited camera alone.
        if !held && model.camera_time != Some(time) {
            camera::set_pose(&mut orbit, &pose);
            report.force = true;
            viewer = Viewer::of(&pose.transform(style.orthographic));
        }
    }
    model.camera_time = keyed.map(|(time, _)| time);
    let decoded = match decode(&bytes) {
        Ok(decoded) => decoded,
        Err(problem) => {
            warn!("ignored {problem}");
            return;
        }
    };
    // A view that cannot orbit faces the xy plane unless keys place the camera.
    let turned_flat = style.orbit && !decoded.style.orbit;
    style.set_if_neq(decoded.style);

    let parts = decoded.parts(Some(viewer));
    for (layer, part) in model.layers.iter_mut().zip(parts.meshes) {
        let shown = part.is_some();
        match (part, &layer.mesh) {
            // Updating the asset in place keeps the entity as it is.
            (Some(part), Some(handle)) => {
                if let Some(mut mesh) = meshes.get_mut(handle) {
                    *mesh = part;
                }
            }
            (Some(part), None) => {
                let handle = meshes.add(part);
                commands.entity(layer.entity).insert(Mesh3d(handle.clone()));
                layer.mesh = Some(handle);
            }
            (None, _) => {}
        }
        if let Ok(mut visibility) = visibility.get_mut(layer.entity) {
            *visibility = if shown {
                Visibility::Visible
            } else {
                Visibility::Hidden
            };
        }
    }

    let empty = decoded.model.indices.is_empty() && decoded.drawing.indices.is_empty();
    model.bounds = union(decoded.model.bounds(), decoded.drawing.bounds());
    model.geometry = decoded.model;
    if keyed.is_none() && (turned_flat || (!empty && !model.seen)) {
        frame_model.write(FrameModel {
            angles: (!decoded.style.orbit).then_some((0.0, 0.0)),
            keep_angles: false,
            instant: false,
        });
    }
    if !empty {
        model.seen = true;
    }
}

/// A sphere around both spheres.
fn union(a: Option<(Vec3, f32)>, b: Option<(Vec3, f32)>) -> Option<(Vec3, f32)> {
    match (a, b) {
        (Some((ca, ra)), Some((cb, rb))) => {
            let d = ca.distance(cb);
            if d + rb <= ra {
                Some((ca, ra))
            } else if d + ra <= rb {
                Some((cb, rb))
            } else {
                let r = (d + ra + rb) / 2.0;
                Some((ca + (cb - ca).normalize_or_zero() * (r - ra), r))
            }
        }
        (a, b) => a.or(b),
    }
}

impl Model {
    /// The material of the part of kind `kind`.
    pub fn material(&self, kind: Kind) -> &Handle<StandardMaterial> {
        &self.layers[Kind::index(kind)].material
    }

    /// Keeps a pose set before the first model arrives: that frame must not
    /// reframe the camera away from it.
    pub fn keep_pose(&mut self) {
        self.seen = true;
    }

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
        // A resized image gets a new GPU texture; touching the materials rebinds it.
        for kind in [Kind::Model, Kind::ModelBlend] {
            let _ = materials.get_mut(self.material(kind));
        }
    }
}
