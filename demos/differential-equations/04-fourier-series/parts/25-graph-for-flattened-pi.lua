-- GraphForFlattenedPi (_2019/diffyq/part4/complex_functions.py).
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series?" (DE4,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- The flattened pi's real output graphed against t, as usual.
local m = require 'manim'
local IO = require 'parts.io'

return function(scene)
  scene:section('The usual graph of it', { source = 671 })
  scene:clear()
  local bg = m.FullScreenRectangle():set_fill(m.GREY_E, 1):set_stroke(nil, 0):scale(3)
  scene:add(bg)
  local f = IO.path_function(IO.pi_path())
  local axes = m.Axes({ x_range = { 0, 1, 0.1 }, y_range = { -1.5, 1.5, 0.5 }, x_length = m.FRAME_WIDTH - 1,
    y_length = m.FRAME_HEIGHT - 1, axis_config = { include_tip = false, stroke_width = 2 } })
  axes:center()
  axes.x_axis:add_numbers({ 0.5, 1 }, { font_size = 24 })
  axes.y_axis:add_numbers({ -1, 1 }, { font_size = 24, direction = m.LEFT })
  scene:add(axes)
  local progress = m.ValueTracker(0)
  local graph = m.always_redraw(function()
    local a = progress:get_value()
    local n = math.max(1, math.floor(a * 300))
    local pts = {}
    for i = 0, n do
      local t = a * i / n
      pts[#pts + 1] = axes:c2p(t, f(t)[1] / 2)
    end
    local g = m.VGroup(m.VMobject(pts, { color = m.PINK, stroke_width = 3 }))
    local last = pts[#pts]
    g:add(m.Line(axes:c2p(a, 0), last, { stroke_width = 1 }))
    return g
  end)
  scene:add(graph)
  scene:play(m.ChangeValue(progress, 1, { rate_func = function(t) return m.smooth(t) * 0.5 + t * 0.5 end }),
    { run_time = 8 })
end
