-- ShowStepFunctionIn2dView (_2019/diffyq/part4/fourier_series_scenes.py).
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series?" (DE4,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- The step as a drawing: its output sits at 1 for half the time, then at
-- -1. Pairs of opposite vectors (odd frequencies, c_n = 2 / (n pi i))
-- trace it, and the tip's position falls away as the cosine-like wave.
local m = require 'manim'
local C = require 'parts.common'
local IO = require 'parts.io'
local floor, PI = math.floor, math.pi

local function step(x)
  if x < 0.5 then return 1 elseif x == 0.5 then return 0 end
  return -1
end

return function(scene)
  scene:section('The step function as a drawing', { source = 1334 })
  scene:clear()
  -- Odd frequencies 1, -1, 3, -3, ... with the step's coefficients.
  local freqs, coefs = {}, {}
  for k = 1, 51 do
    local n = 2 * k - 1
    for _, f in ipairs({ n, -n }) do
      freqs[#freqs + 1] = f
      coefs[#coefs + 1] = { 0, -2 / (f * PI) }
    end
  end
  local fc = C.new(scene, { slow_factor = 0.1 })
  C.setup_plane(fc)
  local plane = fc.plane
  scene:remove(plane, fc.top_rect)
  local unit = plane:n2p(1)[1] - plane:n2p(0)[1]
  local rect, line, words = IO.input_space({ width = 5, height = 2 })
  line:shift(m.UP * m.MED_SMALL_BUFF)
  local input = m.ValueTracker(0)
  local tip, label = IO.input_tip(line, input)

  -- transition_from_step_function: a graph first, the usual way.
  local axes = m.Axes({ x_range = { 0, 1, 0.1 }, y_range = { -1.5, 1.5, 0.5 }, x_length = 4.5, y_length = 6,
    axis_config = { include_tip = false, stroke_width = 2 } })
  axes:shift(-axes:c2p(0, 0))
  axes.y_axis:add_numbers({ -1, 0, 1 }, { font_size = 24, direction = m.LEFT })
  local graph = m.VGroup(m.Line(axes:c2p(0, 1), axes:c2p(0.5, 1), { color = m.RED }),
    m.Line(axes:c2p(0.5, -1), axes:c2p(1, -1), { color = m.BLUE }))
  local g_tip = m.always_redraw(function()
    local p = axes:c2p(input:get_value(), 0)
    return m.Polygon(p + m.vec(0, -0.02, 0), p + m.vec(-0.1, -0.2, 0), p + m.vec(0.1, -0.2, 0),
      { fill_color = m.PINK, fill_opacity = 1, stroke_width = 0 })
  end)
  scene:add(axes, g_tip)
  scene:play(m.ChangeValue(input, 1, { rate_func = function(t) return m.smooth(t) * 0.5 + t * 0.5 end }),
    m.Create(graph), { run_time = 3 })
  scene:wait()
  scene:remove(g_tip)
  scene:add(rect, line, tip, label)
  scene:play(m.FadeIn(rect), m.FadeIn(words), m.FadeOut(axes.x_axis))
  local dots = m.VGroup(m.Dot(axes:c2p(0, 1), { color = m.RED }), m.Dot(axes:c2p(0, -1), { color = m.BLUE }))
  scene:play(m.ReplacementTransform(graph, dots))
  local y_target = axes.y_axis:copy():rotate(-PI / 2):scale(unit * 2 / 2)
  y_target:shift(plane:n2p(0) - y_target:get_center())
  local dots_target = m.VGroup(m.Dot(plane:n2p(1), { color = m.RED }), m.Dot(plane:n2p(-1), { color = m.BLUE }))
  scene:play(m.Transform(axes.y_axis, y_target), m.Transform(dots, dots_target), m.Create(plane))
  scene:play(m.FadeOut(axes.y_axis))
  scene:wait()
  scene:play(m.ChangeValue(input, 0))

  -- show_output
  scene:section('Its output jumps from 1 to -1', { source = 1348 })
  local function output_point() return plane:n2p(step(input:get_value())) end
  local out_tip = m.always_redraw(function()
    local p = output_point()
    return m.Polygon(p + m.vec(0, 0.02, 0), p + m.vec(-0.1, 0.2, 0), p + m.vec(0.1, 0.2, 0),
      { fill_color = m.YELLOW, fill_opacity = 1, stroke_width = 0 })
  end)
  local out_label = m.always_redraw(function()
    return m.TexText('Output'):add_background_rectangle():next_to(output_point() + m.vec(0, 0.2, 0), m.UP, m.SMALL_BUFF)
  end)
  scene:play(m.FadeIn(out_tip), m.FadeIn(out_label))
  scene:play(m.ChangeValue(input, 1, { rate_func = m.linear }), { run_time = 8 })
  scene:wait()
  scene:play(m.ChangeValue(input, 0))
  scene:remove(out_tip, out_label, dots)

  -- show_fourier_series
  scene:section('Pairs of vectors trace the step', { source = 1360 })
  scene:play(plane:animate():set_stroke(nil, 1))
  fc.vector_clock:set_value(0)
  local vectors = fc:get_rotating_vectors({ freqs = freqs, coefficients = coefs })
  local circles = fc:get_circles(vectors)
  scene:remove(tip, label)
  local ctip, clabel = IO.input_tip(line, { get_value = function() return fc.vector_clock:get_value() % 1 end })
  local v_tip = m.always_redraw(function()
    local p = vectors:get_end()
    return m.Polygon(p + m.vec(0, 0.02, 0), p + m.vec(-0.1, 0.2, 0), p + m.vec(0.1, 0.2, 0),
      { fill_color = m.YELLOW, fill_opacity = 1, stroke_width = 0 })
  end)
  scene:add(ctip, clabel, vectors, circles, v_tip)
  fc:run_one_cycle()
  scene:add(C.falling_tracing(fc, vectors, 2, m.GREEN, { rate = 0.5 }))
  scene:wait(15)
end
