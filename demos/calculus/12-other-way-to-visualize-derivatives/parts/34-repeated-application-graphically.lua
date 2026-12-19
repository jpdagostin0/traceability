-- RepeatedApplicationGraphically: the cobweb from 1 on the graph of
-- 1 + 1/x: up to the graph, across to y = x, and again.
--
-- Adapted from 3Blue1Brown's "The other way to visualize derivatives"
-- (_2018/alt_calc.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('The cobweb on the graph', { source = 543 })
  require('parts.spider-web')(scene, { starting_value = 1, n_jumps = 5, n_times_to_show_identity_property = 2 })
  local _ = m
end
