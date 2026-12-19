-- ZoomInOnXSquaredNearZero: zoomed 10x near 0, x^2 does not look like a
-- constant stretch or squish; every output lands on the positive side.
--
-- Adapted from 3Blue1Brown's "The other way to visualize derivatives"
-- (_2018/alt_calc.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Near 0, zoomed 10x', { source = 250 })
  require('parts.near-zero')(scene, { zoom_factor = 0.1 })
  local _ = m
end
