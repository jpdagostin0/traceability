use crate::Runtime;
use crate::frame::Frame;

/// A runtime drawing `body`, with `conf` as the body of `pipeline.conf`.
fn runtime(conf: &str, body: &str) -> Runtime {
    let mut runtime = Runtime::new();
    runtime
        .load(&format!(
            "function pipeline.conf(t)\n{conf}\nend\nfunction pipeline.draw(pl)\n{body}\nend"
        ))
        .unwrap_or_else(|e| panic!("{e}"));
    runtime
}

fn frame(conf: &str, body: &str) -> Frame {
    runtime(conf, body).frame(0.0).unwrap().clone()
}

fn error(body: &str) -> String {
    runtime("", body).frame(0.0).unwrap_err().message
}

fn bounds(frame: &Frame) -> ([f32; 3], [f32; 3]) {
    frame.drawing.positions.iter().fold(
        ([f32::INFINITY; 3], [f32::NEG_INFINITY; 3]),
        |(lo, hi), p| {
            (
                std::array::from_fn(|i| lo[i].min(p[i])),
                std::array::from_fn(|i| hi[i].max(p[i])),
            )
        },
    )
}

#[test]
fn drawings_stay_out_of_the_model_and_its_measures() {
    let f = frame(
        "t.view = '2d'",
        "pl:line(-1, 0, 0, 1, 0, 0) pl:polygon({ { 0, 0 }, { 1, 0 }, { 0, 1 } })",
    );
    assert!(f.mesh.positions.is_empty() && f.shapes.is_empty());
    assert_eq!((f.volume, f.area), (0.0, 0.0));
    assert!(f.drawing.triangle_count() >= 3);
    assert!(f.drawing.uvs.iter().all(|uv| *uv == [0.0, 0.0]));
}

#[test]
fn lines_are_ribbons_in_2d_and_tubes_in_3d() {
    let flat = frame(
        "t.view = '2d'",
        "pl:line(0, 0, 0, 2, 0, 0, { width = 0.2 })",
    );
    assert_eq!(flat.drawing.vertex_count(), 4);
    let (lo, hi) = bounds(&flat);
    assert_eq!((lo[1], hi[1], lo[2], hi[2]), (-0.1, 0.1, 0.0, 0.0));
    let tube = frame("", "pl:line(0, 0, 0, 2, 0, 0, { width = 0.2 })");
    assert!(tube.drawing.vertex_count() > 4);
    let (lo, hi) = bounds(&tube);
    assert!(hi[2] - lo[2] > 0.15);
    let chosen = frame("", "pl:line(0, 0, 0, 2, 0, 0, { style = 'flat' })");
    assert_eq!(chosen.drawing.vertex_count(), 4);
}

#[test]
fn flat_lines_face_the_keyframed_camera() {
    // Looking from +x (yaw 90 degrees), a line along y widens along z.
    let f = frame(
        "t.view = '2d' t.camera = { { time = 0, yaw = math.pi / 2, pitch = 0, radius = 5 } }",
        "pl:line(0, -1, 0, 0, 1, 0, { width = 0.2 })",
    );
    let (lo, hi) = bounds(&f);
    assert!((hi[2] - lo[2] - 0.2).abs() < 1e-6 && hi[0] - lo[0] < 1e-6);
}

#[test]
fn points_come_in_three_shapes_and_follow_the_transform() {
    let lists = [
        "{ 0, 0, 0, 1, 0, 0, 1, 1, 0 }",
        "{ { 0, 0 }, { 1, 0 }, { 1, 1, 0 } }",
        "mat{ { 0, 0, 0 }, { 1, 0, 0 }, { 1, 1, 0 } }",
    ];
    let meshes: Vec<_> = lists
        .iter()
        .map(|points| {
            frame(
                "t.view = '2d'",
                &format!("pl:translate(5, 0, 0) pl:polyline({points}, {{ width = 0.1 }})"),
            )
            .drawing
        })
        .collect();
    assert!(meshes.windows(2).all(|w| w[0] == w[1]));
    assert!(meshes[0].positions.iter().all(|p| p[0] > 4.9));
}

#[test]
fn colours_and_opacity_set_the_vertex_colours() {
    let f = frame(
        "t.view = '2d'",
        "pl:setColor(0x00ff00)
         pl:polygon({ { 0, 0 }, { 1, 0 }, { 0, 1 } }, { fillOpacity = 0.5 })
         pl:line(0, 0, 0, 1, 1, 0, { color = '#ff0000', opacity = 0.25 })
         pl:dot(0, 0, 0, { color = { 0, 0, 1 } })",
    );
    let colors: std::collections::BTreeSet<_> = f
        .drawing
        .colors
        .iter()
        .map(|c| c.map(|v| (v * 100.0).round() as i32))
        .collect();
    assert_eq!(
        colors.into_iter().collect::<Vec<_>>(),
        [[0, 0, 100, 100], [0, 100, 0, 50], [100, 0, 0, 25]]
    );
}

#[test]
fn polygons_can_skip_the_fill_or_add_an_outline() {
    let outline = frame(
        "t.view = '2d'",
        "pl:polygon({ { 0, 0 }, { 1, 0 }, { 1, 1 }, { 0, 1 } }, { fill = false, stroke = 0xffffff })",
    );
    // Four ribbon segments of two triangles, and no fill.
    assert_eq!(outline.drawing.triangle_count(), 8);
    let both = frame(
        "t.view = '2d'",
        "pl:polygon({ { 0, 0 }, { 1, 0 }, { 1, 1 }, { 0, 1 } }, { stroke = 0xffffff })",
    );
    assert_eq!(both.drawing.triangle_count(), 10);
}

