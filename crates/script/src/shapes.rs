//! Built-in parametric surfaces, with `u` and `v` in `[0, 1]` and `y` up.

use std::f64::consts::{PI, TAU};

use glam::DVec3;

/// Point on a sphere of radius `radius` around the origin.
///
/// `u` runs around the `y` axis, `v` from the top pole to the bottom one.
pub fn sphere(radius: f64, u: f64, v: f64) -> DVec3 {
    let (sin_phi, cos_phi) = (TAU * u).sin_cos();
    let (sin_theta, cos_theta) = (PI * v).sin_cos();
    radius * DVec3::new(sin_theta * cos_phi, cos_theta, sin_theta * sin_phi)
}

/// Point on a torus around the `y` axis with ring radius `radius` and tube
/// radius `thickness`.
///
/// `u` runs around the ring, `v` around the tube.
pub fn torus(radius: f64, thickness: f64, u: f64, v: f64) -> DVec3 {
    let (sin_phi, cos_phi) = (TAU * u).sin_cos();
    let (sin_theta, cos_theta) = (TAU * v).sin_cos();
    let ring = radius + thickness * cos_theta;
    DVec3::new(ring * cos_phi, thickness * sin_theta, ring * sin_phi)
}
