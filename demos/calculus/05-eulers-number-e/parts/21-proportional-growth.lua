-- A population whose growth is proportional to its size: the doubling pi
-- creatures again (the video shows the population here; this reuses
-- DoublingPopulation's grid).
--
-- Adapted from 3Blue1Brown's "What's so special about Euler's number e?"
-- (_2017/eoc/chapter5.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local P = require 'parts.population'

return function(scene)
  scene:section('Rate proportional to size', { source = 716 })
  scene:clear()
  local p = P.new()
  local equation = m.Tex('{dP', '\\over dt}', '=', 'c', 'P')
  equation:set_color_by_tex('c', m.BLUE)
  equation:to_corner(m.UL)
  p.t_expression = m.Tex('t', '=', '\\text{Time (in days)}')
  p.t_expression:to_corner(m.UR)
  p.t_expression[1]:set_color(P.time_color)
  p.time_mob = p.t_expression[3]
  scene:play(m.Write(equation), m.FadeIn(p.t_expression))
  P.reset(scene, p)
  for _ = 1, p.num_days do P.let_one_day_pass(scene, p, 2) end
  scene:wait()
end
