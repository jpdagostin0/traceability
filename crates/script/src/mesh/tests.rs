use std::f64::consts::PI;

use super::*;
use crate::measure::measure;
use crate::shapes;

const WHITE: [f32; 4] = [1.0; 4];

fn build(grid: Grid, f: impl Fn(f64, f64) -> DVec3) -> Mesh {
    let points: Vec<DVec3> = (0..grid.vertex_count())
        .map(|k| {
            let (u, v) = grid.uv(k);
            f(u, v)
        })
        .collect();
    let mut mesh = Mesh::default();
    Tessellator::default()
        .add(grid, &points, WHITE, &mut mesh)
        .unwrap();
    mesh
}

fn relative(measured: f64, exact: f64) -> f64 {
    (measured - exact).abs() / exact
}

fn normal(mesh: &Mesh, k: usize) -> DVec3 {
    DVec3::from(mesh.normals[k].map(f64::from))
}

fn position(mesh: &Mesh, k: usize) -> DVec3 {
    DVec3::from(mesh.positions[k].map(f64::from))
}

#[test]
fn sphere_matches_analytic_measures() {
    let r = 1.7;
    let mesh = build(Grid::DEFAULT, |u, v| shapes::sphere(r, u, v));
    let m = measure(&mesh.positions, &mesh.indices);
    assert!(
        relative(m.volume, 4.0 / 3.0 * PI * r.powi(3)) < 0.01,
        "{m:?}"
    );
    assert!(relative(m.area, 4.0 * PI * r * r) < 0.01, "{m:?}");

    let fine = build(Grid::new(256, 128).unwrap(), |u, v| shapes::sphere(r, u, v));
    let m = measure(&fine.positions, &fine.indices);
    assert!(
        relative(m.volume, 4.0 / 3.0 * PI * r.powi(3)) < 0.001,
        "{m:?}"
    );
    assert!(relative(m.area, 4.0 * PI * r * r) < 0.001, "{m:?}");
}

#[test]
fn torus_matches_analytic_measures() {
    let (big, small) = (1.2, 0.4);
    let mesh = build(Grid::DEFAULT, |u, v| shapes::torus(big, small, u, v));
    let m = measure(&mesh.positions, &mesh.indices);
    assert!(
        relative(m.volume, 2.0 * PI * PI * big * small * small) < 0.01,
        "{m:?}"
    );
    assert!(
        relative(m.area, 4.0 * PI * PI * big * small) < 0.01,
        "{m:?}"
    );
}

#[test]
fn closed_surfaces_face_outwards_whatever_the_parametrisation() {
    // Swapping u and v mirrors the parametrisation.
    let mirrored = build(Grid::DEFAULT, |u, v| shapes::torus(1.0, 0.3, v, u));
    let m = measure(&mirrored.positions, &mirrored.indices);
    assert!(m.volume > 0.0, "{m:?}");
    for k in 0..mirrored.vertex_count() {
        let p = position(&mirrored, k);
        let centre = DVec3::new(p.x, 0.0, p.z).normalize() * 1.0;
        assert!(normal(&mirrored, k).dot(p - centre) > 0.0, "vertex {k}");
    }
}

#[test]
fn sphere_normals_are_radial_including_poles_and_seam() {
    let mesh = build(Grid::DEFAULT, |u, v| shapes::sphere(2.0, u, v));
    for k in 0..mesh.vertex_count() {
        let n = normal(&mesh, k);
        let radial = position(&mesh, k).normalize();
        assert!((n.length() - 1.0).abs() < 1e-5);
        assert!(n.dot(radial) > 0.995, "vertex {k}: {n} vs {radial}");
    }
    let top = normal(&mesh, 0);
    assert!(top.dot(DVec3::Y) > 0.9999, "{top}");
}

#[test]
fn seam_copies_share_normals() {
    let grid = Grid::DEFAULT;
    let mesh = build(grid, |u, v| shapes::torus(1.0, 0.3, u, v));
    let row = grid.nu as usize + 1;
    for j in 0..=grid.nv as usize {
        assert_eq!(
            mesh.normals[j * row],
            mesh.normals[j * row + grid.nu as usize]
        );
    }
    for i in 0..row {
        assert_eq!(mesh.normals[i], mesh.normals[grid.nv as usize * row + i]);
    }
}

#[test]
fn uvs_span_the_unit_square() {
    let grid = Grid::new(4, 2).unwrap();
    let mesh = build(grid, |u, v| DVec3::new(u * 10.0, v * 3.0, 0.0));
    assert_eq!(mesh.uvs.first(), Some(&[0.0, 0.0]));
    assert_eq!(mesh.uvs.last(), Some(&[1.0, 1.0]));
    assert_eq!(mesh.uvs[1], [0.25, 0.0]);
    assert_eq!(mesh.vertex_count(), 15);
    assert_eq!(mesh.triangle_count(), 16);
    assert!(mesh.colors.iter().all(|c| *c == WHITE));
}

#[test]
fn open_surfaces_keep_the_parametric_orientation() {
    // u x v points along +z for a plane in xy; mirrored it points along -z.
    let up = build(Grid::new(3, 3).unwrap(), |u, v| DVec3::new(u, v, 0.0));
    assert!(up.normals.iter().all(|n| *n == [0.0, 0.0, 1.0]));
    let down = build(Grid::new(3, 3).unwrap(), |u, v| DVec3::new(v, u, 0.0));
    assert!(down.normals.iter().all(|n| *n == [0.0, 0.0, -1.0]));
}

#[test]
fn appends_after_existing_geometry() {
    let grid = Grid::new(8, 4).unwrap();
    let points: Vec<DVec3> = (0..grid.vertex_count())
        .map(|k| {
            let (u, v) = grid.uv(k);
            shapes::sphere(1.0, u, v)
        })
        .collect();
    let mut mesh = Mesh::default();
    let mut t = Tessellator::default();
    t.add(grid, &points, WHITE, &mut mesh).unwrap();
    t.add(grid, &points, [1.0, 0.0, 0.0, 1.0], &mut mesh)
        .unwrap();
    assert_eq!(mesh.vertex_count(), 2 * grid.vertex_count());
    let max = mesh.indices.iter().copied().max().unwrap() as usize;
    assert_eq!(max, mesh.vertex_count() - 1);
    assert_eq!(mesh.colors.last(), Some(&[1.0, 0.0, 0.0, 1.0]));
}

#[test]
fn rejects_mismatched_points() {
    let mut mesh = Mesh::default();
    let err = Tessellator::default().add(Grid::DEFAULT, &[DVec3::ZERO], WHITE, &mut mesh);
    assert_eq!(err, Err(MeshError::PointCount));
}

#[test]
fn validates_grids() {
    assert!(Grid::new(0, 4).is_none());
    assert!(Grid::new(4, MAX_SEGMENTS + 1).is_none());
    assert_eq!(Grid::new(64, 32), Some(Grid::DEFAULT));
}
