-- DiscreteSetup (_2019/diffyq/part2/heat_equation.py) after the cutaway:
-- Delta T1 and Delta T2, a gut check, the second difference. See
-- parts/discrete.lua.
--
-- Adapted from 3Blue1Brown's "But what is a partial differential
-- equation? | DE2" (github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local D = require 'parts.discrete'

return function(scene)
  scene:section('Difference of differences', { source = 601 })
  local st = D.current
  D.show_deltas(st)
  scene:section('A gut check', { source = 617 })
  D.gut_check(st)
  scene:section('Second difference', { source = 654 })
  D.write_second_difference(st)
  scene:section('The final expression', { source = 682 })
  D.emphasize_final_expression(st)
end
