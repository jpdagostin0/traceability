//! Clipping drawn triangles to rectangles (`pl:clip`).
//!
//! Clipping runs on the finished triangles, so every kind of drawing (strokes,
//! fills, dots, tips, glyphs) is cut the same way. Each triangle is clipped
//! with Sutherland-Hodgman against the rectangles' edges; the corners of the
//! result are barycentric weights of the original corners, so positions,
//! normals and colours all interpolate linearly.

use glam::{DMat4, DVec2, DVec3};

use super::reserve;
use crate::mesh::{Mesh, MeshError};

/// An axis-aligned rectangle in the xy plane of some transform: a slab that
/// keeps what lies over the rectangle at any depth.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct ClipRect {
    /// World to rectangle coordinates.
    pub to_local: DMat4,
    pub min: DVec2,
    pub max: DVec2,
}

impl ClipRect {
    /// Signed distances of a local point inside the four edges.
    fn distances(&self, p: DVec3) -> [f64; 4] {
        [
            p.x - self.min.x,
            self.max.x - p.x,
            p.y - self.min.y,
            self.max.y - p.y,
        ]
    }
}

/// Cuts the triangles of `mesh` from index `start` on to the inside of every
/// rectangle in `rects`.
pub fn clip(mesh: &mut Mesh, start: usize, rects: &[ClipRect]) -> Result<(), MeshError> {
    if rects.is_empty() || start >= mesh.indices.len() {
        return Ok(());
    }
    let triangles = mesh.indices.split_off(start);
    let Some(&first) = triangles.iter().min() else {
        return Ok(());
    };
    for tri in triangles.as_chunks::<3>().0 {
        let corners = tri.map(|i| DVec3::from(mesh.positions[i as usize].map(f64::from)));
        // Each rectangle sees the corners in its own coordinates; points
        // inside the triangle are the same weights of those.
        let local: Vec<[DVec3; 3]> = rects
            .iter()
            .map(|r| corners.map(|c| r.to_local.transform_point3(c)))
            .collect();
        let mut polygon = vec![DVec3::X, DVec3::Y, DVec3::Z];
        for (rect, local) in rects.iter().zip(&local) {
            for edge in 0..4 {
                let distance = |w: DVec3| {
                    let p = local[0] * w.x + local[1] * w.y + local[2] * w.z;
                    rect.distances(p)[edge]
                };
                polygon = clip_edge(&polygon, distance);
                if polygon.len() < 3 {
                    break;
                }
            }
            if polygon.len() < 3 {
                break;
            }
        }
        if polygon.len() < 3 {
            continue;
        }
        let mut ids = Vec::with_capacity(polygon.len());
        for w in &polygon {
            ids.push(corner_vertex(mesh, tri, *w)?);
        }
        for k in 1..ids.len() - 1 {
            mesh.indices
                .extend_from_slice(&[ids[0], ids[k], ids[k + 1]]);
        }
    }
    drop_unused(mesh, start, first as usize);
    Ok(())
}

/// Removes the vertices from `first` on that no triangle from index `start`
/// on uses any more. Earlier triangles only use vertices before `first`.
fn drop_unused(mesh: &mut Mesh, start: usize, first: usize) {
    let mut used = vec![false; mesh.positions.len() - first];
    for &i in &mesh.indices[start..] {
        used[i as usize - first] = true;
    }
    let mut remap = vec![0u32; used.len()];
    let mut next = first;
    for (k, &keep) in used.iter().enumerate() {
        if keep {
            let from = first + k;
            mesh.positions[next] = mesh.positions[from];
            mesh.normals[next] = mesh.normals[from];
            mesh.uvs[next] = mesh.uvs[from];
            mesh.colors[next] = mesh.colors[from];
            remap[k] = next as u32;
            next += 1;
        }
    }
    mesh.positions.truncate(next);
    mesh.normals.truncate(next);
    mesh.uvs.truncate(next);
    mesh.colors.truncate(next);
    for i in &mut mesh.indices[start..] {
        *i = remap[*i as usize - first];
    }
}

/// The part of a convex polygon (barycentric weights) where `distance` is
/// not negative, in the same winding.
fn clip_edge(polygon: &[DVec3], distance: impl Fn(DVec3) -> f64) -> Vec<DVec3> {
    let d: Vec<f64> = polygon.iter().map(|&w| distance(w)).collect();
    if d.iter().all(|&x| x >= 0.0) {
        return polygon.to_vec();
    }
    let mut out = Vec::with_capacity(polygon.len() + 1);
    for i in 0..polygon.len() {
        let j = (i + 1) % polygon.len();
        let (a, b, da, db) = (polygon[i], polygon[j], d[i], d[j]);
        if da >= 0.0 {
            out.push(a);
        }
        if (da >= 0.0) != (db >= 0.0) {
            out.push(a + (b - a) * (da / (da - db)));
        }
    }
    out
}

/// The vertex at weights `w` of triangle `tri`: an original corner when the
/// weights pick one, else a new vertex blending the corners.
fn corner_vertex(mesh: &mut Mesh, tri: &[u32], w: DVec3) -> Result<u32, MeshError> {
    for (k, unit) in [DVec3::X, DVec3::Y, DVec3::Z].into_iter().enumerate() {
        if w == unit {
            return Ok(tri[k]);
        }
    }
    reserve(mesh, 1)?;
    let position = blend(&mesh.positions, tri, w);
    let normal = DVec3::from(blend(&mesh.normals, tri, w).map(f64::from))
        .try_normalize()
        .unwrap_or(DVec3::Z)
        .as_vec3()
        .to_array();
    let uv = blend(&mesh.uvs, tri, w);
    let color = blend(&mesh.colors, tri, w);
    let index = mesh.positions.len() as u32;
    mesh.positions.push(position);
    mesh.normals.push(normal);
    mesh.uvs.push(uv);
    mesh.colors.push(color);
    Ok(index)
}

/// The attribute of the corners of `tri` blended by weights `w`.
fn blend<const N: usize>(values: &[[f32; N]], tri: &[u32], w: DVec3) -> [f32; N] {
    let w = w.to_array();
    std::array::from_fn(|d| {
        (0..3)
            .map(|k| f64::from(values[tri[k] as usize][d]) * w[k])
            .sum::<f64>() as f32
    })
}
