//! Tessellation of parametric surfaces into an indexed triangle mesh.

use glam::DVec3;

mod patch;

pub use patch::{Patch, UvRect};

/// Most vertices one frame may hold, to keep a runaway script from
/// exhausting memory.
pub const MAX_VERTICES: usize = 1 << 21;

/// Largest segment count along one parameter.
pub const MAX_SEGMENTS: u32 = 1024;

/// Indexed triangle list with per-vertex attributes; all vertex arrays have
/// the same length.
#[derive(Clone, Debug, Default, PartialEq)]
pub struct Mesh {
    /// Vertex positions after the pass transform.
    pub positions: Vec<[f32; 3]>,
    /// Unit length, pointing outwards on closed surfaces.
    pub normals: Vec<[f32; 3]>,
    /// Surface parameters remapped to `[0, 1]`.
    pub uvs: Vec<[f32; 2]>,
    /// Linear RGBA as given by the script.
    pub colors: Vec<[f32; 4]>,
    /// Counter-clockwise triangles seen from the side the normals face.
    pub indices: Vec<u32>,
    /// Ranges `[start, end)` of `indices` drawn unlit (text), ascending.
    pub unlit: Vec<[u32; 2]>,
}

impl Mesh {
    /// Empties the mesh, keeping its allocations.
    pub fn clear(&mut self) {
        self.positions.clear();
        self.normals.clear();
        self.uvs.clear();
        self.colors.clear();
        self.indices.clear();
        self.unlit.clear();
    }

    /// Marks the indices from `start` to the end as unlit.
    pub fn mark_unlit(&mut self, start: usize) {
        let (start, end) = (start as u32, self.indices.len() as u32);
        if start == end {
            return;
        }
        match self.unlit.last_mut() {
            Some(last) if last[1] == start => last[1] = end,
            _ => self.unlit.push([start, end]),
        }
    }

    /// Number of vertices.
    pub fn vertex_count(&self) -> usize {
        self.positions.len()
    }

    /// Number of triangles.
    pub fn triangle_count(&self) -> usize {
        self.indices.len() / 3
    }
}

/// Tessellation density: `nu` by `nv` quads, `(nu + 1) * (nv + 1)` vertices.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct Grid {
    /// Quads along `u`.
    pub nu: u32,
    /// Quads along `v`.
    pub nv: u32,
}

impl Grid {
    /// The default density of `t.surface.segments`.
    pub const DEFAULT: Grid = Grid { nu: 64, nv: 32 };

    /// Validates a segment count pair.
    pub fn new(nu: u32, nv: u32) -> Option<Grid> {
        let ok = |n| (1..=MAX_SEGMENTS).contains(&n);
        (ok(nu) && ok(nv)).then_some(Grid { nu, nv })
    }

    /// Number of grid vertices.
    pub fn vertex_count(self) -> usize {
        (self.nu as usize + 1) * (self.nv as usize + 1)
    }

    /// Grid parameters of vertex `index` (row-major, `u` varying fastest),
    /// each in `[0, 1]`.
    pub fn uv(self, index: usize) -> (f64, f64) {
        let row = self.nu as usize + 1;
        let (i, j) = (index % row, index / row);
        (i as f64 / f64::from(self.nu), j as f64 / f64::from(self.nv))
    }
}

/// Why a surface could not be added.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum MeshError {
    /// The frame would exceed [`MAX_VERTICES`].
    TooLarge,
    /// The point count does not match the grid.
    PointCount,
}

impl std::fmt::Display for MeshError {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        match self {
            MeshError::TooLarge => write!(f, "the frame has more than {MAX_VERTICES} vertices"),
            MeshError::PointCount => write!(f, "point count does not match the grid"),
        }
    }
}

impl std::error::Error for MeshError {}

/// Turns grids of points into mesh triangles. Holds scratch buffers so that
/// steady-state tessellation does not allocate.
#[derive(Debug, Default)]
pub struct Tessellator {
    normals: Vec<DVec3>,
    /// Grid indices of the boundary vertices, where seams and poles live.
    boundary: Vec<u32>,
    /// Boundary slot of each grid index, `u32::MAX` inside.
    slot_of: Vec<u32>,
    /// Union-find parents over boundary slots.
    parent: Vec<u32>,
    order: Vec<u32>,
    sums: Vec<DVec3>,
    edges: Vec<(u32, u32)>,
}

impl Tessellator {
    /// Appends the surface through `points` (grid order, `u` fastest) to
    /// `mesh` in `color`.
    ///
    /// Boundary vertices that coincide (a seam where the surface closes, or a
    /// pole) share one normal, so shading is continuous across them. When
    /// every boundary edge is matched by another, the surface is closed and
    /// its triangles are oriented to give a positive volume.
    pub fn add(
        &mut self,
        grid: Grid,
        points: &[DVec3],
        color: [f32; 4],
        mesh: &mut Mesh,
    ) -> Result<(), MeshError> {
        let n = grid.vertex_count();
        if points.len() != n {
            return Err(MeshError::PointCount);
        }
        let base = mesh.positions.len();
        if base + n > MAX_VERTICES {
            return Err(MeshError::TooLarge);
        }

        let first_index = mesh.indices.len();
        self.triangulate(grid, points, base as u32, mesh);
        self.weld(grid, points);
        if self.is_closed(grid) && signed_volume(points, &mesh.indices[first_index..], base) < 0.0 {
            for t in mesh.indices[first_index..].as_chunks_mut::<3>().0 {
                t.swap(1, 2);
            }
            for normal in &mut self.normals {
                *normal = -*normal;
            }
        }

        let row = grid.nu as usize + 1;
        let (du, dv) = (1.0 / grid.nu as f32, 1.0 / grid.nv as f32);
        mesh.positions
            .extend(points.iter().map(|p| p.as_vec3().to_array()));
        mesh.normals
            .extend(self.normals.iter().map(|&n| unit_normal(n)));
        mesh.uvs
            .extend((0..n).map(|k| [(k % row) as f32 * du, (k / row) as f32 * dv]));
        mesh.colors.extend(std::iter::repeat_n(color, n));
        Ok(())
    }

