//! Built-in parametric surfaces, with `u` and `v` in `[0, 1]` and `y` up.
//!
//! Solids with edges are built from [`Patch`]es carrying analytic normals.
//! Each solid maps into one shared UV square like a lathe profile: `u` runs
//! around the `y` axis (to the right seen from outside), `v` from the top
//! down, split between the pieces in proportion to their profile length.

use std::f64::consts::{FRAC_PI_2, PI, TAU};

use glam::DVec3;

use crate::mesh::{Grid, Patch, UvRect};

/// Point on a sphere of radius `radius` around the origin.
///
/// `u` runs around the `y` axis, `v` from the top pole to the bottom one, so
/// the texture reads the right way round from outside.
pub fn sphere(radius: f64, u: f64, v: f64) -> DVec3 {
    let (sin_phi, cos_phi) = (TAU * u).sin_cos();
    let (sin_theta, cos_theta) = (PI * v).sin_cos();
    radius * DVec3::new(sin_theta * cos_phi, cos_theta, -sin_theta * sin_phi)
}

/// Point on a torus around the `y` axis with ring radius `radius` and tube
/// radius `thickness`.
///
/// `u` runs around the ring. `v` runs around the tube starting at its top,
/// reaching the outer equator at `0.25`, so the texture reads the right way
/// round on the outer face.
pub fn torus(radius: f64, thickness: f64, u: f64, v: f64) -> DVec3 {
    let (sin_phi, cos_phi) = (TAU * u).sin_cos();
    let (sin_theta, cos_theta) = (TAU * v).sin_cos();
    let ring = radius + thickness * sin_theta;
    DVec3::new(ring * cos_phi, thickness * cos_theta, -ring * sin_phi)
}

/// Unit vector in the `xz` plane at fraction `u` of a turn, `+x` at 0 and
/// turning towards `-z`, which is to the right seen from outside.
fn ring(u: f64) -> DVec3 {
    let (sin, cos) = (TAU * u).sin_cos();
    DVec3::new(cos, 0.0, -sin)
}

/// A grid with `around` quads round the axis and `along` down the profile.
fn grid(around: u32, along: u32) -> Grid {
    Grid::new(around.max(3), along.max(1)).unwrap_or(Grid::DEFAULT)
}

/// A single quad, for flat faces: UVs interpolate exactly across them.
fn grid_flat() -> Grid {
    Grid { nu: 1, nv: 1 }
}

/// Splits `v` in `[0, 1]` into bands proportional to `lengths`.
fn bands<const N: usize>(lengths: [f64; N]) -> [UvRect; N] {
    let total: f64 = lengths.iter().sum();
    let mut start = 0.0;
    lengths.map(|length| {
        let end = if total > 0.0 {
            start + length / total
        } else {
            1.0
        };
        let band = UvRect::band(start, end);
        start = end;
        band
    })
}

/// A flat disc of `radius` at height `y`, facing up or down. Facing up it
/// runs from the centre out, facing down from the rim in, so `v` keeps
/// going down the profile.
fn disc(radius: f64, y: f64, up: bool, around: u32, uv: UvRect) -> Patch {
    let normal = if up { DVec3::Y } else { DVec3::NEG_Y };
    Patch::new(grid(around, 1), uv, |u, t| {
        let r = if up { t } else { 1.0 - t } * radius;
        (r * ring(u) + DVec3::Y * y, normal)
    })
}

/// The side of a cylinder from `top` down to `bottom`.
fn tube(radius: f64, top: f64, bottom: f64, around: u32, uv: UvRect) -> Patch {
    Patch::new(grid(around, 1), uv, |u, t| {
        let n = ring(u);
        (radius * n + DVec3::Y * (top + (bottom - top) * t), n)
    })
}

/// Axis-aligned flat rectangle through `centre`: `right` and `down` are the
/// half-extents along which `u` and `v` grow; it faces `right x down`
/// reversed, i.e. towards the viewer for whom `u` reads left to right.
fn quad(centre: DVec3, right: DVec3, down: DVec3, uv: UvRect) -> Patch {
    let normal = down.cross(right).normalize_or_zero();
    Patch::new(grid_flat(), uv, |u, v| {
        (
            centre + (2.0 * u - 1.0) * right + (2.0 * v - 1.0) * down,
            normal,
        )
    })
}

