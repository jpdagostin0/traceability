-- NumericalPlayOnNumberLineFromOne: starting at 1, the values hop towards
-- phi (the video shows calculator footage, NumericalPlayFromOne).
--
-- Adapted from 3Blue1Brown's "The other way to visualize derivatives"
-- (_2018/alt_calc.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Any seed ends at 1.618', { source = 508 })
  -- The video moves on after a few hops (the scene makes 10).
  require('parts.numerical-play')(scene, { starting_value = 1, n_jumps = 3,
    number_line_config = { x_min = 0, x_max = 2, unit_size = 6, tick_frequency = 0.25 } })
  local _ = m
end
