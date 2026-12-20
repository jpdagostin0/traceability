-- ContrastXChangesToTChanges (_2019/diffyq/part2/heat_equation.py), see
-- parts/contrast.lua: it starts from the end of TalkThrough1DHeatGraph.
--
-- Adapted from 3Blue1Brown's "But what is a partial differential
-- equation? | DE2" (github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local C = require 'parts.common'
local T = require 'parts.contrast'

return function(scene)
  C.start(scene, 'Two inputs, two rates of change', 297, true)
  local st = T.catchup_contrast(scene)
  T.emphasize_dimensions_of_input_space(st)
  T.reset_time_to_zero(st)
  scene:section('Changes with x', { source = 314 })
  T.show_changes_with_x(st)
  scene:section('Changes with t', { source = 334 })
  T.show_changes_with_t(st, 4)
end
