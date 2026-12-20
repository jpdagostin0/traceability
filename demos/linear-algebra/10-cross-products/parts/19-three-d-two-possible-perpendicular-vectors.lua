-- ThreeDTwoPossiblePerpendicularVectors: two vectors of length 2.5 are
-- perpendicular to the parallelogram (an empty class in the source; drawn in
-- 3D here).
--
-- Adapted from 3Blue1Brown's "Cross products" (_2016/eola/chapter8.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local T = require 'parts.three-d'

return function(scene)
  scene:section('Which way?', { source = 342 })
  local c = C.ctx.p
  local down, down_label = T.vector({ -c[1], -c[2], -c[3] }, C.P_COLOR, '?')
  local up_question = m.Tex('?', { color = C.P_COLOR, font_size = 40 }):move_to(C.ctx.p_label)
  scene:play(m.FadeOut(C.ctx.hud), m.Transform(C.ctx.p_label, up_question))
  scene:play(m.GrowArrow(down, { run_time = 1.5 }), m.FadeIn(down_label))
  scene:wait(2)
  scene:play(m.Indicate(down), m.Indicate(C.ctx.p_arrow))
  scene:wait()
end
