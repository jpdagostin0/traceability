-- FundamentalTheorem: dA / dx = x squared, the fundamental theorem of
-- calculus.
--
-- Adapted from 3Blue1Brown's "The essence of calculus" (_2017/eoc/chapter1.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('The fundamental theorem', { source = 920 })
  scene:clear()
  local words = m.TexText('Fundamental theorem of calculus'):to_edge(m.UP)
  local arrow = m.DoubleArrow(m.LEFT, m.RIGHT):shift(m.RIGHT * 2)
  local deriv = m.Tex('{dA', '\\over \\,', 'dx}', '=', 'x^2')
  deriv:set_color_by_tex('dA', m.GREEN)
  deriv:next_to(arrow, m.RIGHT)
  scene:play(m.Create(arrow))
  scene:wait()
  scene:play(m.Write(deriv))
  scene:wait()
  scene:play(m.Write(words))
  scene:wait()
end
