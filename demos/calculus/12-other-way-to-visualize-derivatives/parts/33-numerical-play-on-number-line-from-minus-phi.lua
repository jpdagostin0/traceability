-- NumericalPlayOnNumberLineFromMinusPhi: even a seed right by -1/phi
-- drifts away from it and over to phi.
--
-- Adapted from 3Blue1Brown's "The other way to visualize derivatives"
-- (_2018/alt_calc.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section("Even next to phi's little brother", { source = 513 })
  -- 16 of the scene's 25 hops: the dot has reached phi by then.
  require('parts.numerical-play')(scene, { starting_value = -0.61803, n_jumps = 16, label_phi_bro = true,
    number_line_config = { x_min = -3, x_max = 3, unit_size = 2, tick_frequency = 0.25 } })
  local _ = m
end
