-- FactorialTerms: eight derivatives of c8 x^8 leave 1*2*...*8 c8 = 8! c8,
-- so c8 is the desired derivative divided by 8!.
--
-- Adapted from 3Blue1Brown's "Taylor series" (_2017/eoc/chapter10.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.cubic'

return function(scene)
  scene:section('Factorials', { source = 510 })
  scene:clear()
  local lhs_list = {}
  for i = 0, 8 do
    local s = i > 1 and ('^' .. i) or ''
    local lhs = m.Tex('{d' .. s, '\\over', 'dx' .. s .. '}', '(', 'c_8', 'x^8', ')=')
    lhs[5]:set_color(m.YELLOW)
    lhs:next_to(m.ORIGIN, m.LEFT)
    lhs_list[#lhs_list + 1] = lhs
  end
  lhs_list[1]:set_fill(nil, 0)
  scene:add(lhs_list[1])
  local added_anims = {}
  for i = 1, 8 do
    added_anims[i] = m.ReplacementTransform(lhs_list[i], lhs_list[i + 1],
      { rate_func = m.squish_rate_func(m.smooth, 0, 0.5) })
  end
  local term = m.Tex('c_8', 'x', '^8')
  term:next_to(lhs_list[9][7], m.RIGHT)
  term[1]:set_color(m.YELLOW)
  scene:add(term)
  scene:wait()
  local result = C.take_derivatives_of_monomial(scene, 'c_8', m.YELLOW, { term[1], term[2], term[3] }, 8, added_anims)
  local factorial_term = m.VGroup()
  for i = 1, result:len() - 1 do factorial_term:add(result[i]) end
  local brace = m.Brace(factorial_term, m.DOWN)
  local eight_factorial = brace:get_tex('8!')
  local words = m.TexText('Set', ' $c_8$', ' $ = \\frac{\\text{Desired derivative value}}{8!}$')
  words[2]:set_color(m.YELLOW)
  words:shift(2 * m.UP)
  scene:play(m.GrowFromCenter(brace), m.Write(eight_factorial))
  scene:play(m.ReplacementTransform(result.coef:copy(), words[2]), m.Write(m.VGroup(words[1], words[3])))
  scene:wait(2)
end
