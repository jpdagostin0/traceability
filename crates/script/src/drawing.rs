//! World-space drawing: thick lines, filled polygons, dots, arrows and text,
//! as triangles of a mesh kept apart from the surfaces (`Frame.drawing`).
//!
//! Line widths and text sizes are world units, so drawings scale with the
//! camera like everything else. Lines are flat ribbons facing a given
//! direction (2D views, where the camera does not turn) or tubes (3D).

mod clip;
mod fill;
mod stroke;
pub mod text;

use glam::DVec3;

pub use clip::{ClipRect, clip};
pub use fill::{Triangles, fill_path, place, polygon};
pub use stroke::polyline;

use crate::mesh::{MAX_VERTICES, Mesh, MeshError};

/// How lines are given thickness.
#[derive(Clone, Copy, Debug, PartialEq)]
pub enum LineStyle {
    /// A ribbon whose face looks along `facing` (towards the viewer).
    Flat { facing: DVec3 },
    /// A round tube, which reads from every direction.
    Tube,
}

/// Sides of a tube, cone or sphere cross-section.
const ROUND_SIDES: usize = 8;

/// Appends one vertex and returns its index.
fn vertex(mesh: &mut Mesh, position: DVec3, normal: DVec3, color: [f32; 4]) -> u32 {
    let index = mesh.positions.len() as u32;
    mesh.positions.push(position.as_vec3().to_array());
    mesh.normals.push(
        normal
            .try_normalize()
            .unwrap_or(DVec3::Z)
            .as_vec3()
            .to_array(),
    );
    mesh.uvs.push([0.0, 0.0]);
    mesh.colors.push(color);
    index
}

/// Fails when `count` more vertices would not fit.
fn reserve(mesh: &Mesh, count: usize) -> Result<(), MeshError> {
    if mesh.positions.len() + count > MAX_VERTICES {
        Err(MeshError::TooLarge)
    } else {
        Ok(())
    }
}

/// Two unit vectors completing `axis` (unit) to a right-handed basis.
fn basis(axis: DVec3) -> (DVec3, DVec3) {
    let u = axis.any_orthonormal_vector();
    (u, axis.cross(u))
}

/// A filled disc of `radius` around `centre`, facing `facing`.
pub fn disc(
    mesh: &mut Mesh,
    centre: DVec3,
    radius: f64,
    facing: DVec3,
    color: [f32; 4],
) -> Result<(), MeshError> {
    const SIDES: usize = 24;
    reserve(mesh, SIDES + 1)?;
    let normal = facing.try_normalize().unwrap_or(DVec3::Z);
    let (u, v) = basis(normal);
    let middle = vertex(mesh, centre, normal, color);
    for k in 0..SIDES {
        let angle = std::f64::consts::TAU * k as f64 / SIDES as f64;
        let p = centre + radius * (angle.cos() * u + angle.sin() * v);
        vertex(mesh, p, normal, color);
    }
    for k in 0..SIDES as u32 {
        let next = (k + 1) % SIDES as u32;
        mesh.indices
            .extend_from_slice(&[middle, middle + 1 + k, middle + 1 + next]);
    }
    Ok(())
}

/// A small UV sphere, for dots in 3D.
pub fn ball(mesh: &mut Mesh, centre: DVec3, radius: f64, color: [f32; 4]) -> Result<(), MeshError> {
    const RINGS: usize = 6;
    let sides = ROUND_SIDES * 2;
    reserve(mesh, (RINGS + 1) * (sides + 1))?;
    let first = mesh.positions.len() as u32;
    for j in 0..=RINGS {
        let polar = std::f64::consts::PI * j as f64 / RINGS as f64;
        for k in 0..=sides {
            let azimuth = std::f64::consts::TAU * k as f64 / sides as f64;
            let n = DVec3::new(
                polar.sin() * azimuth.cos(),
                polar.cos(),
                polar.sin() * azimuth.sin(),
            );
            vertex(mesh, centre + radius * n, n, color);
        }
    }
    let row = sides as u32 + 1;
    for j in 0..RINGS as u32 {
        for k in 0..sides as u32 {
            let a = first + j * row + k;
            let (b, c, d) = (a + 1, a + row + 1, a + row);
            mesh.indices.extend_from_slice(&[a, c, b, a, d, c]);
        }
    }
    Ok(())
}

/// A cone from the centre of its base to `apex`, closed by the base.
pub fn cone(
    mesh: &mut Mesh,
    base: DVec3,
    apex: DVec3,
    radius: f64,
    color: [f32; 4],
) -> Result<(), MeshError> {
    let Some(axis) = (apex - base).try_normalize() else {
        return Ok(());
    };
    let sides = ROUND_SIDES * 2;
    reserve(mesh, 3 * sides + 1)?;
    let (u, v) = basis(axis);
    let height = (apex - base).length();
    let slope = radius / height;
    let ring: Vec<DVec3> = (0..sides)
        .map(|k| {
            let angle = std::f64::consts::TAU * k as f64 / sides as f64;
            angle.cos() * u + angle.sin() * v
        })
        .collect();
    for (k, &r) in ring.iter().enumerate() {
        let next = ring[(k + 1) % sides];
        let normal = r + slope * axis;
        let tip_normal = (r + next).normalize_or_zero() + slope * axis;
        let a = vertex(mesh, base + radius * r, normal, color);
        let b = vertex(mesh, base + radius * next, next + slope * axis, color);
        let c = vertex(mesh, apex, tip_normal, color);
        mesh.indices.extend_from_slice(&[a, b, c]);
    }
    let middle = vertex(mesh, base, -axis, color);
    let first = mesh.positions.len() as u32;
    for &r in &ring {
        vertex(mesh, base + radius * r, -axis, color);
    }
    for k in 0..sides as u32 {
        let next = (k + 1) % sides as u32;
        mesh.indices
            .extend_from_slice(&[middle, first + next, first + k]);
    }
    Ok(())
}

/// An arrow from `from` to `to`: a shaft of `width` ending in a tip of
/// `tip_length` by `tip_width` (a triangle or a cone).
#[allow(clippy::too_many_arguments)]
pub fn arrow(
    mesh: &mut Mesh,
    from: DVec3,
    to: DVec3,
    width: f64,
    tip_length: f64,
    tip_width: f64,
    style: LineStyle,
    color: [f32; 4],
) -> Result<(), MeshError> {
    let Some(direction) = (to - from).try_normalize() else {
        return Ok(());
    };
    let length = (to - from).length();
    let tip_length = tip_length.min(length);
    let base = to - direction * tip_length;
    if length - tip_length > 1e-9 {
        // The shaft runs a little into the tip so no seam shows between them.
        let end = base + direction * (tip_length * 0.1).min(width);
        polyline(mesh, &[from, end], width, style, false, color)?;
    }
    match style {
        LineStyle::Flat { facing } => {
            let side = facing
                .cross(direction)
                .try_normalize()
                .unwrap_or_else(|| basis(direction).0);
            let normal = direction.cross(side);
            reserve(mesh, 3)?;
            let half = side * tip_width / 2.0;
            let a = vertex(mesh, base - half, normal, color);
            let b = vertex(mesh, base + half, normal, color);
            let c = vertex(mesh, to, normal, color);
            mesh.indices.extend_from_slice(&[a, b, c]);
            Ok(())
        }
        LineStyle::Tube => cone(mesh, base, to, tip_width / 2.0, color),
    }
}

#[cfg(test)]
mod tests;
