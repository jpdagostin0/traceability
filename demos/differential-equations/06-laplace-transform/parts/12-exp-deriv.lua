-- ExpDeriv: the derivative of e^{st} is s e^{st}; taking a derivative
-- is multiplying by s.
--
-- Adapted from 3Blue1Brown's "But what is a Laplace Transform?" (_2025/laplace/main_equations.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local L = require 'parts.laplace'

return function(scene)
  scene:section('Derivative is times s', { source = 260 })
  scene:clear()
  local lhs = L.tex('e^{{s}{t}}', { font_size = 90 })
  local rhs = L.tex('{s} e^{{s}{t}}', { font_size = 90 })
  m.VGroup(lhs, rhs):arrange(m.RIGHT, 4)
  local top = m.CurvedArrow(lhs:get_corner(m.UR), rhs:get_corner(m.UL), { angle = -75 * L.DEG })
  local bottom = m.CurvedArrow(lhs:get_corner(m.DR), rhs:get_corner(m.DL), { angle = 75 * L.DEG })
  bottom:shift(0.25 * m.DOWN)
  local top_label = L.tex('d / d{t}', { font_size = 60 }):next_to(top, m.UP)
  local bottom_label = L.tex('\\times {s}', { font_size = 60 }):next_to(bottom, m.DOWN)
  scene:add(lhs)
  scene:play(m.TransformFromCopy(lhs, rhs, { path_arc = -75 * L.DEG }), m.Create(top), m.FadeIn(top_label),
    { run_time = 1.5 })
  scene:wait()
  scene:play(m.TransformFromCopy(top, bottom), m.TransformFromCopy(top_label, bottom_label))
  scene:wait(4)
end
