-- BreakDownLaplaceTransform: the same machine for f(t) = e^{1.5t}: nothing
-- has really changed, only the explosion (the pole) is at s = 1.5 now.
--
-- Adapted from 3Blue1Brown's "But what is a Laplace Transform?" (_2025/laplace/integration.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local L = require 'parts.laplace'
local B = require 'parts.breakdown'
local ctx = require 'parts.ctx'

return function(scene)
  scene:section('Same machine, shifted', { source = 1490 })
  local stash = {}
  for _, mob in ipairs(scene.mobjects) do stash[#stash + 1] = mob end
  ctx.exp.stash = stash
  scene:clear()
  local F = L.exp_sum({ { 1, 0, 1.5, 0 } })
  local st = B.core({ F = F, func_tex = 'e^{1.5{t}}', s0 = { 2, 1 }, t_max = 30 })
  B.add(scene, st)
  L.reorient(scene, 0, 52, { -0.69 - 3.6, 0.41 - 0.5, 0.56 }, 10.93)
  local rect = m.SurroundingRectangle(st.int_plane.label, { color = m.YELLOW, stroke_width = 2 }):fix_in_frame()
  L.reorient(scene, 20, 68, { -0.45 - 3.6, 0.24 - 0.5, 0.17 }, 6.28, 6, { st.ct.to(1.6, -1, { run_time = 6 }) })
  scene:play(m.Create(rect))
  scene:play(L.surround(rect, st.exp_plane.label))
  B.draw_upper_plot(scene, st, 6)
  scene:play(m.FadeOut(rect))
  scene:section('The pole at 1.5', { source = 1510 })
  L.reorient(scene, 24, 65, { -0.35 - 3.6, 1.85 - 0.5, 1.61 }, 11.2, 4, { st.ct.to(1.6, 0, { run_time = 4 }) })
  scene:play(st.ct.to(1.501, 0, { run_time = 4 }))
end
