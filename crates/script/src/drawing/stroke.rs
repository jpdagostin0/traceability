//! Thick polylines: ribbons with mitred joins, or tubes.

use glam::DVec3;

use super::{LineStyle, ROUND_SIDES, basis, reserve, vertex};
use crate::mesh::{Mesh, MeshError};

/// Joins sharper than this keep a bevel-like miter rather than a spike.
const MITER_LIMIT: f64 = 4.0;

/// Appends a polyline of `width` through `points` (a loop when `closed`).
/// Repeated points are skipped; fewer than two distinct points draw nothing.
pub fn polyline(
    mesh: &mut Mesh,
    points: &[DVec3],
    width: f64,
    style: LineStyle,
    closed: bool,
    color: [f32; 4],
) -> Result<(), MeshError> {
    let mut path: Vec<DVec3> = Vec::with_capacity(points.len());
    for &p in points {
        if path
            .last()
            .is_none_or(|last| last.distance_squared(p) > 1e-18)
        {
            path.push(p);
        }
    }
    let closed = closed && path.len() > 2;
    if closed
        && path
            .first()
            .unwrap()
            .distance_squared(*path.last().unwrap())
            <= 1e-18
    {
        path.pop();
    }
    if path.len() < 2 || width <= 0.0 {
        return Ok(());
    }
    match style {
        LineStyle::Flat { facing } => ribbon(mesh, &path, width / 2.0, facing, closed, color),
        LineStyle::Tube => tube(mesh, &path, width / 2.0, closed, color),
    }
}

/// Unit directions of the incoming and outgoing segments at point `i`.
fn tangents(path: &[DVec3], i: usize, closed: bool) -> (Option<DVec3>, Option<DVec3>) {
    let n = path.len();
    let before = if i > 0 {
        Some(path[i - 1])
    } else if closed {
        Some(path[n - 1])
    } else {
        None
    };
    let after = if i + 1 < n {
        Some(path[i + 1])
    } else if closed {
        Some(path[0])
    } else {
        None
    };
    (
        before.and_then(|b| (path[i] - b).try_normalize()),
        after.and_then(|a| (a - path[i]).try_normalize()),
    )
}

/// Indices of the segments' quads between consecutive cross-sections of
/// `ring` vertices each, starting at `first`.
fn connect(mesh: &mut Mesh, first: u32, sections: usize, ring: u32, closed: bool, wrap: bool) {
    let segments = if closed { sections } else { sections - 1 };
    for s in 0..segments as u32 {
        let a = first + s * ring;
        let b = first + ((s + 1) % sections as u32) * ring;
        let sides = if wrap { ring } else { ring - 1 };
        for k in 0..sides {
            let k1 = (k + 1) % ring;
            mesh.indices
                .extend_from_slice(&[a + k, b + k, b + k1, a + k, b + k1, a + k1]);
        }
    }
}

fn ribbon(
    mesh: &mut Mesh,
    path: &[DVec3],
    half: f64,
    facing: DVec3,
    closed: bool,
    color: [f32; 4],
) -> Result<(), MeshError> {
    reserve(mesh, path.len() * 2)?;
    let facing = facing.try_normalize().unwrap_or(DVec3::Z);
    let side = |d: DVec3| {
        facing
            .cross(d)
            .try_normalize()
            .unwrap_or_else(|| basis(d).0)
    };
    let first = mesh.positions.len() as u32;
    for i in 0..path.len() {
        let (incoming, outgoing) = tangents(path, i, closed);
        let offset = match (incoming.map(side), outgoing.map(side)) {
            (Some(a), Some(b)) => {
                let miter = (a + b).try_normalize().unwrap_or(a);
                let scale = 1.0 / miter.dot(a).max(1.0 / MITER_LIMIT);
                miter * half * scale
            }
            (Some(a), None) | (None, Some(a)) => a * half,
            (None, None) => DVec3::ZERO,
        };
        vertex(mesh, path[i] - offset, facing, color);
        vertex(mesh, path[i] + offset, facing, color);
    }
    connect(mesh, first, path.len(), 2, closed, false);
    Ok(())
}

fn tube(
    mesh: &mut Mesh,
    path: &[DVec3],
    radius: f64,
    closed: bool,
    color: [f32; 4],
) -> Result<(), MeshError> {
    let caps = if closed { 0 } else { 2 * (ROUND_SIDES + 1) };
    reserve(mesh, path.len() * ROUND_SIDES + caps)?;
    let first = mesh.positions.len() as u32;
    let mut normal: Option<DVec3> = None;
    let mut rings = Vec::with_capacity(path.len());
    for i in 0..path.len() {
        let (incoming, outgoing) = tangents(path, i, closed);
        let direction = match (incoming, outgoing) {
            (Some(a), Some(b)) => (a + b).try_normalize().unwrap_or(b),
            (Some(a), None) | (None, Some(a)) => a,
            (None, None) => DVec3::X,
        };
        // Carrying the previous frame along keeps the tube from twisting.
        let u = normal
            .and_then(|n| (n - direction * n.dot(direction)).try_normalize())
            .unwrap_or_else(|| basis(direction).0);
        normal = Some(u);
        let v = direction.cross(u);
        let widen = match (incoming, outgoing) {
            (Some(a), Some(_)) => 1.0 / direction.dot(a).max(1.0 / MITER_LIMIT),
            _ => 1.0,
        };
        for k in 0..ROUND_SIDES {
            let angle = std::f64::consts::TAU * k as f64 / ROUND_SIDES as f64;
            let n = angle.cos() * u + angle.sin() * v;
            vertex(mesh, path[i] + n * radius * widen, n, color);
        }
        rings.push((path[i], direction, u, v));
    }
    connect(mesh, first, path.len(), ROUND_SIDES as u32, closed, true);
    if !closed {
        let ends = [(rings[0], -1.0), (rings[rings.len() - 1], 1.0)];
        for ((centre, direction, u, v), sign) in ends {
            let normal = direction * sign;
            let middle = vertex(mesh, centre, normal, color);
            for k in 0..ROUND_SIDES {
                let angle = std::f64::consts::TAU * k as f64 / ROUND_SIDES as f64;
                vertex(
                    mesh,
                    centre + (angle.cos() * u + angle.sin() * v) * radius,
                    normal,
                    color,
                );
            }
            for k in 0..ROUND_SIDES as u32 {
                let next = (k + 1) % ROUND_SIDES as u32;
                mesh.indices
                    .extend_from_slice(&[middle, middle + 1 + k, middle + 1 + next]);
            }
        }
    }
    Ok(())
}
