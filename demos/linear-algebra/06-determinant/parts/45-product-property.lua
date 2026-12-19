-- ProductProperty: det(M1 M2) = det(M1) det(M2): explain it in one sentence.
--
-- Adapted from 3Blue1Brown's "The determinant" (_2016/eola/chapter5.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('det(M1 M2) = det(M1) det(M2)', { source = 560 })
  scene:clear()
  local lhs = m.Tex('\\text{det}(', 'M_1', 'M_2', ')')
  local det, m1, m2, rp = lhs[1], lhs[2], lhs[3], lhs[4]
  m1:set_color(m.TEAL)
  m2:set_color(m.PINK)
  local rhs = m.Tex('=\\text{det}(', 'M_1', ')\\text{det}(', 'M_2', ')')
  rhs[2]:set_color(m.TEAL)
  rhs[4]:set_color(m.PINK)
  rhs:next_to(lhs, m.RIGHT)
  local formula = m.VGroup(lhs, rhs)
  formula:center()
  local title = m.TexText('Explain in one sentence', { color = m.YELLOW })
  title:next_to(formula, m.UP, 0.5)

  scene:play(m.Write(m1))
  scene:play(m.Write(m2))
  scene:wait()
  scene:play(m.Write(det), m.Write(rp))
  scene:play(m.Write(rhs))
  scene:wait(2)
  scene:play(m.Write(title))
  scene:wait(2)
end
