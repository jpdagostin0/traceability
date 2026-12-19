-- ZoomInOnXSquared10000xZero: zoomed 10000x near 0, it looks like
-- multiplying by 0: the derivative is 0.
--
-- Adapted from 3Blue1Brown's "The other way to visualize derivatives"
-- (_2018/alt_calc.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Zoomed 10000x: scale by 0', { source = 280 })
  require('parts.near-zero')(scene, { zoom_factor = 0.0001, places = 4, scale_by_term = '0', final_wait = 0 })
  local _ = m
end
