-- DiscreteSetup (_2019/diffyq/part2/heat_equation.py) up to the rewritten
-- right-hand side; the rest is part 29. See parts/discrete.lua.
--
-- Adapted from 3Blue1Brown's "But what is a partial differential
-- equation? | DE2" (github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local C = require 'parts.common'
local D = require 'parts.discrete'

return function(scene)
  C.start(scene, 'A discrete version', 481)
  local st = D.new(scene)
  D.current = st
  D.discretize(st)
  scene:section('Time passes in steps', { source = 489 })
  D.let_time_pass(st)
  scene:section('Points and neighbours', { source = 497 })
  D.show_neighbor_rule(st)
  scene:section('Three points', { source = 509 })
  D.focus_on_three_points(st)
  scene:section('The rate of T2', { source = 542 })
  D.show_derivative(st)
  scene:section('Differences', { source = 556 })
  D.show_difference_formula(st)
end
