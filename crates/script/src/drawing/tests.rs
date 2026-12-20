use glam::DVec3;

use super::text::{self, TextShape};
use super::*;

const WHITE: [f32; 4] = [1.0; 4];

fn flat() -> LineStyle {
    LineStyle::Flat { facing: DVec3::Z }
}

fn bounds(mesh: &Mesh) -> ([f32; 3], [f32; 3]) {
    mesh.positions.iter().fold(
        ([f32::INFINITY; 3], [f32::NEG_INFINITY; 3]),
        |(lo, hi), p| {
            (
                std::array::from_fn(|i| lo[i].min(p[i])),
                std::array::from_fn(|i| hi[i].max(p[i])),
            )
        },
    )
}

fn area(mesh: &Mesh) -> f64 {
    crate::measure::measure(&mesh.positions, &mesh.indices).area
}

fn valid(mesh: &Mesh) {
    let n = mesh.positions.len();
    assert_eq!(
        (mesh.normals.len(), mesh.uvs.len(), mesh.colors.len()),
        (n, n, n)
    );
    assert!(mesh.indices.len().is_multiple_of(3));
    assert!(mesh.indices.iter().all(|&i| (i as usize) < n));
}

#[test]
fn a_flat_line_is_a_ribbon_of_its_width() {
    let mut mesh = Mesh::default();
    let ends = [DVec3::new(-1.0, 0.0, 0.0), DVec3::new(1.0, 0.0, 0.0)];
    polyline(&mut mesh, &ends, 0.1, flat(), false, WHITE).unwrap();
    valid(&mesh);
    assert_eq!((mesh.vertex_count(), mesh.triangle_count()), (4, 2));
    let (lo, hi) = bounds(&mesh);
    assert_eq!((lo[1], hi[1], lo[2], hi[2]), (-0.05, 0.05, 0.0, 0.0));
    assert!((area(&mesh) - 0.2).abs() < 1e-6);
    assert!(mesh.normals.iter().all(|n| *n == [0.0, 0.0, 1.0]));
}

#[test]
fn ribbon_joins_are_mitred() {
    let mut mesh = Mesh::default();
    let corner = [
        DVec3::new(0.0, 0.0, 0.0),
        DVec3::new(1.0, 0.0, 0.0),
        DVec3::new(1.0, 1.0, 0.0),
    ];
    polyline(&mut mesh, &corner, 0.2, flat(), false, WHITE).unwrap();
    // The outer corner of a right angle sits at (1.1, -0.1).
    let (lo, hi) = bounds(&mesh);
    assert!((hi[0] - 1.1).abs() < 1e-6 && (lo[1] + 0.1).abs() < 1e-6);
    // Two 1 x 0.2 strips overlapping in a 0.2 x 0.2 corner square.
    assert!((area(&mesh) - 0.4).abs() < 1e-6, "{}", area(&mesh));
}

#[test]
fn a_closed_polyline_wraps_around() {
    let mut mesh = Mesh::default();
    let square = [
        DVec3::new(0.0, 0.0, 0.0),
        DVec3::new(1.0, 0.0, 0.0),
        DVec3::new(1.0, 1.0, 0.0),
        DVec3::new(0.0, 1.0, 0.0),
    ];
    polyline(&mut mesh, &square, 0.1, flat(), true, WHITE).unwrap();
    valid(&mesh);
    assert_eq!(mesh.triangle_count(), 8);
    // The outline of a 1.1 square minus a 0.9 square.
    assert!((area(&mesh) - (1.21 - 0.81)).abs() < 1e-6);
}

