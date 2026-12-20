-- TalkThrough1DHeatGraph (_2019/diffyq/part2/heat_equation.py): the steps
-- in parts/talk_through.lua, each at its moment in the video.
--
-- Adapted from 3Blue1Brown's "But what is a partial differential
-- equation? | DE2" (github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local C = require 'parts.common'
local T = require 'parts.talk_through'

return function(scene)
  C.start(scene, 'Temperature along a rod', 209, true)
  local st = T.setup(scene)
  T.emphasize_graph(st)
  scene:section('The rod', { source = 220 })
  T.emphasize_rod(st)
  scene:section('Points labelled by x', { source = 223 })
  T.show_x_axis(st)
  scene:section('T(x, t)', { source = 238 })
  T.show_changes_over_time(st)
  scene:section('Time gets an axis', { source = 245 })
  T.show_surface(st)
end
