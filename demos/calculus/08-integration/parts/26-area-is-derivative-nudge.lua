-- AreaIsDerivative, second stretch: a nudge dT adds a sliver ds whose
-- height is v(T), so ds is about v(T) dT, and ds/dT = v(T): the derivative
-- of the area function is the graph's function.
--
-- Adapted from 3Blue1Brown's "Integration and the fundamental theorem of
-- calculus" (_2017/eoc/chapter8.py of github.com/3b1b/videos). CC BY-NC-SA
-- 4.0, see demos/LICENSE.
local m = require 'manim'
local D = require 'parts.variable-area'
local W = require 'parts.wrapper'

return function(scene)
  scene:section('A nudge dT', { source = 614 })
  D.resume(scene)
  D.nudge_input(scene)
  scene:section('ds is about v(T) dT', { source = 639 })
  D.show_rectangle_approximation(scene)
  scene:section('A super general argument', { source = 666 })
  scene:play(m.Indicate(D.state.formula))
  scene:wait(3)
  -- The video cuts to chapter 1's general picture: dA = f(x) dx.
  local still = W.chapter1_still()
  local anims = { m.FadeIn(still) }
  for _, mob in ipairs(scene.mobjects) do anims[#anims + 1] = m.FadeOut(mob) end
  anims[#anims + 1] = { run_time = 0.5 }
  scene:play(unpack(anims))
  scene:wait(7)
end
