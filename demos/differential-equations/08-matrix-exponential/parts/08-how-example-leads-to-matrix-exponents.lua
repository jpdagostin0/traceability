-- HowExampleLeadsToMatrixExponents: the Romeo and Juliet example on a
-- screen leads to e to a matrix, which leads back to a second screen.
--
-- Adapted from 3Blue1Brown's "How (and why) to raise e to the power of a
-- matrix | DE6" (_2021/matrix_exp.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('The example leads to matrix exponents', { source = 519 })
  scene:clear()
  scene:add(m.FullScreenRectangle({ fill_color = m.GREY_E, fill_opacity = 1, stroke_width = 0 }))
  local screen = m.ScreenRectangle({ height = 3, fill_color = m.BLACK, fill_opacity = 1, color = m.BLUE_B, stroke_width = 2 })
  screen:to_edge(m.LEFT)
  scene:add(screen)
  local label = m.TexText('Romeo and Juliet'):set_color(m.GREY_B):move_to(screen)
  scene:add(label)

  -- Mat exp
  local mat_exp = C.get_matrix_exponential({ { 'a', 'b' }, { 'c', 'd' } }, { height = 2,
    matrix_config = { h_buff = 0.95, v_buff = 0.75 } })
  mat_exp:set_x(m.FRAME_WIDTH / 4)
  local arrow = m.Arrow(screen:get_right(), mat_exp[1]:get_left())
  scene:play(m.GrowArrow(arrow), m.FadeIn(mat_exp, { shift = m.RIGHT }))
  scene:wait()

  -- New screen
  local screen2 = screen:copy()
  screen2:set_stroke(m.GREY_BROWN, 2)
  screen2:to_corner(m.DR)
  mat_exp:generate_target()
  mat_exp.target:to_edge(m.UP)
  mat_exp.target:set_x(screen2:get_x())
  local double_arrow = m.VGroup(m.Arrow(mat_exp.target:get_bottom() + m.LEFT * 0.3, screen2:get_top() + m.LEFT * 0.3),
    m.Arrow(screen2:get_top() + m.RIGHT * 0.3, mat_exp.target:get_bottom() + m.RIGHT * 0.3))
  scene:play(m.MoveToTarget(mat_exp), m.GrowFromCenter(double_arrow),
    m.Transform(arrow, m.Arrow(screen:get_right(), screen2:get_left())), m.FadeIn(screen2, { shift = m.DOWN }))
  scene:wait()
end
