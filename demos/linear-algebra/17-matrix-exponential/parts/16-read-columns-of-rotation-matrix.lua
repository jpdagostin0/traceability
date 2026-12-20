-- ReadColumnsOfRotationMatrix (then ExplicitSolution): the rotation matrix
-- [[cos t, -sin t], [sin t, cos t]] read column by column, each column
-- where a basis vector lands after turning by t; multiplying it by the
-- initial state gives x(t) and y(t) explicitly.
--
-- Adapted from 3Blue1Brown's "How (and why) to raise e to the power of a
-- matrix | DE6" (_2021/matrix_exp.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('The general rotation matrix', { source = 742 })
  scene:clear()
  -- Setup
  local plane = m.NumberPlane({ x_range = { -3, 3, 1 }, y_range = { -1, 2, 1 }, faded_line_ratio = 0 })
  plane:scale(3.0)
  plane:shift(m.DOWN * 1.5)
  local origin = plane:c2p(0, 0)
  local b_plane = plane:copy()
  b_plane:set_stroke(m.GREY_B, nil, 0.5)
  local angle = 50 * m.DEGREES
  local c, s = math.cos(angle), math.sin(angle)
  local plane2 = plane:copy():apply_matrix({ { c, 0 }, { s, 1 } }, { about_point = origin })
  local plane3 = plane:copy():apply_matrix({ { c, -s }, { s, c } }, { about_point = origin })
  local coords = plane:copy()
  coords:add_coordinate_labels({ -2, -1, 1, 2 }, { -1, 1 })
  scene:add(b_plane, plane, coords.coordinate_labels)

  local matrix = m.Matrix({ { '\\cos(t)', '-\\sin(t)' }, { '\\sin(t)', '\\cos(t)' } }, { h_buff = 2.0 })
  matrix:add_background_rectangle()
  matrix:set_height(1.5)
  matrix:to_corner(m.UL)
  scene:add(matrix)
  local basis_vectors = m.VGroup(m.Arrow(origin, plane:c2p(1, 0), { buff = 0, color = m.GREEN }),
    m.Arrow(origin, plane:c2p(0, 1), { buff = 0, color = m.RED }))
  local basis_shadows = basis_vectors:copy():set_opacity(0.5)
  scene:add(basis_shadows, basis_vectors)
  scene:play(m.FlashAround(matrix:get_columns()[1], { color = m.GREEN }))
  scene:wait()

  -- Show action on basis vectors
  local rot = basis_vectors:copy()
  for _, v in ipairs(rot.submobjects) do v:rotate(angle, { about_point = origin }) end
  local rbl = m.VGroup(m.Matrix({ { '\\cos(t)' }, { '\\sin(t)' } }), m.Matrix({ { '-\\sin(t)' }, { '\\cos(t)' } }))
  for i, dir in ipairs({ m.UR, m.LEFT }) do
    rbl[i]:set_color(i == 1 and m.GREEN or m.RED)
    rbl[i]:scale(0.7)
    rbl[i]:next_to(rot[i]:get_end(), dir, m.SMALL_BUFF)
    rbl[i]:add_background_rectangle()
  end
  local arcs = m.VGroup(m.Arc({ start_angle = 0, angle = angle, arc_center = origin, radius = 0.5 }),
    m.Arc({ start_angle = math.pi / 2, angle = angle, arc_center = origin, radius = 0.5 }))
  arcs:set_stroke(m.WHITE, 2)
  local arc_label = m.Tex('t')
  arc_label:next_to(arcs[1], m.RIGHT, m.SMALL_BUFF)
  arc_label:shift(m.UP * m.SMALL_BUFF)
  local h_line = m.DashedLine(origin, plane:c2p(c, 0))
  local v_line = m.DashedLine(plane:c2p(c, 0), plane:c2p(c, s))
  local cos_label = m.Tex('\\cos(t)'):scale(0.7):next_to(h_line, m.DOWN, m.SMALL_BUFF)
  local sin_label = m.Tex('\\sin(t)'):scale(0.7):next_to(v_line, m.RIGHT, m.SMALL_BUFF)

  scene:play(m.TransformFromCopy(matrix:get_columns()[1], rbl[1]), m.Transform(plane, plane2, { path_arc = angle }),
    m.Transform(basis_vectors[1], rot[1], { path_arc = angle }), { run_time = 2 })
  local rects = m.VGroup()
  for _, entry in ipairs(rbl[1]:get_entries().submobjects) do
    rects:add(m.SurroundingRectangle(entry, { color = m.WHITE, stroke_width = 2, buff = 0.05 }))
  end
  scene:play(m.ShowCreation(h_line), m.FadeIn(rects[1]), m.FadeIn(cos_label))
  scene:play(m.ShowCreation(v_line), m.FadeOut(rects[1]), m.FadeIn(rects[2]), m.FadeIn(sin_label))
  scene:play(m.FadeOut(rects[2]))
  scene:wait()
  scene:section('The second column', { source = 757 })
  scene:play(m.FlashAround(matrix:get_columns()[2], { color = m.RED }))
  scene:play(m.TransformFromCopy(matrix:get_columns()[2], rbl[2]), m.Transform(plane, plane3, { path_arc = angle }),
    m.Transform(basis_vectors[2], rot[2], { path_arc = angle }), { run_time = 2 })
  scene:wait()
  scene:play(m.FadeIn(arc_label), m.ShowCreation(arcs[1]), m.ShowCreation(arcs[2]))
  scene:wait()

  -- The state after t units of time: this matrix times the initial state.
  scene:section('Applied to the initial state', { source = 769 })
  local ic = m.Matrix({ { 'x_0' }, { 'y_0' } }, { bracket_h_buff = 0.1 })
  ic:set_color(m.BLUE_B)
  ic:match_height(matrix)
  ic:next_to(matrix, m.RIGHT, m.SMALL_BUFF)
  ic:add_background_rectangle()
  scene:play(m.FadeIn(ic, { shift = m.LEFT }))
  scene:wait(2)

  -- ExplicitSolution
  scene:section('Explicit solution', { source = 780 })
  local solutions = m.VGroup(
    m.Tex('x(t)', '=', '\\cos(t)', 'x_0', '-', '\\sin(t)', 'y_0'),
    m.Tex('y(t)', '=', '\\sin(t)', 'x_0', '+', '\\cos(t)', 'y_0'))
  for _, sol in ipairs(solutions.submobjects) do
    sol[4]:set_color(m.BLUE_D)
    sol[7]:set_color(m.BLUE_B)
  end
  solutions:arrange(m.DOWN, m.MED_LARGE_BUFF)
  solutions:to_corner(m.UR)
  local back = m.BackgroundRectangle(solutions, { buff = m.MED_SMALL_BUFF })
  scene:add(back)
  for _, sol in ipairs(solutions.submobjects) do scene:play(m.Write(sol)) end
  scene:wait()
end
