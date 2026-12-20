-- GeometricReasoningForRomeoJuliet's opening (the brace "90-degree rotation
-- matrix" under M) and Show90DegreeRotation: the plane turned a quarter turn.
--
-- Adapted from 3Blue1Brown's "How (and why) to raise e to the power of a
-- matrix | DE6" (_2021/matrix_exp.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('A 90 degree rotation matrix', { source = 634 })
  scene:clear()
  local equation = C.get_2d_equation({ { '0', '-1' }, { '1', '0' } })
  equation:to_edge(m.UP)
  local mat = equation[4]
  local mat_brace = m.Brace(mat, m.DOWN, { buff = m.SMALL_BUFF })
  local mat_label = m.TexText('90-degree rotation matrix', { font_size = 30, color = m.TEAL })
  mat_label:next_to(mat_brace, m.DOWN, m.SMALL_BUFF)
  scene:add(equation)
  -- Show90DegreeRotation
  local plane = m.NumberPlane({ x_range = { -4, 4, 1 }, y_range = { -2, 2, 1 } })
  plane:scale(1.5)
  plane:shift(m.DOWN * 1.2)
  local back_plane = plane:copy()
  back_plane:set_stroke(m.GREY, nil, 0.5)
  local vects = m.VGroup(m.Arrow(plane:c2p(0, 0), plane:c2p(1, 0), { buff = 0, color = m.GREEN }),
    m.Arrow(plane:c2p(0, 0), plane:c2p(0, 1), { buff = 0, color = m.RED }))
  local moving = m.VGroup(plane, vects)
  scene:play(m.GrowFromCenter(mat_brace), m.Write(mat_label, { run_time = 1 }), m.FadeIn(back_plane), m.FadeIn(moving))
  scene:play(m.Rotate(moving, 90 * m.DEGREES, { about_point = plane:c2p(0, 0), run_time = 3 }))
end
