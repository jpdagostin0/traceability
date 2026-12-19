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

    /// Position in [`Kind::ALL`].
    pub fn index(self) -> usize {
        Kind::ALL.iter().position(|k| *k == self).unwrap_or(0)
    }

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

/// Where a translucent frame is seen from: the eye and the direction
/// pointing back at it, for sorting blended triangles.
#[derive(Clone, Copy, Debug)]
pub struct Viewer {
    pub eye: Vec3,
    pub back: Vec3,
}

impl Viewer {
    /// The viewer of a camera placed by `transform`.
    pub fn of(transform: &Transform) -> Viewer {
        Viewer {
            eye: transform.translation,
            back: transform.back().as_vec3(),
        }
    }
}

/// Orders the triangles of `indices` from the farthest to the nearest seen
/// by `viewer`, so blended triangles paint over what lies behind them:
/// translucent surfaces show the surfaces and folds behind them, as
/// manim's depth-sorted 3D drawing does.
fn back_to_front(indices: Vec<u32>, positions: &[[f32; 3]], viewer: Viewer) -> Vec<u32> {
    let mut triangles: Vec<(f32, [u32; 3])> = indices
        .as_chunks::<3>()
        .0
        .iter()
        .map(|&t| {
            let centre = t
                .iter()
                .map(|&i| Vec3::from(positions[i as usize]))
                .sum::<Vec3>()
                / 3.0;
            ((centre - viewer.eye).dot(viewer.back), t)
        })
        .collect();
    triangles.sort_by(|a, b| a.0.total_cmp(&b.0));
    triangles.into_iter().flat_map(|(_, t)| t).collect()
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
/// Its desaturation of compressed highlights.
const NEUTRAL_DESATURATION: f32 = 0.15;
/// Brightest peak (after tone mapping) [`untonemapped`] aims for.
const NEUTRAL_MAX: f32 = 0.995;

/// The colour Khronos PBR Neutral (the lit views' tone mapping, see Bevy's
/// `tonemapping_pbr_neutral`) maps to `color`, so unlit drawings show their
/// own colours in lit views.
///
/// The tone mapper first darkens by a small offset, then compresses peaks
/// above [`NEUTRAL_START`] and pulls them towards grey, so a saturated colour
/// can only come out exactly up to some brightness; brighter ones keep their
/// hue and come out at that brightness.
fn untonemapped([r, g, b, a]: [f32; 4]) -> [f32; 4] {
    let peak = r.max(g).max(b);
    let offset_color = if peak <= NEUTRAL_START {
        [r, g, b]
    } else {
        let d = 1.0 - NEUTRAL_START;
        // Peak `p` becomes `q = 1 - d^2 / (p + d - start)`, and the scaled
        // colour is mixed with grey `q` by `1 - 1 / (k (p - q) + 1)`; the mix
        // may lift the smallest channel to at most its share of the peak.
        let share = r.min(g).min(b).max(0.0) / peak;
        let brightest = if share >= 1.0 {
            1.0
        } else {
            // The largest q with k (p - q) <= share / (1 - share):
            // x = 1 - q solves x^2 - (room + 2d) x + d^2 = 0.
            let room = share / (1.0 - share) / NEUTRAL_DESATURATION;
            let sum = room + 2.0 * d;
            1.0 - (sum - (sum * sum - 4.0 * d * d).max(0.0).sqrt()) / 2.0
        };
        let q = peak.min(brightest).min(NEUTRAL_MAX);
        let p = d * d / (1.0 - q) - d + NEUTRAL_START;
        let mix = 1.0 - 1.0 / (NEUTRAL_DESATURATION * (p - q) + 1.0);
        [r, g, b].map(|c| ((c * q / peak - mix * q) / (1.0 - mix)).max(0.0) * p / q)
    };
    // The offset is 0.04, or `x - 6.25 x^2` below a smallest channel of 0.08.
    let low = offset_color[0]
        .min(offset_color[1])
        .min(offset_color[2])
        .max(0.0);
    let offset = if low >= 0.04 {
        0.04
    } else {
        0.4 * low.sqrt() - low
    };
    let [r, g, b] = offset_color.map(|c| c + offset);
    [r, g, b, a]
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
    /// The parts of a frame's model and drawing meshes; lit views seen by
    /// `viewer` sort their translucent model triangles back to front.
    pub fn new(
        model: &Geometry,
        model_colors: &[[f32; 4]],
        drawing: &Geometry,
        drawing_colors: &[[f32; 4]],
        style: &Style,
        viewer: Option<Viewer>,
    ) -> Parts {
        let flat = style.flat();
        let (model_opaque, mut model_blend) = split(&model.indices, model_colors, flat);
        if let (false, Some(viewer)) = (flat, viewer) {
            model_blend = back_to_front(model_blend, &model.positions, viewer);
        }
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
