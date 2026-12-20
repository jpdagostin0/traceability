-- ThreeDDotVectorWithKHat with ZEqualsVDotK over it: in 3D the z
-- coordinate is the input's dot product with k-hat.
--
-- Adapted from 3Blue1Brown's "Cramer's rule, explained geometrically"
-- (_2018/cramer.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local View = require 'parts.space'

return function(scene)
  scene:section('z as a dot product', { source = 410 })
  scene:clear()
  local view = View.new(scene, { center = { 2.2, -0.8, 0 }, scale = 1.25 })
  view:turn(2)
  view:turn(2, view:set(view.proj, 1))

  local xyz = m.Matrix({ 'x', 'y', 'z' })
  xyz.elements:set_color_by_gradient(C.X_COLOR, C.Y_COLOR, C.Z_COLOR)
  local k_hat = m.IntegerMatrix({ 0, 0, 1 })
  k_hat.elements:set_color(m.BLUE)
  local equation = m.VGroup(m.Tex('z'), m.Tex('='), xyz, m.Tex('\\cdot'), k_hat)
  equation:arrange(m.RIGHT, m.MED_SMALL_BUFF)
  equation:scale(0.8)
  equation:to_edge(m.LEFT)
  equation:shift(m.UP * 1.5)
  equation:add_background_rectangle()
  view:turn(2, m.Write(equation))
  view:turn(6)
  scene:play(m.FadeOut(equation))
end