#[test]
fn tubes_are_closed_round_and_skip_repeated_points() {
    let mut mesh = Mesh::default();
    let path = [
        DVec3::ZERO,
        DVec3::ZERO,
        DVec3::new(0.0, 2.0, 0.0),
        DVec3::new(1.0, 2.0, 1.0),
    ];
    polyline(&mut mesh, &path, 0.2, LineStyle::Tube, false, WHITE).unwrap();
    valid(&mesh);
    let measures = crate::measure::measure(&mesh.positions, &mesh.indices);
    assert!(measures.volume.abs() > 0.0);
    let (lo, hi) = bounds(&mesh);
    // Octagonal cross-sections of radius 0.1, the joint widened a little.
    assert!((-0.13..-0.09).contains(&lo[0]), "{lo:?}");
    assert!((2.0..2.2).contains(&hi[1]), "{hi:?}");
    for n in &mesh.normals {
        let length = n.iter().map(|c| c * c).sum::<f32>().sqrt();
        assert!((length - 1.0).abs() < 1e-5);
    }
}

#[test]
fn degenerate_lines_draw_nothing() {
    let mut mesh = Mesh::default();
    polyline(
        &mut mesh,
        &[DVec3::ONE, DVec3::ONE],
        0.1,
        flat(),
        false,
        WHITE,
    )
    .unwrap();
    polyline(&mut mesh, &[DVec3::ONE], 0.1, LineStyle::Tube, false, WHITE).unwrap();
    assert_eq!(mesh.vertex_count(), 0);
}

#[test]
fn polygons_fill_their_area_in_any_plane() {
    let mut mesh = Mesh::default();
    // An L shape of area 3, standing in the yz plane.
    let l = [
        (0.0, 0.0),
        (2.0, 0.0),
        (2.0, 1.0),
        (1.0, 1.0),
        (1.0, 2.0),
        (0.0, 2.0),
    ]
    .map(|(a, b)| DVec3::new(0.5, a, b));
    polygon(&mut mesh, &l, [0.2, 0.4, 0.6, 0.5]).unwrap();
    valid(&mesh);
    assert!((area(&mesh) - 3.0).abs() < 1e-5, "{}", area(&mesh));
    assert!(mesh.positions.iter().all(|p| (p[0] - 0.5).abs() < 1e-6));
    assert!(mesh.colors.iter().all(|c| *c == [0.2, 0.4, 0.6, 0.5]));
}

#[test]
fn arrows_end_at_their_tip() {
    let mut mesh = Mesh::default();
    arrow(
        &mut mesh,
        DVec3::ZERO,
        DVec3::new(0.0, 2.0, 0.0),
        0.05,
        0.3,
        0.3,
        flat(),
        WHITE,
    )
    .unwrap();
    valid(&mesh);
    let (lo, hi) = bounds(&mesh);
    assert_eq!((lo[1], hi[1]), (0.0, 2.0));
    assert!((hi[0] - 0.15).abs() < 1e-6);
    let mut cone_mesh = Mesh::default();
    arrow(
        &mut cone_mesh,
        DVec3::ZERO,
        DVec3::X,
        0.05,
        0.3,
        0.2,
        LineStyle::Tube,
        WHITE,
    )
    .unwrap();
    valid(&cone_mesh);
    assert!((bounds(&cone_mesh).1[0] - 1.0).abs() < 1e-6);
}

#[test]
fn dots_are_discs_or_balls() {
    let mut mesh = Mesh::default();
    disc(&mut mesh, DVec3::ZERO, 1.0, DVec3::Z, WHITE).unwrap();
    let polygon_area = 0.5 * 24.0 * (std::f64::consts::TAU / 24.0).sin();
    assert!((area(&mesh) - polygon_area).abs() < 1e-5);
    let mut mesh = Mesh::default();
    ball(&mut mesh, DVec3::ONE, 0.5, WHITE).unwrap();
    valid(&mesh);
    let (lo, hi) = bounds(&mesh);
    assert!((lo[1] - 0.5).abs() < 1e-6 && (hi[1] - 1.5).abs() < 1e-6);
}

#[test]
fn text_becomes_tex() {
    assert_eq!(text::to_tex("x"), "\\text{x}");
    assert_eq!(text::to_tex("Area $\\pi r^2$"), "\\text{Area }{\\pi r^2}");
    assert_eq!(text::to_tex("50% & #1_a"), "\\text{50\\% \\& \\#1\\_a}");
    assert_eq!(text::to_tex("costs \\$5"), "\\text{costs \\$5}");
    assert_eq!(text::to_tex("$x"), "\\text{\\$x}");
    assert_eq!(text::to_tex("a\\b"), "\\text{a$\\backslash$b}");
}

