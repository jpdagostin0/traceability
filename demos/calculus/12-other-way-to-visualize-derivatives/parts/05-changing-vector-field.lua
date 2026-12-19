-- ChangingVectorFieldWrapper with ChangingVectorField: a vector field that
-- changes over time, (x, y, t) -> (x', y'), inside the wrapper's frame.
--
-- Adapted from 3Blue1Brown's "The other way to visualize derivatives"
-- (_2018/alt_calc.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('A changing vector field', { source = 55.5 })
  scene:clear()
  local title = m.TexText("$(x, y, t) \\rightarrow (x', y')$")
  title:to_edge(m.UP)
  local rect = m.ScreenRectangle({ height = 6 })
  rect:next_to(title, m.DOWN)
  local c = rect:get_center()
  local k = 0.75
  local time = m.ValueTracker(0)
  local function func(x, y, t)
    return math.sin(t + 0.5 * x + y), math.cos(t + 0.2 * x * y + 0.7)
  end
  -- update_vectors, in the frame's coordinates (the full frame shrunk by k).
  local field = m.always_redraw(function()
    local t = time:get_value()
    local g = m.VGroup()
    for x = -7, 7, 0.75 do
      for y = -3.75, 3.75, 0.75 do
        local u, v = func(x, y, t)
        local n = math.sqrt(u * u + v * v)
        if n > 1e-6 then
          local start = m.vec(c[1] + k * x, c[2] + k * y, 0)
          local color = m.interpolate_color(m.BLUE, m.RED, n / math.sqrt(8))
          g:add(m.Arrow(start, start + m.vec(0.5 * u, 0.5 * v, 0) * k, { buff = 0, color = color,
            stroke_width = 3, max_tip_length_to_length_ratio = 0.35 }))
        end
      end
    end
    return g
  end)
  local plane = m.NumberPlane({ x_range = { -7, 7, 1 }, y_range = { -4, 4, 1 } })
  plane:set_stroke(nil, 1)
  plane:scale(k, { about_point = m.ORIGIN }):shift(c)
  scene:add(plane, field, title)
  scene:play(m.Create(rect), m.ChangeValue(time, 1, { run_time = 1, rate_func = m.linear }))
  scene:play(m.ChangeValue(time, 4, { run_time = 3, rate_func = m.linear }))
end
