-- TransitionToContinuousCase (_2019/diffyq/part2/heat_equation.py), see
-- parts/continuous.lua.
--
-- Adapted from 3Blue1Brown's "But what is a partial differential
-- equation? | DE2" (github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local C = require 'parts.common'
local T = require 'parts.continuous'

return function(scene)
  C.start(scene, 'The continuous case', 698)
  local st = T.new(scene)
  T.add_graph(st)
  T.show_temperature_difference(st)
  scene:section('The second derivative', { source = 742 })
  T.show_second_derivative(st)
  scene:section('Curvature', { source = 752 })
  T.show_curvature_examples(st)
  scene:section('Each point tends to its neighbours', { source = 779 })
  T.show_time_changes(st, 18.5)
end
