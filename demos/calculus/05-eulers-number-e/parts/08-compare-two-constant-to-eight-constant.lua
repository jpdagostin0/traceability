-- CompareTwoConstantToEightConstant: the constant for 8^t is three times
-- the one for 2^t. Why?
--
-- Adapted from 3Blue1Brown's "What's so special about Euler's number e?"
-- (_2017/eoc/chapter5.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local function get_derivative_expression(base)
  local b = tostring(base)
  local const_str = string.format('%.4f\\dots', math.log(base))
  local result = m.Tex('{d(', b, '^t', ')', '\\over', 'dt}', '=', b, '^t', '(', const_str, ')')
  result:set_color_by_tex('t', m.YELLOW)
  result:set_color_by_tex('dt', m.GREEN)
  result:set_color_by_tex(const_str, m.BLUE)
  return result
end

return function(scene)
  scene:section('Eight is three times two', { source = 432 })
  scene:clear()
  local creature = m.Randolph({ height = 2.2, flip = true })
  creature:to_edge(m.DOWN):shift(m.RIGHT * 3)
  scene:add(creature)
  local two_deriv, eight_deriv = get_derivative_expression(2), get_derivative_expression(8)
  local derivs = m.VGroup(two_deriv, eight_deriv)
  derivs:arrange(m.DOWN, 1.5, { aligned_edge = m.LEFT })
  derivs:to_edge(m.LEFT, m.LARGE_BUFF):shift(m.UP)
  local arrow = m.Arrow(two_deriv[11]:get_bottom(), eight_deriv[11]:get_top(), { color = m.YELLOW })
  local times_three = m.Tex('\\times 3')
  times_three:next_to(arrow, m.RIGHT)
  local why = m.TexText('Why?')
  why:next_to(creature, m.UP, m.MED_LARGE_BUFF)

  scene:add(eight_deriv)
  scene:wait()
  scene:play(m.ReplacementTransform(eight_deriv:copy(), two_deriv))
  scene:wait()
  scene:play(m.Create(arrow))
  scene:play(m.Write(times_three), creature:animate():change_mode('thinking'))
  scene:wait(3)
  scene:play(m.Write(why), creature:animate():change('confused', derivs))
  scene:wait()
  for _, deriv in ipairs(derivs.submobjects) do
    for _, index in ipairs({ 8, 11 }) do scene:play(m.Indicate(deriv[index])) end
    scene:wait()
  end
  scene:wait(2)
end
