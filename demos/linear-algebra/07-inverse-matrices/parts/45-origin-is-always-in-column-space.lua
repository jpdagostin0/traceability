-- OriginIsAlwaysInColumnSpace: the zero vector stays put, so it is always in the column space.
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (_2016/eola/chapter6.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('The origin is always in the column space', { source = 578 })
  scene:setup_linear_transformation()
  local vector = m.Matrix({ 0, 0 })
  vector:set_color(m.YELLOW)
  local words = m.TexText('is always in the', 'column space', { arg_separator = ' ' })
  words[2]:set_color(m.TEAL)
  words:next_to(vector, m.RIGHT)
  vector:add_background_rectangle()
  words:add_background_rectangle()
  m.VGroup(vector, words):center():to_edge(m.UP)
  local arrow = m.Arrow(vector:get_bottom(), m.ORIGIN, { color = m.YELLOW_C })  -- 2016 Arrow default
  local dot = m.Dot(m.ORIGIN, { color = m.YELLOW })
  scene:play(m.Write(vector), m.Write(words))
  scene:play(m.ShowCreation(arrow))
  scene:play(m.ShowCreation(dot, { run_time = 0.5 }))
  scene:add_foreground_mobject(vector, words, arrow, dot)
  scene:wait()
  scene:apply_transposed_matrix({ { 3, 0 }, { 1, 2 } })
  scene:wait()
  scene:apply_transposed_matrix({ { 1 / 3, -1 / 2 }, { -1 / 3, 1 / 2 } })
  scene:wait()
end
