//! A frame's triangles split by how they are drawn: the textured model and
//! the untextured drawing (lines, polygons, text), each opaque or blended.

use bevy::asset::RenderAssetUsages;
use bevy::mesh::{Indices, PrimitiveTopology};
use bevy::prelude::*;

use crate::style::Style;

/// Vertex data of one frame mesh.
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
    /// Ranges `[start, end)` of `indices` drawn unlit, ascending.
    pub unlit: Vec<[usize; 2]>,
}

impl Geometry {
    /// Centre and radius of a sphere around the vertices, if there are any.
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

/// The ways triangles are drawn, in the order of [`Parts::meshes`].
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum Kind {
    Model,
    ModelBlend,
    Drawing,
    DrawingBlend,
    /// Drawings that ignore the lights in lit views (flat shapes, text).
    Unlit,
    UnlitBlend,
}

impl Kind {
    pub const ALL: [Kind; 6] = [
        Kind::Model,
        Kind::ModelBlend,
        Kind::Drawing,
        Kind::DrawingBlend,
        Kind::Unlit,
        Kind::UnlitBlend,
    ];

    /// Whether the kind's material ignores the lights.
    pub fn unlit(self) -> bool {
        matches!(self, Kind::Unlit | Kind::UnlitBlend)
    }
}

/// Every part of a frame: a mesh per [`Kind`], `None` where it has no
/// triangles (an empty mesh asset is an error to the renderer).
pub struct Parts {
    pub meshes: [Option<Mesh>; 6],
}

/// Splits the triangles of `indices` into opaque and blended ones:
/// translucent triangles blend, and with flat shading everything does, so
/// triangles paint over each other in order.
fn split(indices: &[u32], colors: &[[f32; 4]], blend_all: bool) -> (Vec<u32>, Vec<u32>) {
    if blend_all {
        return (Vec::new(), indices.to_vec());
    }
    let mut opaque = Vec::with_capacity(indices.len());
    let mut blend = Vec::new();
    for t in indices.as_chunks::<3>().0 {
        let translucent = t.iter().any(|&i| colors[i as usize][3] < 0.999);
        if translucent { &mut blend } else { &mut opaque }.extend_from_slice(t);
    }
    (opaque, blend)
}

/// Splits `geometry`'s indices into the lit ones and those its `unlit`
/// ranges mark.
fn lit_and_unlit(geometry: &Geometry) -> (Vec<u32>, Vec<u32>) {
    let mut lit = Vec::with_capacity(geometry.indices.len());
    let mut unlit = Vec::new();
    let mut at = 0;
    for &[start, end] in &geometry.unlit {
        // Whole triangles only, in case a range is malformed.
        let (start, end) = (start - start % 3, end - end % 3);
        if start < at || end > geometry.indices.len() {
            continue;
        }
        lit.extend_from_slice(&geometry.indices[at..start]);
        unlit.extend_from_slice(&geometry.indices[start..end]);
        at = end;
    }
    lit.extend_from_slice(&geometry.indices[at..]);
    (lit, unlit)
}

/// Where Khronos PBR Neutral tone mapping starts to compress highlights.
const NEUTRAL_START: f32 = 0.8 - 0.04;
/// Brightest peak (after tone mapping) [`untonemapped`] aims for.
const NEUTRAL_MAX: f32 = 0.995;

/// The colour that Khronos PBR Neutral (the lit views' tone mapping) maps
/// back to about `color`, so unlit drawings show their own colours in lit
/// views. Inverts the highlight compression and ignores its slight
/// desaturation.
fn untonemapped([r, g, b, a]: [f32; 4]) -> [f32; 4] {
    let peak = r.max(g).max(b);
    if peak <= NEUTRAL_START {
        return [r, g, b, a];
    }
    let d = 1.0 - NEUTRAL_START;
    let wanted = peak.min(NEUTRAL_MAX);
    let input = d * d / (1.0 - wanted) - d + NEUTRAL_START;
    let scale = input / peak;
    [r * scale, g * scale, b * scale, a]
}

fn mesh(geometry: &Geometry, colors: &[[f32; 4]], indices: Vec<u32>) -> Option<Mesh> {
    if indices.is_empty() {
        return None;
    }
    let mut mesh = Mesh::new(
        PrimitiveTopology::TriangleList,
        RenderAssetUsages::default(),
    );
    mesh.insert_attribute(Mesh::ATTRIBUTE_POSITION, geometry.positions.clone());
    mesh.insert_attribute(Mesh::ATTRIBUTE_NORMAL, geometry.normals.clone());
    mesh.insert_attribute(Mesh::ATTRIBUTE_UV_0, geometry.uvs.clone());
    mesh.insert_attribute(Mesh::ATTRIBUTE_COLOR, colors.to_vec());
    mesh.insert_indices(Indices::U32(indices));
    Some(mesh)
}

impl Parts {
    /// The parts of a frame's model and drawing meshes.
    pub fn new(
        model: &Geometry,
        model_colors: &[[f32; 4]],
        drawing: &Geometry,
        drawing_colors: &[[f32; 4]],
        style: &Style,
    ) -> Parts {
        let flat = style.flat();
        let (model_opaque, model_blend) = split(&model.indices, model_colors, flat);
        // Flat views draw everything unlit and in order, in one mesh.
        let (lit, unlit) = if flat {
            (drawing.indices.clone(), Vec::new())
        } else {
            lit_and_unlit(drawing)
        };
        let (drawing_opaque, drawing_blend) = split(&lit, drawing_colors, flat);
        let (unlit_opaque, unlit_blend) = split(&unlit, drawing_colors, flat);
        let unlit_colors: Vec<[f32; 4]> = if unlit.is_empty() {
            Vec::new()
        } else {
            drawing_colors.iter().copied().map(untonemapped).collect()
        };
        Parts {
            meshes: [
                mesh(model, model_colors, model_opaque),
                mesh(model, model_colors, model_blend),
                mesh(drawing, drawing_colors, drawing_opaque),
                mesh(drawing, drawing_colors, drawing_blend),
                mesh(drawing, &unlit_colors, unlit_opaque),
                mesh(drawing, &unlit_colors, unlit_blend),
            ],
        }
    }
}
