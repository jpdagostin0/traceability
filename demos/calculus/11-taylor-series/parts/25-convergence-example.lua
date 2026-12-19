-- ConvergenceExample: 1/3 + 1/9 + 1/27 + ... "converges" to 1/2.
--
-- Adapted from 3Blue1Brown's "Taylor series" (_2017/eoc/chapter10.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local S = require 'parts.series'

return function(scene)
  scene:section('A series that converges', { source = 1077 })
  scene:clear()
  local max_shown_power, max_computed_power = 6, 13
  local parts = {}
  for n = 1, max_shown_power - 1 do
    parts[#parts + 1] = string.format('\\frac{1}{%d}', 3 ^ n)
    parts[#parts + 1] = '+'
  end
  parts[#parts + 1] = '\\cdots'
  local series = m.Tex(unpack(parts))
  local sums, total = {}, 0
  for n = 1, max_computed_power - 1 do
    total = total + 3 ^ -n
    sums[n] = total
  end
  local braces = S.get_partial_sum_braces(series, #sums, sums)
  local convergence_words = m.TexText("``Converges'' to $\\frac{1}{2}$")
  convergence_words:next_to(series, m.UP, m.LARGE_BUFF)
  convergence_words:set_color(m.YELLOW)
  local rhs = m.Tex('= \\frac{1}{2}')
  rhs:next_to(series, m.RIGHT)
  rhs:set_color(m.BLUE)
  local brace = braces[1]
  scene:add(series, brace)
  for i = 2, #braces do
    scene:play(m.Transform(brace, braces[i]))
    if i == 6 then scene:play(m.FadeIn(convergence_words)) else scene:wait() end
  end
  scene:play(m.FadeOut(brace), m.Write(rhs))
  scene:wait(2)
end