#[test]
fn text_outlines_come_from_the_renderer() {
    // A renderer drawing a unit square with a square hole for any text.
    text::set_renderer(Some(Box::new(|tex: &str| {
        assert!(tex.starts_with("\\text{"));
        // Font units scaled by 1/1000 and flipped, as MathJax's SVG holds them.
        Some(
            "0.001 0 0 -0.001 0 0\tM0 0 H1000 V-1000 H0 Z\n\
             0.001 0 0 -0.001 0 0\tM250 -250 V-750 H750 V-250 Z"
                .to_owned(),
        )
    })));
    let shape = text::shape("square");
    assert_eq!((shape.min, shape.max), ([0.0, 0.0], [1.0, 1.0]));
    let mut mesh = Mesh::default();
    place(
        &mut mesh,
        &shape.triangles,
        DVec3::new(1.0, 0.0, 0.0),
        DVec3::X * 2.0,
        DVec3::Y * 2.0,
        WHITE,
    )
    .unwrap();
    // 2 x 2 with a 1 x 1 hole.
    assert!((area(&mesh) - 3.0).abs() < 1e-5, "{}", area(&mesh));
    text::set_renderer(None);
    let estimated: std::rc::Rc<TextShape> = text::shape("square");
    assert!(estimated.triangles.vertices.is_empty() && estimated.width() > 0.0);
    // Hidden groups take space without ink.
    let part = text::shape("$\\phantom{ab}c\\textcolor{transparent}{d}$");
    assert_eq!((part.min[0], part.max[0]), (1.0, 1.5));
    let part = text::shape("$\\textcolor{transparent}{ab}\\textcolor{currentColor}{c}$");
    assert_eq!((part.min[0], part.max[0]), (1.0, 1.5));
}

#[test]
fn transparent_paths_keep_their_place_without_ink() {
    text::set_renderer(Some(Box::new(|tex: &str| {
        let square =
            |x: u32, color: &str| format!("0.001 0 0 0.001 {x} 0\tM0 0 H1000 V1000 H0 Z{color}");
        Some(if tex.contains("both") {
            format!("{}\n{}", square(0, "\ttransparent"), square(2, ""))
        } else {
            square(0, "\ttransparent")
        })
    })));
    let shape = text::shape("both");
    assert_eq!((shape.min, shape.max), ([2.0, 0.0], [3.0, 1.0]));
    let none = text::shape("none");
    assert!(none.triangles.vertices.is_empty() && none.width() == 0.0);
    text::set_renderer(None);
}

#[test]
fn colored_tex_tints_its_glyphs() {
    // Two unit squares side by side; the second one `\color{red}`.
    text::set_renderer(Some(Box::new(|_: &str| {
        Some(
            "0.001 0 0 -0.001 0 0\tM0 0 H1000 V-1000 H0 Z\n\
             0.001 0 0 -0.001 0 0\tM2000 0 H3000 V-1000 H2000 Z\tred"
                .to_owned(),
        )
    })));
    let shape = text::shape("tinted");
    let mut mesh = Mesh::default();
    let half = [0.5, 0.5, 0.5, 0.25];
    place(
        &mut mesh,
        &shape.triangles,
        DVec3::ZERO,
        DVec3::X,
        DVec3::Y,
        half,
    )
    .unwrap();
    text::set_renderer(None);
    let left: Vec<_> = (0..mesh.positions.len())
        .filter(|&i| mesh.positions[i][0] < 1.5)
        .map(|i| mesh.colors[i])
        .collect();
    let right: Vec<_> = (0..mesh.positions.len())
        .filter(|&i| mesh.positions[i][0] > 1.5)
        .map(|i| mesh.colors[i])
        .collect();
    assert!(!left.is_empty() && left.iter().all(|&c| c == half));
    // The tint replaces the colour but keeps the placed opacity.
    assert!(!right.is_empty() && right.iter().all(|&c| c == [1.0, 0.0, 0.0, 0.25]));
}
