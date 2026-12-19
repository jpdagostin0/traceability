-- FlipSpaceOver: the plane as a sheet of paper turned over, front to back.
--
-- Adapted from 3Blue1Brown's "The determinant" (_2016/eola/chapter5.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Turning the sheet over', { source = 243 })
  scene:clear()
  local function smooth_half(offset)
    return function(t) return m.smooth((t + offset) / 2) end
  end
  local plane1 = m.NumberPlane({ x_range = { -8, 8, 1 }, y_range = { -8, 8, 1 } })
  local plane2 = m.NumberPlane({
    x_range = { -8, 8, 1 }, y_range = { -8, 8, 1 },
    background_line_style = { stroke_color = m.RED_D },
  })
  for _, entry in ipairs({ { 'Front', plane1 }, { 'Back', plane2 } }) do
    local text = m.TexText(entry[1])
    text:scale(2)
    text:next_to(m.ORIGIN, m.RIGHT):to_edge(m.UP)
    text:add_background_rectangle()
    if entry[1] == 'Back' then text:rotate(math.pi, { axis = m.UP }) end
    entry[2]:add(text)
  end
  scene:play(m.Create(plane1, { lag_ratio = 0.5, run_time = 1 }))
  scene:wait()
  scene:play(m.Rotate(plane1, math.pi, { axis = m.UP, about_point = m.ORIGIN, rate_func = smooth_half(0), run_time = 1.5 }))
  scene:remove(plane1)
  plane2:rotate(math.pi, { axis = m.UP, about_point = m.ORIGIN })
  scene:play(m.Rotate(plane2, math.pi, { axis = m.UP, about_point = m.ORIGIN, rate_func = smooth_half(1), run_time = 1.5 }))
  scene:wait()
end
