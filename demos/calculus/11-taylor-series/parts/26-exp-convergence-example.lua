-- ExpConvergenceExample: e^1 = 1 + 1 + 1/2! + 1/3! + ..., the partial
-- sums approaching e.
--
-- Adapted from 3Blue1Brown's "Taylor series" (_2017/eoc/chapter10.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local S = require 'parts.series'

return function(scene)
  scene:section('The series for e', { source = 1103 })
  scene:clear()
  local x_group = S.get_series('x')
  x_group:to_edge(m.UP)
  local one_group = S.get_series('1')
  local sums, total, fact = {}, 0, 1
  for n = 0, 10 do
    if n > 0 then fact = fact * n end
    total = total + 1 / fact
    sums[n + 1] = total
  end
  local braces = S.get_partial_sum_braces(one_group[2], #sums, sums)
  local brace = braces[2]
  local e_to_1 = one_group[1]
  local new_lhs = m.Tex('e^1', '=')
  new_lhs:move_to(e_to_1, m.RIGHT)
  scene:add(x_group)
  scene:wait()
  scene:play(m.ReplacementTransform(x_group:copy(), one_group))
  scene:play(m.FadeIn(brace))
  scene:wait()
  for i = 3, #braces do
    scene:play(m.Transform(brace, braces[i]))
    scene:wait()
  end
  scene:wait()
  scene:play(m.Transform(e_to_1, new_lhs))
  scene:wait(2)
end
