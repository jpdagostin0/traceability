//! Filled polygons and outlines, tessellated with lyon.

use glam::DVec3;
use lyon_tessellation::math::point;
use lyon_tessellation::path::Path;
use lyon_tessellation::{BuffersBuilder, FillOptions, FillTessellator, FillVertex, VertexBuffers};

use super::{reserve, vertex};
use crate::mesh::{Mesh, MeshError};

/// Triangles of a 2D shape: vertices and a triangle list.
#[derive(Clone, Debug, Default, PartialEq)]
pub struct Triangles {
    pub vertices: Vec<[f32; 2]>,
    pub indices: Vec<u32>,
    /// Per-vertex sRGB colours that replace the placed colour (keeping its
    /// opacity), such as TeX's `\color`; empty when every vertex takes it.
    pub tints: Vec<Option<[f32; 3]>>,
}

impl Triangles {
    /// Appends `other`, every vertex of it tinted `tint`.
    pub fn append(&mut self, other: Triangles, tint: Option<[f32; 3]>) {
        let first = self.vertices.len() as u32;
        if tint.is_some() || !self.tints.is_empty() {
            self.tints.resize(self.vertices.len(), None);
            self.tints
                .extend(std::iter::repeat_n(tint, other.vertices.len()));
        }
        self.vertices.extend(other.vertices);
        self.indices
            .extend(other.indices.iter().map(|&i| first + i));
    }
}

/// Tessellates `path` with the non-zero rule; `tolerance` bounds the error
/// of flattened curves.
pub fn fill_path(path: &Path, tolerance: f32) -> Triangles {
    let mut buffers: VertexBuffers<[f32; 2], u32> = VertexBuffers::new();
    let result = FillTessellator::new().tessellate_path(
        path,
        &FillOptions::non_zero().with_tolerance(tolerance),
        &mut BuffersBuilder::new(&mut buffers, |v: FillVertex| v.position().to_array()),
    );
    // A path lyon cannot tessellate (non-finite input) fills nothing.
    if result.is_err() {
        return Triangles::default();
    }
    Triangles {
        vertices: buffers.vertices,
        indices: buffers.indices,
        tints: Vec::new(),
    }
}

/// Appends 2D triangles placed by `origin + x * right + y * up`.
pub fn place(
    mesh: &mut Mesh,
    triangles: &Triangles,
    origin: DVec3,
    right: DVec3,
    up: DVec3,
    color: [f32; 4],
) -> Result<(), MeshError> {
    reserve(mesh, triangles.vertices.len())?;
    let normal = right.cross(up);
    let first = mesh.positions.len() as u32;
    for (i, &[x, y]) in triangles.vertices.iter().enumerate() {
        let color = match triangles.tints.get(i).copied().flatten() {
            Some([r, g, b]) => [r, g, b, color[3]],
            None => color,
        };
        vertex(
            mesh,
            origin + f64::from(x) * right + f64::from(y) * up,
            normal,
            color,
        );
    }
    mesh.indices
        .extend(triangles.indices.iter().map(|&i| first + i));
    Ok(())
}

/// Fills the polygon through `points`. Points off its best-fit plane are
/// flattened onto it; self-intersections follow the non-zero rule.
pub fn polygon(mesh: &mut Mesh, points: &[DVec3], color: [f32; 4]) -> Result<(), MeshError> {
    if points.len() < 3 {
        return Ok(());
    }
    // Newell's method: the area-weighted normal of a possibly non-planar loop.
    let normal = points
        .iter()
        .zip(points.iter().cycle().skip(1))
        .fold(DVec3::ZERO, |n, (a, b)| n + a.cross(*b));
    let Some(normal) = normal.try_normalize() else {
        return Ok(());
    };
    let centre = points.iter().sum::<DVec3>() / points.len() as f64;
    let right = normal.any_orthonormal_vector();
    let up = normal.cross(right);
    let mut builder = Path::builder();
    for (i, p) in points.iter().enumerate() {
        let q = *p - centre;
        let at = point(q.dot(right) as f32, q.dot(up) as f32);
        if i == 0 {
            builder.begin(at);
        } else {
            builder.line_to(at);
        }
    }
    builder.end(true);
    let triangles = fill_path(&builder.build(), 1e-3);
    place(mesh, &triangles, centre, right, up, color)
}
