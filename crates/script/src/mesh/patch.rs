//! Grids with analytic normals, the pieces built-in solids are made of.

use glam::{DMat3, DMat4, DVec3};

use super::{Grid, MAX_VERTICES, Mesh, MeshError, unit_normal};

/// A rectangle of UV space: `u0, v0` is where grid parameter `(0, 0)` lands
/// and `u1, v1` where `(1, 1)` lands.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct UvRect {
    /// `u` at grid parameter 0.
    pub u0: f64,
    /// `v` at grid parameter 0.
    pub v0: f64,
    /// `u` at grid parameter 1.
    pub u1: f64,
    /// `v` at grid parameter 1.
    pub v1: f64,
}

impl UvRect {
    /// The whole unit square.
    pub const FULL: UvRect = UvRect {
        u0: 0.0,
        v0: 0.0,
        u1: 1.0,
        v1: 1.0,
    };

    /// The full width of UV space between `v0` and `v1`.
    pub fn band(v0: f64, v1: f64) -> UvRect {
        UvRect {
            u0: 0.0,
            v0,
            u1: 1.0,
            v1,
        }
    }
}

/// One smooth piece of a solid: a grid of points (`u` fastest) with their
/// normals, in the shape's local frame.
///
/// Seen from the side the normals face, `u` runs to the right and `v`
/// downwards, so text in the annotation texture reads the right way round.
/// Faces are wound counter-clockwise from that side.
#[derive(Clone, Debug)]
pub struct Patch {
    /// Tessellation of the piece.
    pub grid: Grid,
    /// One point per grid vertex.
    pub points: Vec<DVec3>,
    /// Outward normal at each point.
    pub normals: Vec<DVec3>,
    /// Where the piece lands in UV space.
    pub uv: UvRect,
}

impl Patch {
    /// Samples `f(u, v) -> (point, normal)` over `grid`.
    pub fn new(grid: Grid, uv: UvRect, f: impl Fn(f64, f64) -> (DVec3, DVec3)) -> Patch {
        let (points, normals) = (0..grid.vertex_count())
            .map(|k| {
                let (u, v) = grid.uv(k);
                f(u, v)
            })
            .unzip();
        Patch {
            grid,
            points,
            normals,
            uv,
        }
    }
}

impl Mesh {
    /// Appends `patch` placed by `transform` in `color`.
    ///
    /// Normals go through the inverse transpose, and a mirroring transform
    /// reverses the winding so faces keep facing outwards.
    pub fn push_patch(
        &mut self,
        patch: &Patch,
        transform: &DMat4,
        color: [f32; 4],
    ) -> Result<(), MeshError> {
        let n = patch.grid.vertex_count();
        if patch.points.len() != n || patch.normals.len() != n {
            return Err(MeshError::PointCount);
        }
        let base = self.positions.len();
        if base + n > MAX_VERTICES {
            return Err(MeshError::TooLarge);
        }
        let linear = DMat3::from_mat4(*transform);
        let normal_matrix = linear.inverse().transpose();
        let mirrored = linear.determinant() < 0.0;

        self.positions.extend(
            patch
                .points
                .iter()
                .map(|p| transform.transform_point3(*p).as_vec3().to_array()),
        );
        self.normals.extend(
            patch
                .normals
                .iter()
                .map(|&n| unit_normal(normal_matrix * n)),
        );
        let UvRect { u0, v0, u1, v1 } = patch.uv;
        self.uvs.extend((0..n).map(|k| {
            let (s, t) = patch.grid.uv(k);
            [(u0 + (u1 - u0) * s) as f32, (v0 + (v1 - v0) * t) as f32]
        }));
        self.colors.extend(std::iter::repeat_n(color, n));

        let (nu, nv) = (patch.grid.nu, patch.grid.nv);
        let row = nu + 1;
        let base = base as u32;
        self.indices.reserve(nu as usize * nv as usize * 6);
        for j in 0..nv {
            for i in 0..nu {
                let a = base + j * row + i;
                let (b, c, d) = (a + 1, a + row + 1, a + row);
                // u right and v down seen from outside is clockwise there.
                let quad = if mirrored {
                    [a, b, c, a, c, d]
                } else {
                    [a, c, b, a, d, c]
                };
                self.indices.extend_from_slice(&quad);
            }
        }
        Ok(())
    }
}