/// A box of `width` (x), `height` (y) and `depth` (z) centred on the origin.
///
/// The top face takes the top band of UV space, the four sides share the
/// middle band in proportion to their widths (front `+z`, right, back,
/// left) and the bottom face the last band.
pub fn cuboid(width: f64, height: f64, depth: f64) -> Vec<Patch> {
    let (x, y, z) = (width / 2.0, height / 2.0, depth / 2.0);
    let [top, sides, bottom] = bands([depth, height, depth]);
    let [front, right, back, left] = bands([width, depth, width, depth]).map(|b| UvRect {
        u0: b.v0,
        u1: b.v1,
        v0: sides.v0,
        v1: sides.v1,
    });
    vec![
        quad(DVec3::Y * y, DVec3::X * x, DVec3::Z * z, top),
        quad(DVec3::Z * z, DVec3::X * x, DVec3::NEG_Y * y, front),
        quad(DVec3::X * x, DVec3::NEG_Z * z, DVec3::NEG_Y * y, right),
        quad(DVec3::NEG_Z * z, DVec3::NEG_X * x, DVec3::NEG_Y * y, back),
        quad(DVec3::NEG_X * x, DVec3::Z * z, DVec3::NEG_Y * y, left),
        quad(DVec3::NEG_Y * y, DVec3::X * x, DVec3::NEG_Z * z, bottom),
    ]
}

/// A closed cylinder of `radius` around the `y` axis, `height` tall,
/// centred on the origin, with `around` segments.
pub fn cylinder(radius: f64, height: f64, around: u32) -> Vec<Patch> {
    let h = height / 2.0;
    let [top, side, bottom] = bands([radius, height, radius]);
    vec![
        disc(radius, h, true, around, top),
        tube(radius, h, -h, around, side),
        disc(radius, -h, false, around, bottom),
    ]
}

/// A closed cone standing on its base: the base disc of `radius` lies in
/// the `xz` plane through the origin and the apex is `height` above it.
pub fn cone(radius: f64, height: f64, around: u32) -> Vec<Patch> {
    let slant = radius.hypot(height);
    let [side, base] = bands([slant, radius]);
    let side = Patch::new(grid(around, 1), side, |u, t| {
        let n = ring(u);
        let normal = (height * n + DVec3::Y * radius).normalize_or_zero();
        (t * radius * n + DVec3::Y * (height * (1.0 - t)), normal)
    });
    vec![side, disc(radius, 0.0, false, around, base)]
}

/// A capsule around the `y` axis centred on the origin: a cylinder of
/// `radius` with `length` between the centres of its two hemispherical caps.
pub fn capsule(radius: f64, length: f64, segments: Grid) -> Vec<Patch> {
    let h = length / 2.0;
    let arc = FRAC_PI_2 * radius;
    let [top, side, bottom] = bands([arc, length, arc]);
    let cap = grid(segments.nu, segments.nv / 2);
    let hemisphere = |uv, offset: f64, from: f64| {
        Patch::new(cap, uv, move |u, t| {
            let n = sphere(1.0, u, from + t / 2.0);
            (radius * n + DVec3::Y * offset, n)
        })
    };
    vec![
        hemisphere(top, h, 0.0),
        tube(radius, h, -h, segments.nu, side),
        hemisphere(bottom, -h, 0.5),
    ]
}

/// A flat rectangle `width` by `depth` in the `xz` plane through the
/// origin, facing up. Seen from above `u` runs along `+x` and `v` along `+z`.
pub fn plane(width: f64, depth: f64) -> Patch {
    quad(
        DVec3::ZERO,
        DVec3::X * (width / 2.0),
        DVec3::Z * (depth / 2.0),
        UvRect::FULL,
    )
}

/// A flat rectangle `width` by `height` in the `xy` plane through the
/// origin, facing `+z`, `v` running from its top edge down.
pub fn rect(width: f64, height: f64) -> Patch {
    quad(
        DVec3::ZERO,
        DVec3::X * (width / 2.0),
        DVec3::NEG_Y * (height / 2.0),
        UvRect::FULL,
    )
}

#[cfg(test)]
mod tests;