    /// Emits two triangles per quad and accumulates area-weighted face
    /// normals per vertex.
    fn triangulate(&mut self, grid: Grid, points: &[DVec3], base: u32, mesh: &mut Mesh) {
        self.normals.clear();
        self.normals.resize(points.len(), DVec3::ZERO);
        let row = grid.nu + 1;
        mesh.indices
            .reserve(grid.nu as usize * grid.nv as usize * 6);
        for j in 0..grid.nv {
            for i in 0..grid.nu {
                let a = j * row + i;
                let (b, c, d) = (a + 1, a + row + 1, a + row);
                for [x, y, z] in [[a, b, c], [a, c, d]] {
                    let (px, py, pz) = (points[x as usize], points[y as usize], points[z as usize]);
                    let face = (py - px).cross(pz - px);
                    self.normals[x as usize] += face;
                    self.normals[y as usize] += face;
                    self.normals[z as usize] += face;
                    mesh.indices
                        .extend_from_slice(&[base + x, base + y, base + z]);
                }
            }
        }
    }

    /// Groups coinciding boundary vertices and gives each group the sum of
    /// its members' normals.
    fn weld(&mut self, grid: Grid, points: &[DVec3]) {
        let (nu, nv) = (grid.nu, grid.nv);
        let row = nu + 1;
        self.boundary.clear();
        self.boundary.extend(0..=nu);
        self.boundary.extend((0..=nu).map(|i| nv * row + i));
        self.boundary
            .extend((1..nv).flat_map(|j| [j * row, j * row + nu]));

        self.slot_of.clear();
        self.slot_of.resize(points.len(), u32::MAX);
        for (slot, &k) in self.boundary.iter().enumerate() {
            self.slot_of[k as usize] = slot as u32;
        }
        self.parent.clear();
        self.parent.extend(0..self.boundary.len() as u32);

        let (lo, hi) = points
            .iter()
            .fold((DVec3::INFINITY, DVec3::NEG_INFINITY), |(lo, hi), p| {
                (lo.min(*p), hi.max(*p))
            });
        let size = (hi - lo).length();
        let eps = if size.is_finite() { size * 1e-6 } else { 0.0 };

        let at = |boundary: &[u32], slot: u32| points[boundary[slot as usize] as usize];
        self.order.clear();
        self.order.extend(0..self.boundary.len() as u32);
        let boundary = &self.boundary;
        self.order
            .sort_unstable_by(|&a, &b| at(boundary, a).x.total_cmp(&at(boundary, b).x));
        for s in 0..self.order.len() {
            let a = at(boundary, self.order[s]);
            for t in s + 1..self.order.len() {
                let b = at(boundary, self.order[t]);
                if b.x - a.x > eps {
                    break;
                }
                if a.distance(b) <= eps {
                    union(&mut self.parent, self.order[s], self.order[t]);
                }
            }
        }

        self.sums.clear();
        self.sums.resize(self.boundary.len(), DVec3::ZERO);
        for slot in 0..self.boundary.len() {
            let root = find(&mut self.parent, slot as u32) as usize;
            self.sums[root] += self.normals[self.boundary[slot] as usize];
        }
        for slot in 0..self.boundary.len() {
            let root = find(&mut self.parent, slot as u32) as usize;
            self.normals[self.boundary[slot] as usize] = self.sums[root];
        }
    }

    /// True when every non-degenerate boundary edge is shared with another
    /// boundary edge after welding.
    fn is_closed(&mut self, grid: Grid) -> bool {
        let (nu, nv) = (grid.nu, grid.nv);
        let row = nu + 1;
        self.edges.clear();
        let rows = (0..nu).flat_map(|i| [(i, i + 1), (nv * row + i, nv * row + i + 1)]);
        let cols =
            (0..nv).flat_map(|j| [(j * row, (j + 1) * row), (j * row + nu, (j + 1) * row + nu)]);
        for (a, b) in rows.chain(cols) {
            let a = find(&mut self.parent, self.slot_of[a as usize]);
            let b = find(&mut self.parent, self.slot_of[b as usize]);
            if a != b {
                self.edges.push((a.min(b), a.max(b)));
            }
        }
        self.edges.sort_unstable();
        self.edges.chunk_by(|a, b| a == b).all(|run| run.len() >= 2)
    }
}

/// `n` normalised, or `+y` where it vanishes (degenerate faces, poles).
fn unit_normal(n: DVec3) -> [f32; 3] {
    n.try_normalize().unwrap_or(DVec3::Y).as_vec3().to_array()
}

fn find(parent: &mut [u32], mut x: u32) -> u32 {
    while parent[x as usize] != x {
        let up = parent[parent[x as usize] as usize];
        parent[x as usize] = up;
        x = up;
    }
    x
}

fn union(parent: &mut [u32], a: u32, b: u32) {
    let (a, b) = (find(parent, a), find(parent, b));
    if a != b {
        parent[a.max(b) as usize] = a.min(b);
    }
}

fn signed_volume(points: &[DVec3], indices: &[u32], base: usize) -> f64 {
    let at = |i: u32| points[i as usize - base];
    indices
        .as_chunks::<3>()
        .0
        .iter()
        .map(|&[i, j, k]| at(i).dot(at(j).cross(at(k))))
        .sum::<f64>()
        / 6.0
}

#[cfg(test)]
mod tests;
