-- CylinderSlices: the bell curve spun into a bell surface, r as the
-- distance to the origin, and the volume as a sum of thin cylinders.
--
-- Adapted from 3Blue1Brown's "Why pi is in the normal distribution (beyond
-- integral tricks)" (_2023/gauss_int/integral.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- The TeacherStudentsScene WhoOrderedMoreDimensions (supplements.py) is a
-- cutaway during the first turn of the surface, as in the video. Changes for
-- the port: the 30 s back-and-forth turn is shortened to the video's span
-- before the cutaway; the unrolled label is a flat rectangle facing the
-- camera and the formula's braces are left out (the words sit under their
-- terms); the thin shells are 0.05 thick out to r = 3 (the video: 0.02 out
-- to 5, ten times as many surfaces).
local m = require 'manim'
local C = require 'parts.common'
local G = require 'parts.gauss'

local sin, cos, exp, PI, TAU = math.sin, math.cos, math.exp, math.pi, 2 * math.pi

--- supplements.py WhoOrderedMoreDimensions.
local function who_ordered(scene)
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  local stds = staging:get_students()
  staging:says(stds[1], 'Why')
  staging:says(stds[2], 'Who ordered \\\\ another dimension?')
  scene:wait(3)
  staging:teacher_says('Well, watch \\\\ what happens')
  scene:wait(3)
  staging:teacher_says('It never hurts to \\\\ try similar problems')
  staging:play_student_changes({ 'pondering', 'erm', 'pondering' }, { look_at = 2 * m.UP })
  scene:wait(3)
end

