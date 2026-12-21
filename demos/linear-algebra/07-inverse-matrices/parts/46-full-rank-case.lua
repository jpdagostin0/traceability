-- FullRankCase: full rank: only the zero vector lands on the origin.
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (_2016/eola/chapter6.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Only zero lands on zero', { source = 586 })
  scene:setup_linear_transformation({ foreground_plane_kwargs = { faded_line_ratio = 0 } })
  local t_matrices = { { { 2, 1 }, { -3, 2 } }, { { 1 / 2, 1 }, { 1 / 3, -1 / 2 } } }
  local vector = m.Matrix({ 0, 0 })
  vector:set_color(m.YELLOW)
  local title = m.VGroup(m.TexText('Only'), vector, m.TexText('lands on'), vector:copy())
  title:arrange(m.RIGHT, 0.2)
  title:to_edge(m.UP)
  for _, mob in ipairs(title.submobjects) do mob:add_background_rectangle() end
  local arrow = m.Arrow(vector:get_bottom(), m.ORIGIN, { color = m.YELLOW_C })  -- 2016 Arrow default
  local dot = m.Dot(m.ORIGIN, { color = m.YELLOW })
  local words_on = false
  for _, t_matrix in ipairs(t_matrices) do
    scene:apply_transposed_matrix(t_matrix)
    if not words_on then
      scene:play(m.Write(title))
      scene:play(m.ShowCreation(arrow))
      scene:play(m.ShowCreation(dot, { run_time = 0.5 }))
      scene:add_foreground_mobject(title, arrow, dot)
      words_on = true
    end
    scene:apply_inverse_transpose(t_matrix)
    scene:wait()
  end
end
