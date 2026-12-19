-- HigherTermsDontMessUpLowerTerms: adding c4 x^4 leaves the earlier
-- coefficients alone, since its second derivative at 0 vanishes.
--
-- Adapted from 3Blue1Brown's "Taylor series" (_2017/eoc/chapter10.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.cubic'

--- An arrow from `a` to `b` bending along an arc of `angle` radians.
local function arc_arrow(a, b, angle, color)
  local mid, d = (a + b) / 2, b - a
  local len = math.sqrt(d[1] * d[1] + d[2] * d[2])
  local n = m.vec(-d[2], d[1], 0) / len
  local r = len / 2 / math.sin(angle / 2)
  local center = mid - n * (r * math.cos(angle / 2))
  local a0 = math.atan2(a[2] - center[2], a[1] - center[1])
  local curve = m.ParametricCurve(function(t)
    local th = a0 + angle * t
    return { center[1] + r * math.cos(th), center[2] + r * math.sin(th), 0 }
  end, { t_range = { 0, 1 }, color = color, stroke_width = 4 })
  return curve:add_tip()
end

return function(scene)
  scene:section('Higher terms leave lower ones alone', { source = 549 })
  scene:clear()
  local colors = { C.new().colors[1], C.new().colors[3], C.new().colors[5] }
  local c2_tex = '\\left(-\\tfrac{1}{2}\\right)'
  local polynomial = m.Tex('P(x) = ', '1', '+', c2_tex, 'x^2', '+', 'c_4', 'x^4')
  polynomial:shift(2 * m.LEFT + m.UP)
  local c0, c2, c4 = polynomial[2], polynomial[4], polynomial[7]
  c0:set_color(colors[1])
  c2:set_color(colors[2])
  c4:set_color(colors[3])
  local arrows = m.VGroup(arc_arrow(c4:get_top(), c2:get_top(), 0.9 * math.pi, c2:get_color()),
    arc_arrow(c4:get_top(), c0:get_top(), math.pi, c0:get_color()))
  local no_affect_words = m.TexText("Doesn't affect \\\\ previous terms")
  no_affect_words:next_to(arrows, m.RIGHT)
  no_affect_words:shift(m.MED_SMALL_BUFF * (m.UP + m.LEFT))
  for i = 1, 6 do scene:add(polynomial[i]) end
  scene:wait()
  scene:play(m.Write(m.VGroup(polynomial[7], polynomial[8])))
  scene:play(m.Write(no_affect_words), m.Create(arrows), { run_time = 3 })
  scene:wait(2)
  scene:section('The second derivative at 0', { source = 560 })
  local second_deriv = m.Tex('{d^2 P \\over dx^2}(', '0', ')', '=', '2', c2_tex, '+', '3 \\cdot 4', 'c_4', '(', '0', ')', '^2')
  second_deriv[6]:set_color(colors[2])
  second_deriv[9]:set_color(colors[3])
  second_deriv[2]:set_color(m.YELLOW)
  second_deriv[11]:set_color(m.YELLOW)
  second_deriv:next_to(polynomial, m.DOWN, m.MED_LARGE_BUFF, m.LEFT)
  local higher_terms = m.VGroup()
  for i = 8, 13 do higher_terms:add(second_deriv[i]) end
  local brace = m.Brace(higher_terms, m.DOWN)
  local equals_zero = brace:get_tex('=0')
  local target = second_deriv:copy()
  second_deriv:move_to(polynomial, m.LEFT)
  second_deriv:set_fill(nil, 0)
  scene:play(m.Transform(second_deriv, target))
  scene:wait()
  scene:play(m.GrowFromCenter(brace))
  scene:wait()
  scene:play(m.Write(equals_zero))
  scene:wait(3)
end
