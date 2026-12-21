-- SlowlyRotateIHat (with DeterminantGraphForRotatingIHat): i-hat turns towards j-hat and past it while the determinant falls through 0, graphed in the corner.
--
-- Adapted from 3Blue1Brown's "The determinant" (_2016/eola/chapter5.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('i-hat turns past j-hat', { source = 304 })
  scene:setup_linear_transformation()
  scene:add_unit_square()
  -- DeterminantGraphForRotatingIHat, shown beside it: det = cos(pi t / T).
  local length, height = 4, 1.2
  local t_axis = m.Line(m.ORIGIN, m.RIGHT * length, { color = m.WHITE, stroke_width = 2 })
  local det_axis = m.Line(m.DOWN * height, m.UP * height, { color = m.WHITE, stroke_width = 2 })
  local graph = m.FunctionGraph(function(x) return height * 0.5 * math.cos(math.pi * x / length) end,
    { x_range = { 0, length, length / 120 }, color = m.YELLOW })
  local det_word = m.TexText('Det'):scale(0.8)
  det_word:next_to(det_axis, m.RIGHT, m.SMALL_BUFF, m.UP)
  local time_word = m.TexText('time'):scale(0.8)
  time_word:next_to(t_axis, m.UP, m.SMALL_BUFF, m.RIGHT)
  local everything = m.VGroup(det_axis, t_axis, det_word, time_word, graph)
  -- The video composites it at the lower left.
  everything:scale(1.15)
  everything:to_corner(m.DL, 0.4)
  local backing = m.BackgroundRectangle(everything, { buff = 0.2, fill_opacity = 0.85 })
  scene:add_foreground_mobject(backing, det_axis, t_axis, det_word, time_word)
  scene:add_foreground_mobject(graph)
  scene:remove(graph)
  scene:apply_transposed_matrix({ { -1, 0 }, { 0, 1 } }, {
    path_arc = math.pi, run_time = 30, rate_func = m.linear,
    added_anims = { m.Create(graph) },
  })
end
