-- AnalyzeSineCurve, first half (_2019/diffyq/part3/temperature_graphs.py):
-- "What's so special?" about a sine curve, which settles onto the
-- temperature axes as T(x, 0) = sin(x), and a dashed line sweeps along x.
--
-- Adapted from 3Blue1Brown's "Solving the heat equation | DE3"
-- (github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local H = require 'parts.heat'
local A = require 'parts.sine-analysis'

local TAU = 2 * math.pi
local sin = math.sin

return function(scene)
  H.begin(scene, 'What is so special about sine?', 164)
  local axes = A.setup_axes()

  -- ask_about_sine_curve
  local curve = m.FunctionGraph(sin, { x_range = { 0, TAU }, color = m.YELLOW })
  curve:move_to(m.DR)
  curve:set_width(5)
  local question = m.TexText("What's so special?")
  question:scale(1.5)
  question:to_edge(m.UP)
  question:shift(m.LEFT * 2)
  local arrow = m.Arrow(question:get_bottom(), curve:point_from_proportion(0.25))
  scene:play(m.Create(curve), m.Write(question, { run_time = 1 }), m.GrowArrow(arrow))
  scene:wait()

  -- show_sine_wave_on_axes
  local graph = m.always_redraw(function() return A.graph_at(A.amp:get_value()) end)
  local graph_label = A.tex('{T}({x}, 0) = \\sin\\left({x}\\right)')
  graph_label:next_to(A.point(TAU / 4, 1), m.UR, m.SMALL_BUFF)
  local x_tracker = m.ValueTracker(0)
  local v_line = A.v_line(x_tracker, sin)
  scene:play(m.Write(axes), m.Write(A.z_label), m.Transform(curve, A.graph_at(1)), m.FadeOut(m.VGroup(question, arrow), { shift = m.UP }))
  scene:play(m.FadeInFromDown(graph_label), m.FadeIn(graph))
  scene:remove(curve)
  scene:add(v_line)
  scene:play(m.ChangeValue(x_tracker, TAU, { rate_func = m.smooth, run_time = 5 }),
    m.LaggedStart(m.ShowCreationThenFadeAround(graph_label), m.ShowCreationThenFadeAround(axes.x_axis.label),
      { lag_ratio = 0.2, run_time = 3 }))
  scene:remove(v_line)
  scene:wait()

  A.graph, A.graph_label = graph, graph_label
  H.ctx.sine_mobjects = { axes, A.z_label, graph, graph_label }
end
