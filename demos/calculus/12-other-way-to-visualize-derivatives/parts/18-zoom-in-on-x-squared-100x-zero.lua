-- ZoomInOnXSquared100xZero: zoomed 100x near 0.
--
-- Adapted from 3Blue1Brown's "The other way to visualize derivatives"
-- (_2018/alt_calc.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Zoomed 100x', { source = 263 })
  require('parts.near-zero')(scene, { zoom_factor = 0.01, final_wait = 0 })
  local _ = m
end