return function(scene)
  C.start(scene, 'One dimension up', 322)
  local axes = G.get_axes()
  local graph = G.get_gaussian_graph(axes, { opacity = 0.8 })
  local graph_mesh = G.get_mesh(graph)
  scene:add(axes)

  -- Animate in by rotating e^{-x^2}
  local halves = {}
  for i, v_range in ipairs({ { 0, PI }, { PI, TAU } }) do
    halves[i] = m.Surface(function(r, th) return axes:c2p(r * cos(th), r * sin(th), exp(-r * r)) end,
      { u_range = { 0, 3 }, v_range = v_range, resolution = { 24, 24 },
        color = m.interpolate_color(m.BLUE_E, m.BLACK, 0.6), opacity = 0.5 })
  end
  local bell_halves = m.Group(halves[1], halves[2])
  local bell2d = G.get_x_slice(axes, 0).curve
  bell2d:set_stroke(m.TEAL, 3)
  local label2d = C.ctex('f_1({x}) = e^{-{x}^2}')
  local label3d = C.ctex('f_2({x}, {y}) = e^{-({x}^2 + {y}^2)}')
  for _, label in ipairs({ label2d, label3d }) do
    label:fix_in_frame()
    label:move_to(4 * m.LEFT + 2 * m.UP)
  end

  axes:save_state()
  scene:set_camera_orientation(G.orient(0, 90, { focus = m.vec(0, 2, 1), zoom = 1 }))
  axes.y_axis:set_opacity(0)
  axes.labels:set_opacity(0)
  scene:play(m.Create(bell2d), m.Write(label2d))
  scene:wait()

  local label2d_target = label2d:copy():next_to(label3d, m.UP, m.MED_LARGE_BUFF, m.LEFT)
  scene:move_camera(G.orient(-20, 70, { focus = m.ORIGIN, run_time = 6, added_anims = {
    m.Create(halves[1], { run_time = 6 }),
    m.Create(halves[2], { run_time = 6 }),
    m.Rotate(bell2d, PI, { axis = m.OUT, about_point = axes:c2p(0, 0, 0), run_time = 6 }),
    m.Restore(axes, { run_time = 6 }),
    m.TransformMatchingTex(label2d:copy(), label3d, { run_time = 2 }),
    m.Transform(label2d, label2d_target, { run_time = 6 }),
  } }))
  scene:wait()
  scene:play(m.FadeOut(bell_halves, { shift = 0.01 * m.IN }), m.FadeOut(bell2d, { shift = 0.1 * m.IN }),
    m.FadeIn(graph, { shift = 0.01 * m.IN }))
  scene:play(m.Write(graph_mesh, { lag_ratio = 0.01 }))
  scene:wait()

  scene:section('Who ordered another dimension?', { source = 332 })
  local view = G.orient(-20, 70, { focus = m.ORIGIN, zoom = 1 })
  C.cutaway(scene, who_ordered, view)

  -- Rotate the frame (there and back)
  scene:section('Two inputs', { source = 349 })
  scene:move_camera(G.orient(20, nil, { run_time = 8, rate_func = m.there_and_back }))
  scene:set_camera_orientation(view)

  -- Reposition to 2d view
  scene:section('The distance r', { source = 357 })
  local func_labels = m.VGroup(label2d, label3d)
  local mesh_saved = graph_mesh:copy()
  scene:move_camera(G.orient(0, 0, { zoom = 0.8, focus = 1.5 * m.LEFT, run_time = 3, added_anims = {
    m.ApplyMethod(graph, function(g) g:set_opacity(0.25) end, { run_time = 3 }),
    m.ApplyMethod(func_labels, function(f) f:scale(0.75):to_corner(m.UL) end, { run_time = 3 }),
    m.ApplyMethod(graph_mesh, function(g) g:set_stroke(nil, 1) end, { run_time = 3 }),
  } }))

  -- Explain meaning of r
  local x, y = 1.5, 0.75
  local dot = m.Dot(axes:c2p(x, y, 0), { color = m.RED })
  local coords = m.Tex('(x, y)', { font_size = 36 }):next_to(dot, m.UR, m.SMALL_BUFF)
  local x_line = m.Line(axes:c2p(0, 0, 0), axes:c2p(x, 0, 0), { color = m.BLUE, stroke_width = 3 })
  local y_line = m.Line(axes:c2p(x, 0, 0), axes:c2p(x, y, 0), { color = m.YELLOW, stroke_width = 3 })
  local r_line = m.Line(axes:c2p(x, y, 0), axes:c2p(0, 0, 0), { color = m.RED, stroke_width = 3 })
  local lines = { x_line, y_line, r_line }
  local labels = {}
  for i, name in ipairs({ 'x', 'y', 'r' }) do
    local line = lines[i]
    local v = line:get_vector()
    local normal = m.vec(v[2], -v[1], 0) -- rotate_vector(v, -90 degrees)
    labels[i] = m.Tex(name, { color = ({ m.BLUE, m.YELLOW, m.RED })[i] }):scale(0.85)
    labels[i]:next_to(line:get_center(), normal, m.SMALL_BUFF)
  end
  scene:play(m.FadeIn(dot, { scale = 0.5 }), m.FadeIn(coords))
  for i = 1, 3 do scene:play(m.Create(lines[i]), m.Write(labels[i])) end

  -- Plug in r
  scene:section('Plug in r', { source = 361 })
  local r_label_rect = m.SurroundingRectangle(labels[3], { buff = m.SMALL_BUFF, color = m.RED, stroke_width = 2 })
  local arrow_end = axes:c2p(-3, 3, 0) + 3.2 * m.LEFT + 0.25 * m.UP
  local arrow = m.CurvedArrow(r_label_rect, arrow_end, { buff = 0.25, angle = 45 * m.DEGREES, color = m.RED })
  scene:play(m.Create(r_label_rect))
  scene:play(m.Create(arrow))
  scene:wait()

  -- Show Pythagorean equations
  local r_func = C.ctex('= e^{-{r}^2}')
  r_func:match_height(label2d):scale(0.8)
  r_func:next_to(label3d, m.RIGHT, m.MED_SMALL_BUFF)
  r_func:fix_in_frame()
  local pythag = C.ctex('{x}^2 + {y}^2 = {r}^2')
  pythag:next_to(label3d, m.DOWN, 2.0, m.LEFT)
  pythag:fix_in_frame()
  scene:section('e to the minus r squared', { source = 365 })
  scene:play(m.FadeIn(r_func, { shift = 0.3 * m.RIGHT }), m.FadeOut(arrow, { scale = 0.8, shift = m.DR + m.RIGHT }),
    m.FadeOut(r_label_rect))
  scene:wait()
  scene:section('Pythagoras', { source = 368 })
  local flashes = {}
  for i = 1, 3 do flashes[i] = m.ShowPassingFlash(lines[i]:copy():set_stroke(nil, 8), { time_width = 1.5 }) end
  scene:play(unpack(flashes))
  scene:play(m.FadeIn(pythag, { shift = 0.3 * m.DOWN }))
  scene:wait(2)
  scene:section('x squared plus y squared is r squared', { source = 376 })
  local xy_rect = m.SurroundingRectangle(label3d, { buff = 0.025, color = m.TEAL, stroke_width = 1 }):fix_in_frame()
  local r_rect = m.SurroundingRectangle(r_func, { buff = 0.025, color = m.TEAL, stroke_width = 1 }):fix_in_frame()
  scene:play(m.Create(xy_rect))
  scene:wait()
  scene:play(m.Transform(xy_rect, r_rect))
  scene:play(m.FadeOut(xy_rect))
  scene:wait(6) -- the captions' long sentence here
  local functions = m.VGroup(label2d, label3d, r_func)

  -- Emphasize rotational symmetry
  scene:section('Circular symmetry', { source = 385 })
  scene:play(m.FadeOut(x_line), m.FadeOut(y_line), m.FadeOut(labels[1]), m.FadeOut(labels[2]), m.FadeOut(pythag))
  local angle = m.ValueTracker(0)
  local scale = m.ValueTracker(1)
  local r0, a0 = math.sqrt(x * x + y * y), math.atan2(y, x)
  local function point()
    local r, a = r0 * scale:get_value(), a0 + angle:get_value()
    return r, a
  end
  scene:remove(r_line, dot, coords, labels[3])
  local moving = m.always_redraw(function()
    local r, a = point()
    local p = axes:c2p(r * cos(a), r * sin(a), 0)
    local line = m.Line(p, axes:c2p(0, 0, 0), { color = m.RED, stroke_width = 3 })
    local d = m.Dot(p, { color = m.RED })
    local co = m.Tex('(x, y)', { font_size = 36 }):next_to(d, m.UR, m.SMALL_BUFF)
    local rl = m.Tex('r', { color = m.RED }):scale(0.85):next_to(line:get_center(), m.UL, m.SMALL_BUFF)
    return m.VGroup(line, d, co, rl)
  end)
  local circle = m.always_redraw(function()
    local r, a = point()
    local sweep = math.max(angle:get_value(), 1e-3)
    if scale:get_value() < 1 or angle:get_value() >= TAU - 1e-6 then sweep = TAU end
    local z = G.func(r, 0) + 0.02
    local pts = {}
    for i = 0, 96 do
      local t = a0 + sweep * i / 96 - (sweep >= TAU and 0 or 0)
      pts[#pts + 1] = axes:c2p(r * cos(t), r * sin(t), z)
    end
    return m.VMobject(pts, { color = m.RED, stroke_width = 2 })
  end)
  scene:add(moving, circle)
  scene:move_camera(G.orient(30, 60, { focus = m.ORIGIN, zoom = 1, run_time = 7, added_anims = {
    m.ChangeValue(angle, TAU, { run_time = 7 }),
    m.Transform(graph_mesh, mesh_saved, { run_time = 7 }),
  } }))
  scene:wait()
  scene:section('Every circle has one height', { source = 400 })
  scene:play(m.ChangeValue(scale, 0.1, { rate_func = m.there_and_back, run_time = 8 }))
  scene:wait()
  scene:play(m.FadeOut(moving), m.FadeOut(circle))

  -- Dynamic cylinder
  scene:section('Thin cylinders', { source = 409 })
  local r_tracker = m.ValueTracker(0)
  local cylinder = m.always_redraw(function() return G.get_cylinder(axes, r_tracker:get_value()) end)
  local delta_r = 0.1
  local cylinders = m.Group()
  for i = 0, 29 do cylinders:add(G.get_cylinder(axes, i * delta_r, { opacity = 0.5 })) end
  scene:add(cylinder)
  scene:move_camera(G.orient(-15, 75, { zoom = 8 / 5.5, run_time = 10, added_anims = {
    m.ApplyMethod(graph, function(g) g:set_opacity(0.1) end, { run_time = 2 }),
    m.FadeIn(cylinders, { lag_ratio = 0.9, run_time = 10 }),
    m.ChangeValue(r_tracker, 3, { rate_func = m.linear, run_time = 10 }),
  } }))
  scene:wait()

  -- Isolate one particular cylinder
  scene:section('One cylindrical shell', { source = 414 })
  scene:move_camera(G.orient(-27, 71, { run_time = 3, added_anims = {
    m.ChangeValue(r_tracker, 0.7, { run_time = 3 }),
    m.ApplyMethod(cylinders, function(c) c:set_opacity(0.1) end, { run_time = 3 }),
  } }))

  -- Unwrap cylinder
  scene:section('A soup can label', { source = 423 })
  local r = 0.7
  local xu, zu = axes.x_axis:get_unit_size(), axes.z_axis:get_unit_size()
  local R, H = r * xu, G.func(r, 0) * zu
  local eq_kw = { font_size = 35 }
  local area_eq1 = m.TexText('Area = ', '(Circumference)', '(Height)', { font_size = 35 })
  local area_eq2 = C.row(C.ctex('\\text{Area} =', eq_kw), C.ctex('2 \\pi {r}', eq_kw), C.ctex('\\cdot e^{-{r}^2}', eq_kw))
  for _, eq in ipairs({ area_eq1, area_eq2 }) do eq:fix_in_frame():to_corner(m.UL) end
  scene:add(functions)
  scene:play(m.FadeIn(area_eq1, { shift = m.DOWN }),
    m.ApplyMethod(functions, function(f) f:shift(1.5 * m.DOWN):scale(0.7, { about_edge = m.DL }):set_opacity(0.75) end))
  scene:wait()

  axes.labels[3]:set_opacity(0)
  -- The label, unrolled to face the camera.
  local view_now = G.orient(-27, 71)
  local th, ph = view_now.theta, view_now.phi
  local right = m.vec(-sin(th), cos(th), 0)
  local up = m.vec(-cos(ph) * cos(th), -cos(ph) * sin(th), sin(ph))
  local W = TAU * R
  -- manim puts it beside and above (next_to [1, 0, 1]); the portrait pane
  -- has no room beside, so it hangs straight above the cylinder.
  local center = axes:c2p(0, 0, 0) + m.vec(0, 0, H + 0.6 + H / 2)
  local function on_rect(u, v) return center + right * (u * W) + up * (v * H) end
  local rect = m.Surface(function(u, v) return on_rect(u - 0.5, v - 0.5) end,
    { u_range = { 0, 1 }, v_range = { 0, 1 }, resolution = { 1, 1 }, color = m.BLUE_E })
  local rect_top = m.Line(on_rect(-0.5, 0.5), on_rect(0.5, 0.5), { color = m.RED, stroke_width = 3 })
  local rect_side = m.Line(on_rect(-0.5, -0.5), on_rect(-0.5, 0.5), { color = m.PINK, stroke_width = 3 })
  local pre_rect = G.get_cylinder(axes, r)
  scene:add(pre_rect)
  -- manim's focus is (1, 0.15, 1); 0.6 higher keeps the label hanging above
  -- the cylinder clear of the formulas in the top-left corner.
  scene:move_camera({ zoom = 8 / 7, focus = m.vec(1.0, 0.15, 1.6), run_time = 2, added_anims = {
    m.ApplyMethod(pre_rect, function(p) p:scale(0.95):shift(m.vec(0, 0, H + 1.0)) end, { run_time = 2 }),
  } })
  scene:play(m.ReplacementTransform(pre_rect, rect, { run_time = 2 }))
  scene:wait()

  -- Show cylinder area
  scene:section('Circumference', { source = 428 })
  local rim = {}
  for i = 0, 96 do
    local t = TAU * i / 96
    rim[#rim + 1] = axes:c2p(r * cos(t), r * sin(t), G.func(r, 0))
  end
  local rim_circle = m.VMobject(rim, { color = m.RED, stroke_width = 3 })
  local height_line = m.Line(axes:c2p(0, -r, 0), axes:c2p(0, -r, G.func(r, 0)), { color = m.PINK, stroke_width = 3 })
  local circ_word, height_word = area_eq1[2], area_eq1[3]
  scene:play(m.Create(rim_circle), m.Create(rect_top))
  scene:play(
    m.Transform(area_eq1[1], area_eq2[1]),
    m.Write(area_eq2[2]),
    m.ApplyMethod(circ_word, function(w) w:scale(0.75):next_to(area_eq2[2], m.DOWN, m.SMALL_BUFF) end),
    m.ApplyMethod(height_word, function(w) w:next_to(area_eq2[2], m.RIGHT) end)
  )
  scene:wait()
  scene:section('Height', { source = 435 })
  scene:play(m.FadeOut(rim_circle), m.FadeOut(rect_top), m.Create(rect_side), m.Create(height_line))
  scene:play(
    m.ApplyMethod(height_word, function(w)
      -- manim: under the e^{-r^2} brace, left-aligned; kept clear of
      -- (Circumference), which is wider than 2 pi r.
      w:scale(0.75):next_to(area_eq2[3], m.DOWN, m.SMALL_BUFF, m.LEFT)
      local gap = circ_word:get_right()[1] + m.SMALL_BUFF - w:get_left()[1]
      if gap > 0 then w:shift(gap * m.RIGHT) end
    end),
    m.FadeIn(area_eq2[3], { shift = 0.3 * m.LEFT })
  )
  scene:wait()
  -- manim fades these over 1 s of the 15 s move; move_camera's run_time
  -- applies to its added animations, so the fade finishes in the first 15th.
  local first_second = { rate_func = function(t) return m.smooth(math.min(1, 15 * t)) end }
  scene:move_camera(G.orient(-15, 66, { focus = m.ORIGIN, zoom = 2, run_time = 15, added_anims = {
    m.FadeOut(rect, first_second), m.FadeOut(rect_side, first_second), m.FadeOut(height_line, first_second),
  } }))

  -- Show thickness
  scene:section('A little thickness dr', { source = 449 })
  local thick = G.get_thick_cylinder(axes, r, delta_r)
  local thin = G.get_thick_cylinder(axes, r, 0.1 * delta_r)
  scene:remove(cylinder)
  scene:add(thin)
  scene:play(m.Transform(thin, thick))
  local ring_mark = m.Line(axes:c2p(r, 0, G.func(r, 0) + 0.02), axes:c2p(r + delta_r, 0, G.func(r, 0) + 0.02),
    { color = m.RED, stroke_width = 3 })
  local dr_label = C.ctex('d{r}', { font_size = 24 })
  dr_label:move_to(axes:c2p(r + delta_r / 2, 0, G.func(r, 0)) + 0.25 * m.OUT)
  local dr_brace = m.VGroup(ring_mark, dr_label)
  scene:play(m.Write(dr_brace))
  scene:wait()
  local volume_eq = C.row(C.ctex('\\text{Volume} =', eq_kw), C.ctex('2 \\pi {r}', eq_kw), C.ctex('\\cdot e^{-{r}^2}', eq_kw), C.ctex('d{r}', eq_kw))
  volume_eq:fix_in_frame():to_corner(m.UL)
  scene:play(
    m.LaggedStart(m.FadeOut(circ_word, { shift = m.DOWN }), m.FadeOut(height_word, { shift = m.DOWN })),
    m.FadeOut(area_eq1[1], { shift = m.DOWN }),
    m.ReplacementTransform(area_eq2[1], volume_eq[1]),
    m.ReplacementTransform(area_eq2[2], volume_eq[2]),
    m.ReplacementTransform(area_eq2[3], volume_eq[3])
  )
  scene:play(m.FadeIn(volume_eq[4]))
  scene:wait()

  -- Show all cylinders
  scene:section('Add up every shell', { source = 461 })
  local ikw = { font_size = 35, display = true }
  local integral = C.row(C.ctex('\\int_0^\\infty', ikw), C.ctex('2 \\pi {r}', ikw), C.ctex('\\cdot e^{-{r}^2}', ikw),
    C.ctex('d{r}', ikw))
  integral:fix_in_frame():to_corner(m.UL)
  scene:play(
    m.FadeOut(volume_eq[1], { shift = m.LEFT }),
    m.FadeIn(integral[1], { shift = m.LEFT }),
    m.ReplacementTransform(volume_eq[2], integral[2]),
    m.ReplacementTransform(volume_eq[3], integral[3]),
    m.ReplacementTransform(volume_eq[4], integral[4])
  )
  local thick_cylinders = {}
  for i = 0, 29 do thick_cylinders[#thick_cylinders + 1] = G.get_thick_cylinder(axes, i * delta_r, delta_r, { opacity = 0.8 }) end
  G.show_increasing_subsets(scene, thick_cylinders, 8)
  scene:play(m.FadeOut(m.Group(unpack(thick_cylinders)), { shift = 0.1 * m.IN }))
  scene:wait()

  scene:section('Thinner and thinner shells', { source = 469 })
  local small_dr = 0.05
  local thin_target = G.get_thick_cylinder(axes, r, small_dr)
  scene:play(
    m.Transform(thin, thin_target),
    m.ApplyMethod(ring_mark, function(l) l:put_start_and_end_on(axes:c2p(r, 0, G.func(r, 0) + 0.02),
      axes:c2p(r + small_dr, 0, G.func(r, 0) + 0.02)) end),
    { run_time = 3 }
  )
  local thin_cylinders = {}
  for i = 0, 59 do thin_cylinders[#thin_cylinders + 1] = G.get_thick_cylinder(axes, i * small_dr, small_dr, { opacity = 0.5 }) end
  G.camera_to(scene, G.orient(20, 70, { zoom = 1, focus = m.OUT, run_time = 20 }))
  scene:play(
    m.FadeOut(dr_brace), m.FadeOut(thin, { shift = 2 * m.IN }), m.FadeOut(functions), m.FadeOut(integral),
    { run_time = 2 }
  )
  G.show_increasing_subsets(scene, thin_cylinders, 18)
  scene:wait()
end
