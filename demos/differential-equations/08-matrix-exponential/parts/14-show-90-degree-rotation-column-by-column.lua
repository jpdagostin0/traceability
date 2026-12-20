-- Show90DegreeRotationColumnByColumn: the first column sends i-hat to
-- (0, 1), the second sends j-hat to (-1, 0), a 90 degree rotation.
--
-- Adapted from 3Blue1Brown's "How (and why) to raise e to the power of a
-- matrix | DE6" (_2021/matrix_exp.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Reading the rotation column by column', { source = 677 })
  scene:clear()
  local plane = m.NumberPlane({ x_range = { -3, 3, 1 }, y_range = { -2, 2, 1 } })
  plane:scale(1.8)
  local back_plane = plane:copy()
  back_plane:set_stroke(m.GREY, nil, 0.5)
  back_plane:add_coordinate_labels()
  local origin = plane:c2p(0, 0)
  local plane2 = plane:copy():apply_matrix({ { 0, 0 }, { 1, 1 } }, { about_point = origin })
  local plane3 = plane:copy():apply_matrix({ { 0, -1 }, { 1, 0 } }, { about_point = origin })
  local vects = m.VGroup(m.Arrow(origin, plane:c2p(1, 0), { buff = 0, color = m.GREEN }),
    m.Arrow(origin, plane:c2p(0, 1), { buff = 0, color = m.RED }))
  local matrix = m.IntegerMatrix({ { 0, -1 }, { 1, 0 } }):set_color(m.TEAL)
  matrix:to_corner(m.UL)
  matrix:add_background_rectangle()
  scene:add(back_plane, plane, vects, matrix)
  scene:wait()
  scene:play(m.Transform(plane, plane2, { path_arc = 90 * m.DEGREES }),
    m.Rotate(vects[1], 90 * m.DEGREES, { about_point = origin }),
    m.FlashAround(matrix:get_columns()[1], { color = m.GREEN }), { run_time = 2 })
  scene:wait()
  scene:play(m.Transform(plane, plane3, { path_arc = 90 * m.DEGREES }),
    m.Rotate(vects[2], 90 * m.DEGREES, { about_point = origin }),
    m.FlashAround(matrix:get_columns()[2], { color = m.RED }), { run_time = 2 })
  scene:wait()
  local arc = m.Arc({ start_angle = 5 * m.DEGREES, angle = 80 * m.DEGREES, radius = 1.5, arc_center = origin,
    stroke_width = 3, color = m.GREY_B })
  arc:add_tip({ tip_length = 0.15 })
  local arc2 = arc:copy():rotate(math.pi, { about_point = origin })
  scene:play(m.ShowCreation(arc), m.ShowCreation(arc2))
  scene:wait()
end
