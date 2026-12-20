-- ThreeDShowParallelogramAndCrossProductVector: the true cross product takes
-- two vectors in space; they still span a parallelogram (an empty class in
-- the source; drawn in 3D here, see parts/three-d.lua).
--
-- Adapted from 3Blue1Brown's "Cross products" (_2016/eola/chapter8.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local T = require 'parts.three-d'

local V_TEX, W_TEX = C.vect_tex('v', 'w')

return function(scene)
  scene:section('Two vectors in space', { source = 312 })
  T.space(scene)
  -- w scaled so the parallelogram's area is 2.5, as in the narration.
  local v = { 1.5, -0.6, 0.4 }
  local w0 = { 0.4, 1.4, 0.5 }
  local c0 = T.cross(v, w0)
  local k = 2.5 / m.norm(m.vec(c0[1], c0[2], c0[3]))
  local w = { w0[1] * k, w0[2] * k, w0[3] * k }
  local v_arrow, v_label = T.vector(v, C.V_COLOR, V_TEX)
  local w_arrow, w_label = T.vector(w, C.W_COLOR, W_TEX)
  local parallelogram = C.parallelogram(v, w, { color = m.BLUE, opacity = 0.45 })
  scene:begin_ambient_camera_rotation(0.06)
  scene:play(m.GrowArrow(v_arrow), m.FadeIn(v_label))
  scene:play(m.GrowArrow(w_arrow), m.FadeIn(w_label))
  scene:add(parallelogram, v_arrow, w_arrow)
  scene:play(m.DrawBorderThenFill(parallelogram, { run_time = 2 }))
  C.ctx.v, C.ctx.w = v, w
  C.ctx.parallelogram = parallelogram
end
