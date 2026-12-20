-- ProjectionFunctionSymbol: P(v) is the number v lands on, and P is linear.
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('The outputs are numbers', { source = 491 })
  scene:clear()
  local v_tex = C.vec('v')
  local equation = C.row({ 'P(', v_tex, ')=', '\\text{number }', v_tex, '\\text{ lands on}' })
  equation[2]:set_color(m.YELLOW)
  equation[5]:set_color(m.YELLOW)
  equation:shift(2 * m.UP)
  local words = m.TexText('This projection function is', 'linear', { arg_separator = ' ' })
  words:set_color_by_tex('linear', m.BLUE)
  local arrow = m.Arrow(words:get_top(), equation:get_corner(m.DL) + m.RIGHT * 0.4, { color = m.BLUE })
  scene:add(equation[1], equation[2], equation[3])
  scene:play(m.Write(m.VGroup(equation[4], equation[5], equation[6])))
  scene:wait()
  scene:play(m.Write(words), m.ShowCreation(arrow))
  scene:wait()
end
