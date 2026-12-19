-- EachTermControlsOneDerivative: c_n alone sets the n-th derivative of
-- P at 0.
--
-- Adapted from 3Blue1Brown's "Taylor series" (_2017/eoc/chapter10.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.cubic'

return function(scene)
  scene:section('Each coefficient controls one derivative', { source = 580 })
  scene:clear()
  local colors = C.new().colors
  local polynomial = m.Tex('P(x) = ', 'c_0', '+', 'c_1', 'x', '+', 'c_2', 'x^2', '+', 'c_3', 'x^3', '+', 'c_4', 'x^4')
  local consts = { polynomial[2], polynomial[4], polynomial[7], polynomial[10], polynomial[13] }
  local texs = { 'P', '\\frac{dP}{dx}' }
  for n = 2, 4 do texs[#texs + 1] = string.format('\\frac{d^%d P}{dx^%d}', n, n) end
  local deriv_words = m.VGroup()
  for _, tex in ipairs(texs) do
    deriv_words:add(m.TexText(string.format('Controls \\\\ $%s(0)$', tex)))
  end
  deriv_words:arrange(m.RIGHT, m.LARGE_BUFF, { aligned_edge = m.UP })
  deriv_words:set_width(m.FRAME_WIDTH - m.MED_LARGE_BUFF)
  deriv_words:to_edge(m.UP)
  local arrows = {}
  for i, const in ipairs(consts) do
    const:set_color(colors[i])
    deriv_words[i]:set_color(colors[i])
    arrows[i] = m.Arrow(const:get_top(), deriv_words[i]:get_bottom(), { color = colors[i] })
  end
  scene:add(polynomial)
  for i = 1, #consts do
    scene:play(m.Create(arrows[i]), m.FadeIn(deriv_words[i]))
    scene:wait()
  end
end
