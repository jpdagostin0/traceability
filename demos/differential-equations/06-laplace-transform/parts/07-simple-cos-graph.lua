-- SimpleCosGraph: cos(t) drawn as time passes, its value a dot on the y axis.
--
-- Adapted from 3Blue1Brown's "But what is a Laplace Transform?" (_2025/laplace/main_equations.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local L = require 'parts.laplace'

return function(scene)
  scene:section('A friendly example: cos t', { source = 155 })
  scene:clear()
  L.flat(scene)
  local w = L.TAU / 4
  local axes = m.Axes({ x_range = { 0, 20, 1 }, y_range = { -1, 1, 1 }, x_length = 15, y_length = 2.5,
    axis_config = { include_tip = false, stroke_width = 2 } })
  axes:to_edge(m.LEFT)
  local ghost = axes:plot(function(t) return math.cos(w * t) end, { color = m.TEAL, stroke_width = 3, samples = 200 })
  ghost:set_stroke(nil, nil, 0.5)
  local clock = m.ValueTracker(0)
  local shown = m.always_redraw(function()
    local t1 = math.max(0.01, clock:get_value())
    return axes:plot(function(t) return math.cos(w * t) end,
      { x_range = { 0, t1 }, color = m.TEAL, stroke_width = 3, samples = 100 })
  end)
  local dot = m.always_redraw(function()
    local t = clock:get_value()
    local p = axes:c2p(0, math.cos(w * t))
    return m.VGroup(m.Dot(p, { radius = 0.08, color = m.YELLOW }),
      m.Line(p, axes:c2p(t, math.cos(w * t)), { stroke_width = 1 }))
  end)
  local label = L.tex('\\cos({t})', { font_size = 60 }):to_edge(m.UP)
  scene:add(axes, ghost, shown, dot)
  scene:play(m.FadeIn(label), m.ChangeValue(clock, 6, { rate_func = m.linear }), { run_time = 6 })
end
