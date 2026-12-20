-- TimeDependentVectorField: a field that changes over time, like wind
-- coming in gusts.
--
-- Change: the original is an externally animated clip (no manim source);
-- this is a stand-in drawn the same way as the other fields here: arrows
-- of a field whose strength and direction drift with time.
--
-- Adapted from 3Blue1Brown's "Divergence and curl" (_2018/div_curl.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local D = require 'parts.div_curl'

local function func(x, y, t)
  local gust = 1 + 0.8 * math.sin(1.3 * t + 0.4 * x)
  return gust * (1 + 0.3 * math.sin(0.5 * y + t)), 0.6 * math.sin(0.6 * x + 0.8 * y - 1.1 * t)
end

return function(scene)
  scene:section('Fields that change over time', { source = 46 })
  scene:clear()
  local time = m.ValueTracker(0)
  local field = m.always_redraw(function()
    local t = time:get_value()
    return m.VectorField(function(p)
      local u, v = func(p[1], p[2], t)
      return m.vec(u, v, 0)
    end, { delta_x = 0.5, delta_y = 0.5 })
  end)
  scene:add(field)
  scene:play(m.ChangeValue(time, 15, { run_time = 15, rate_func = m.linear }))
end
