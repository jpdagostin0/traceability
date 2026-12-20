-- ShowEvolvingTempGraphWithArrows (_2019/diffyq/part2/heat_equation.py): a
-- wavy temperature graph over a rod, an arrow at each of 20 points showing
-- how fast it warms or cools there, while the clock runs.
--
-- Adapted from 3Blue1Brown's "But what is a partial differential
-- equation? | DE2" (github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local H = require 'parts.heat'

return function(scene)
  C.start(scene, 'Rates of change along the rod', 61)
  local h = H.new({ kind = 'sines', alpha = 0.1 })
  h:setup_clock(false)
  scene:add(h.axes_group, h:live_graph(), h.clock, h.time_label, h:live_rod(0, 10), h:live_arrows())
  h:run_clock(scene, 9.5)
end
