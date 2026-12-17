use std::f64::consts::PI;

use glam::{DMat4, DVec3};

use super::*;
use crate::measure::measure;
use crate::mesh::{Grid, Mesh, Patch};

fn mesh(patches: &[Patch], transform: DMat4) -> Mesh {
    let mut mesh = Mesh::default();
    for patch in patches {
        mesh.push_patch(patch, &transform, [1.0; 4]).unwrap();
    }
    mesh
}

fn volume(patches: &[Patch]) -> f64 {
    let m = mesh(patches, DMat4::IDENTITY);
    measure(&m.positions, &m.indices).volume
}

fn close(measured: f64, exact: f64, tolerance: f64) {
    let error = (measured - exact).abs() / exact.abs();
    assert!(error < tolerance, "measured {measured}, exact {exact}");
}

const FINE: Grid = Grid { nu: 512, nv: 256 };

#[test]
fn cuboids_are_exact() {
    close(volume(&cuboid(1.0, 1.0, 1.0)), 1.0, 1e-12);
    close(volume(&cuboid(2.0, 0.5, 3.0)), 3.0, 1e-12);
    let m = mesh(&cuboid(2.0, 0.5, 3.0), DMat4::IDENTITY);
    close(
        measure(&m.positions, &m.indices).area,
        2.0 * (1.0 + 6.0 + 1.5),
        1e-12,
    );
}

#[test]
fn round_solids_match_analytic_volumes() {
    let (r, h) = (0.7, 1.9);
    close(volume(&cylinder(r, h, FINE.nu)), PI * r * r * h, 1e-3);
    close(volume(&cone(r, h, FINE.nu)), PI * r * r * h / 3.0, 1e-3);
    close(
        volume(&capsule(r, h, FINE)),
        PI * r * r * (h + 4.0 / 3.0 * r),
        1e-3,
    );
    // The default tessellation is within a percent.
    close(
        volume(&cylinder(r, h, Grid::DEFAULT.nu)),
        PI * r * r * h,
        1e-2,
    );
    close(
        volume(&capsule(r, h, Grid::DEFAULT)),
        PI * r * r * (h + 4.0 / 3.0 * r),
        1e-2,
    );
}

#[test]
fn transforms_scale_volumes_and_mirrors_keep_them_positive() {
    let scaled = mesh(
        &cylinder(1.0, 1.0, 256),
        DMat4::from_scale(DVec3::new(2.0, 3.0, 1.0)),
    );
    close(
        measure(&scaled.positions, &scaled.indices).volume,
        PI * 6.0,
        1e-3,
    );
    let mirrored = mesh(
        &cuboid(1.0, 2.0, 3.0),
        DMat4::from_scale(DVec3::new(-1.0, 1.0, 1.0)),
    );
    close(
        measure(&mirrored.positions, &mirrored.indices).volume,
        6.0,
        1e-12,
    );
}

#[test]
fn flat_shapes_enclose_nothing() {
    let m = mesh(&[plane(2.0, 3.0)], DMat4::IDENTITY);
    assert_eq!(measure(&m.positions, &m.indices).volume, 0.0);
    assert!(m.normals.iter().all(|n| *n == [0.0, 1.0, 0.0]));
    let m = mesh(&[rect(2.0, 3.0)], DMat4::IDENTITY);
    assert!(m.normals.iter().all(|n| *n == [0.0, 0.0, 1.0]));
}

/// Every solid is convex around the origin's axis: normals and faces point
/// away from it, and seen from outside `u` runs right and `v` down.
#[test]
fn faces_point_outwards_and_text_reads_from_outside() {
    let solids = [
        ("cuboid", cuboid(1.0, 2.0, 3.0), DVec3::ZERO),
        ("cylinder", cylinder(1.0, 2.0, 16), DVec3::ZERO),
        ("cone", cone(1.0, 2.0, 16), DVec3::Y * 0.5),
        (
            "capsule",
            capsule(1.0, 2.0, Grid::new(16, 8).unwrap()),
            DVec3::ZERO,
        ),
    ];
    for (name, patches, centre) in solids {
        for patch in &patches {
            let row = patch.grid.nu as usize + 1;
            for j in 0..patch.grid.nv as usize {
                for i in 0..patch.grid.nu as usize {
                    let k = j * row + i;
                    let p = patch.points[k];
                    let du = patch.points[k + 1] - p;
                    let dv = patch.points[k + row] - p;
                    let quad_mid = (p + patch.points[k + row + 1]) / 2.0;
                    let outward = quad_mid - centre;
                    assert!(
                        patch.normals[k].dot(p - centre) >= -1e-9,
                        "{name}: normal at {p}"
                    );
                    let face = du.cross(dv);
                    if face.length() > 1e-9 {
                        assert!(face.dot(outward) < 0.0, "{name}: u right, v down at {p}");
                    }
                }
            }
        }
        let m = mesh(&patches, DMat4::IDENTITY);
        for t in m.indices.chunks(3) {
            let [a, b, c] =
                [t[0], t[1], t[2]].map(|i| DVec3::from(m.positions[i as usize].map(f64::from)));
            let n = (b - a).cross(c - a);
            if n.length() > 1e-9 {
                assert!(n.dot((a + b + c) / 3.0 - centre) > 0.0, "{name}: winding");
            }
        }
    }
}

#[test]
fn v_runs_from_the_top_down() {
    for patches in [
        cylinder(1.0, 2.0, 8),
        cone(1.0, 2.0, 8),
        capsule(1.0, 2.0, Grid::new(8, 8).unwrap()),
    ] {
        let m = mesh(&patches, DMat4::IDENTITY);
        let points: Vec<_> = m.positions.iter().zip(&m.uvs).collect();
        for (p, uv) in &points {
            for (q, uw) in &points {
                if p[1] > q[1] + 1e-6 {
                    assert!(uv[1] <= uw[1] + 1e-6, "{p:?} {uv:?} above {q:?} {uw:?}");
                }
            }
        }
        let vs = m.uvs.iter().map(|uv| uv[1]);
        assert_eq!(vs.clone().fold(1.0, f32::min), 0.0);
        assert_eq!(vs.fold(0.0, f32::max), 1.0);
    }
}
