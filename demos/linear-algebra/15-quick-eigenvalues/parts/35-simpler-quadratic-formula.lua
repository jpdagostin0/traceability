-- SimplerQuadraticFormula: m +- sqrt(m^2 - p) takes less to remember than
-- the quadratic formula.
--
-- Adapted from 3Blue1Brown's "A quick trick for computing eigenvalues"
-- (_2021/quick_eigen.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'Less to remember than the quadratic formula', 685)
  local form1 = m.Tex(C.M .. ' \\pm \\sqrt{\\,' .. C.M .. '^2 - ' .. C.P .. '}', { font_size = 72 })
  local words = m.TexText('takes less to\\\\ remember than')
  local a, b, c = C.tc(m.MAROON_A, 'a'), C.tc(m.MAROON_B, 'b'), C.tc(m.MAROON_C, 'c')
  local form2 = m.Tex('\\frac{-' .. b .. ' \\pm \\sqrt{\\,' .. b .. '^2 - 4' .. a .. c .. '}}{2' .. a .. '}',
    { font_size = 72, display = true })
  local group = m.VGroup(form1, words, form2)
  group:arrange(m.DOWN, 1.5)
  scene:add(form1)
  scene:play(m.Write(words, { run_time = 1 }))
  scene:play(m.FadeIn(form2, { shift = m.DOWN }))
  scene:wait()
end
