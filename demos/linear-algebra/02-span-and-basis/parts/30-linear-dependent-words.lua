-- LinearDependentWords: v and w, then v, w and u, are "linearly dependent".
-- The video lays the words at half size in the upper left quarter, over
-- v and w on one line (a 2D ShowVaryingLinearCombinations), then over the
-- 3D footage of u on the sheet of v and w.
--
-- Adapted from 3Blue1Brown's "Linear combinations, span, and basis vectors"
-- (_2016/eola/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local span3d = require 'parts.span3d'
local lincomb = require 'parts.lincomb'

--- Waits until `t0 + duration` (the section's length in the video).
local function wait_until(scene, t0, duration)
  scene:wait(math.max(0, t0 + duration - scene.time))
end

return function(scene)
  scene:section('Linearly dependent', { source = 498 })
  local t0 = scene.time
  span3d.cut_to_words(scene)
  local words1 = m.TexText('$' .. C.v .. '$', ' and', ' $' .. C.w .. '$', ' are', ' “Linearly dependent”')
  words1[1]:set_color(C.V_COLOR)
  words1[3]:set_color(C.W_COLOR)
  words1[5]:set_color(m.YELLOW)
  local words2 = m.TexText('$' .. C.v .. '$,', ' $' .. C.w .. '$', ' and', ' $' .. C.u .. '$', ' are',
    ' “Linearly dependent”')
  words2[1]:set_color(C.V_COLOR)
  words2[2]:set_color(C.W_COLOR)
  words2[4]:set_color(C.U_COLOR)
  words2[6]:set_color(m.YELLOW)
  for _, words in ipairs({ words1, words2 }) do words:set_width(m.FRAME_WIDTH - 1) end
  local box = C.into_quarter(m.VGroup(words1, words2))

  lincomb.construct(scene, {
    vector1 = { 1, 2 }, vector2 = { 0.5, 1 },
    scalar_pairs = { { 1.19, 0.6 }, { -1, -1.5 }, { -0.89, 1.31 } },
    start_with_non_sum_scaling = false,
    finish_with_standard_basis_comparison = false,
    instant_setup = true, hide_sum = true, pair_wait = 0.3,
  })
  scene:add(box)
  scene:play(m.Write(words1))
  wait_until(scene, t0, 12)

  scene:section('One is a combination of the others', { source = 510 })
  t0 = scene.time
  -- u = a v + b w on the sheet of v and w, tip to tail.
  local st = span3d.setup(scene)
  scene:add(span3d.sheet(span3d.V, span3d.W))
  local v = span3d.place(st, span3d.V, C.V_COLOR)
  local w = span3d.place(st, span3d.W, C.W_COLOR)
  span3d.place(st, span3d.U_ON, C.U_COLOR)
  scene:add(box, words1)
  scene:begin_ambient_camera_rotation(0.1)
  scene:play(m.Transform(words1, words2))
  -- u = 0.6 v - 0.7 w: the scaled v, then the scaled w from its tip.
  local a_v = span3d.V * 0.6
  scene:play(
    m.Transform(v, m.Vector(a_v, { color = C.V_COLOR })),
    m.Transform(w, m.Arrow(a_v, span3d.U_ON, { buff = 0, color = C.W_COLOR })),
    { run_time = 2 }
  )
  scene.dependent_overlay = { box, words1 }
  wait_until(scene, t0, 10)
end