#[test]
fn arrows_end_at_their_tip_and_dots_have_their_radius() {
    let f = frame(
        "t.view = '2d'",
        "pl:arrow(0, 0, 0, 0, 3, 0, { tipLength = 0.5, tipWidth = 0.4 })",
    );
    let (lo, hi) = bounds(&f);
    assert_eq!((lo[1], hi[1]), (0.0, 3.0));
    assert!((hi[0] - 0.2).abs() < 1e-6);
    let dot = frame("t.view = '2d'", "pl:dot(1, 1, 0, { radius = 0.5 })");
    let (lo, hi) = bounds(&dot);
    assert!((hi[0] - 1.5).abs() < 1e-6 && (lo[0] - 0.5).abs() < 1e-3);
    let ball = frame("", "pl:dot(1, 1, 0, { radius = 0.5 })");
    let (lo, hi) = bounds(&ball);
    assert!((hi[1] - 1.5).abs() < 1e-6 && (lo[2] + 0.5).abs() < 1e-3);
}

#[test]
fn text_without_a_renderer_draws_nothing_but_measures() {
    let f = frame("t.view = '2d'", "pl:text(0, 0, 0, 'Hello $x^2$')");
    assert_eq!(f.drawing.vertex_count(), 0);
    let mut runtime = Runtime::new();
    runtime
        .load(
            "local w, h = pipeline.text.measure('abcd', 2) print(w, h) function pipeline.draw() end",
        )
        .unwrap();
    assert_eq!(runtime.take_logs(), ["4\t1.4"]);
}

#[test]
fn drawing_options_are_checked() {
    for (body, needle) in [
        (
            "pl:line(0, 0, 0, 1, 0, 0, { width = -1 })",
            "pl:line: opts.width must be positive",
        ),
        (
            "pl:line(0, 0, 0, 1, 0, 0, { color = 'red' })",
            "pl:line: opts.color must be 0xRRGGBB",
        ),
        (
            "pl:polyline({ 1, 2 })",
            "pl:polyline: a flat points list must hold x, y, z triples",
        ),
        ("pl:polyline('x')", "pl:polyline: points must be"),
        (
            "pl:arrow(0, 0, 0, 1, 0, 0, { style = 'dashed' })",
            "pl:arrow: opts.style must be 'flat' or 'tube'",
        ),
        (
            "pl:text(0, 0, 0, 'a', { anchor = 'middle' })",
            "pl:text: opts.anchor must be",
        ),
        ("pl:dot(0, 0, 0 / 0)", "pl:dot: arguments must be finite"),
    ] {
        let message = error(body);
        assert!(message.contains(needle), "{body}: {message}");
    }
}

#[test]
fn clips_cut_drawings_to_their_rectangle_until_pop() {
    let f = frame(
        "t.view = '2d'",
        "pl:push()
         pl:translate(1, 0, 0)
         pl:clip(-1, -1, 1, 1)
         pl:line(-3, 0, 0, 3, 0, 0, { width = 0.2 })
         pl:polygon({ { 5, 5 }, { 6, 5 }, { 6, 6 } })
         pl:dot(1, 1, 0, { radius = 0.5 })
         pl:pop()
         pl:line(10, 0, 0, 12, 0, 0)",
    );
    let (lo, hi) = bounds(&f);
    assert!(lo[0].abs() < 1e-6 && hi[0] == 12.0);
    let clipped: Vec<_> = f.drawing.positions.iter().filter(|p| p[0] < 5.0).collect();
    let inside = |p: &&[f32; 3]| p[0] > -1e-6 && p[0] < 2.0 + 1e-6 && p[1] < 1.0 + 1e-6;
    assert!(clipped.iter().all(inside));
    // The dot keeps its lower left quarter, as a fan with the cut corners.
    let dot_top = clipped.iter().map(|p| p[1]).fold(f32::MIN, f32::max);
    assert!((dot_top - 1.0).abs() < 1e-6);
    let n = f.drawing.positions.len();
    assert!(f.drawing.indices.iter().all(|&i| (i as usize) < n));
    assert_eq!(f.drawing.colors.len(), n);
    // The ribbon is cut where it leaves the rectangle: area 2 x 0.2.
    let line = frame(
        "t.view = '2d'",
        "pl:clip(-1, -1, 1, 1) pl:line(-3, 0, 0, 3, 0, 0, { width = 0.2 })",
    );
    let area = crate::measure::measure(&line.drawing.positions, &line.drawing.indices).area;
    assert!((area - 0.4).abs() < 1e-6, "{area}");
}

#[test]
fn nested_clips_keep_their_overlap() {
    let f = frame(
        "t.view = '2d'",
        "pl:clip(0, 0, 2, 2) pl:clip(1, -5, 5, 5)
         pl:polygon({ { -4, -4 }, { 4, -4 }, { 4, 4 }, { -4, 4 } })",
    );
    let (lo, hi) = bounds(&f);
    assert_eq!((lo[0], lo[1], hi[0], hi[1]), (1.0, 0.0, 2.0, 2.0));
    assert!(error("pl:scale(0) pl:clip(0, 0, 1, 1)").contains("clip"));
}
