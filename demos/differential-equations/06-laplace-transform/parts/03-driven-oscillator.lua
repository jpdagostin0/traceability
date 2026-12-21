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
  L.flat(scene)
  -- The equation, the transform's arrow and the algebraic answer X(s), as
  -- the video shows them (the machine at work).
  local machine = require('parts.opening').machine()
  local col = machine[1]
  scene:play(m.FadeIn(col[1], { lag_ratio = 0.1 }))
  scene:play(m.GrowArrow(col[2]), m.FadeIn(machine[2]))
  scene:play(m.Write(col[3]))
  scene:wait(11)
  scene:play(m.FadeOut(machine))
end
