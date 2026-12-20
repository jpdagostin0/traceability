-- DrivenHarmonicOscillatorEquation: the equation the series will solve,
-- a mass on a spring pushed by a cosine force.
--
-- Adapted from 3Blue1Brown's "But what is a Laplace Transform?" (_2025/laplace/main_equations.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local L = require 'parts.laplace'

return function(scene)
  scene:section('A driven harmonic oscillator', { source = 60 })
  scene:clear()
  local colors = m.color_gradient({ m.TEAL, m.RED }, 3)
  local c = {}
  for i = 1, 3 do c[i] = L.hex(colors[i]) end
  local eq = m.Tex(string.format('m {\\textcolor{%s}{x\'\'(t)}} + \\mu {\\textcolor{%s}{x\'(t)}} + k {\\textcolor{%s}{x(t)}}'
    .. ' = F_0 \\cos({\\textcolor{%s}{\\omega}} t)', c[3], c[2], c[1], L.hex(m.PINK)), { font_size = 48 })
  scene:play(m.FadeIn(eq, { lag_ratio = 0.1 }))
  scene:wait(14)
  scene:play(m.FadeOut(eq))
end
