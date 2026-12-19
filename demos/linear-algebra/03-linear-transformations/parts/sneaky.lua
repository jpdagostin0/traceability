-- SneakyNonlinearTransformation's map: each coordinate squeezed by manim's
-- smooth curve, which keeps horizontal and vertical lines straight.
--
-- Adapted from 3Blue1Brown's "Linear transformations and matrices"
-- (_2016/eola/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local function squeeze(v, radius)
  local t = math.min(1, math.abs(v) / radius)
  local sign = v < 0 and -1 or (v > 0 and 1 or 0)
  return sign * radius * m.smooth(t)
end

return function(p)
  return m.vec(squeeze(p[1], m.FRAME_X_RADIUS), squeeze(p[2], m.FRAME_Y_RADIUS), 0)
end
