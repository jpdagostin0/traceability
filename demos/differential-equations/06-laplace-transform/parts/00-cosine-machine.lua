-- LaplaceTransformOfCos (opening pan) and WriteLaplace: the machine this
-- video builds, for f(t) = cos(t), panned around its two poles; then the title.
--
-- Adapted from 3Blue1Brown's "But what is a Laplace Transform?" (_2025/laplace/integration.py, main_supplements.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local L = require 'parts.laplace'
local B = require 'parts.breakdown'

return function(scene)
  scene:section('The machine we will build', { source = 0 })
  scene:clear()
  local st = B.core({ F = L.COS, func_tex = '\\cos({t})', s0 = { 0.2, 1 }, places = 2, t_max = 60 })
  B.add(scene, st)
  L.reorient(scene, 0, 0, { -0.44, -0.47, 0 }, 8)
  L.reorient(scene, 28, 69, { -0.42, 0.29, 1.36 }, 7.45, 6, { st.ct.to(0.02, 1, { run_time = 6 }) })
  L.reorient(scene, -38, 81, { -0.24, 0.38, 1.05 }, 8.77, 6, { st.ct.to(0.02, -1, { run_time = 6 }) })

  -- WriteLaplace.
  scene:section('The Laplace transform', { source = 12 })
  -- The video frames the machine in a screen on a grey card, its title above.
  local card = require('parts.opening').card_over_3d('Laplace Transform')
  scene:play(m.FadeIn(card))
  scene:wait(4)
end
