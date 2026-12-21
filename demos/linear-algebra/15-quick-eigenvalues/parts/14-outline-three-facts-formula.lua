-- OutlineThreeFacts, last part: fact 3 written in, lambda_1, lambda_2 =
-- m +- sqrt(m^2 - p).
--
-- Adapted from 3Blue1Brown's "A quick trick for computing eigenvalues"
-- (_2021/quick_eigen.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene, ctx)
  C.start(scene, 'Fact 3: m plus or minus the root of m squared minus p', 257)
  local o = ctx.otf
  C.resume(scene, o.saved)
  local ex_rect = m.SurroundingRectangle(o.ex, { buff = 0.35, color = m.GREY_A, fill_color = 0x1a1a1a,
    fill_opacity = 1 })
  local ex_group = m.VGroup(ex_rect, o.ex)
  ex_group:generate_target()
  ex_group.target:set_height(1.5)
  ex_group.target:to_corner(m.DR)
  ex_rect:set_opacity(0)
  scene:add(ex_rect)
  scene:remove(o.ex)
  scene:add(o.ex)
  -- The video composites MeanProductExample's number line and equations
  -- (top) over the outline's black cover; the outline shows in parts/15.
  scene:add(unpack(ctx.mpe_top))
  scene:play(m.FadeOut(o.randy), m.MoveToTarget(ex_group))
  scene:play(m.FadeIn(o.form_lhs, { shift = 0.25 * m.UP }), m.FadeOut(o.placeholder, { shift = 0.25 * m.UP }))
  scene:play(m.TransformFromCopy(m.VGroup(o.m_eq[1], o.p_eq2[1]), o.form_rhs))
  scene:play(m.ShowCreation(o.rect))
  scene:wait()
end
