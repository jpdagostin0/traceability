-- StepFunctionExample (_2019/diffyq/part4/temperature_scenes.py).
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series?" (DE4,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- Two rods at 1 and -1 degrees pressed together: the temperature is a step.
-- It evolves for a moment and is reset; a sine wave is tuned against it;
-- then sums of cosine waves build it up.
local m = require 'manim'
local R = require 'parts.rods'

-- StepFunctionExample's alpha 0.25 acts on screen units (update_graph's dx
-- is in scene units, x unit_size 8), so per unit of x it is 0.25 / 64.
local ALPHA = 0.25 / 64

return function(scene)
  scene:section('Two rods brought together', { source = 274 })
  scene:clear()
  local axes = R.axes({ center = m.vec(-0.6, -0.2, 0) })
  local time = m.ValueTracker(0)
  local function temp(x) return R.temperature(x, time:get_value(), ALPHA) end
  local graph = m.always_redraw(function() return R.temp_graph(axes, temp, { discontinuous = true }) end)
  local clock, time_label = R.clock(time)

  -- bring_rods_together
  local rods = m.always_redraw(function()
    return m.VGroup(R.rod(axes, 0, 0.5, temp, 10), R.rod(axes, 0.5, 1, temp, 10))
  end)
  local apart = m.VGroup(R.rod(axes, 0, 0.5, temp, 10), R.rod(axes, 0.5, 1, temp, 10))
  apart[1]:shift(m.LEFT * 0.4)
  apart[2]:shift(m.RIGHT * 0.4)
  local arrows = m.VGroup(m.Vector(m.RIGHT):next_to(apart[1], m.UP), m.Vector(m.LEFT):next_to(apart[2], m.UP))
  local words = m.VGroup(m.TexText('Hot'):next_to(apart[1], m.DOWN), m.TexText('Cold'):next_to(apart[2], m.DOWN))
  local words_target = words:copy()
  words_target[1]:shift(m.RIGHT * 0.4)
  words_target[2]:shift(m.LEFT * 0.4)
  local together = m.VGroup(R.rod(axes, 0, 0.5, temp, 10), R.rod(axes, 0.5, 1, temp, 10))
  scene:add(axes, graph, clock, apart, words)
  scene:play(m.Transform(apart, together, { rate_func = m.rush_into }), m.Transform(words, words_target,
    { rate_func = m.rush_into }), m.Create(arrows[1]), m.Create(arrows[2]), { run_time = 2 })
  scene:remove(apart)
  scene:add(rods)

  -- let_evolve_for_a_bit
  scene:add(time_label)
  scene:play(m.FadeOut(words), m.FadeOut(arrows), m.ClockPassesTime(clock, { run_time = 1, hours_passed = 1 }),
    m.ChangeValue(time, 1, { rate_func = m.linear }))
  scene:play(m.ClockPassesTime(clock, { run_time = 3, hours_passed = 3 }), m.ChangeValue(time, 4, { rate_func = m.linear }),
    { run_time = 3 })
  scene:play(m.ClockPassesTime(clock, { run_time = 1, hours_passed = -4 }), m.ChangeValue(time, 0))
  scene:wait()

  -- add_labels
  scene:section('One degree and minus one degree', { source = 285 })
  local y_numbers = m.VGroup()
  for _, v in ipairs({ -1, -0.5, 0, 0.5, 1 }) do
    y_numbers:add(m.Tex(string.format('%.1f^\\circ', v), { font_size = 26 }):next_to(axes:c2p(0, v), m.LEFT, 0.15))
  end
  local x_numbers = m.VGroup()
  for _, v in ipairs({ 0.2, 0.4, 0.6, 0.8, 1.0 }) do
    x_numbers:add(m.Tex(string.format('%.1f', v), { font_size = 26 }):next_to(axes:c2p(v, 0), m.DOWN, 0.35))
  end
  scene:play(m.FadeIn(y_numbers))
  scene:play(m.ShowCreationThenDestruction(m.SurroundingRectangle(y_numbers[5])))
  scene:play(m.ShowCreationThenDestruction(m.SurroundingRectangle(y_numbers[1])))
  scene:play(m.LaggedStartMap(m.FadeIn, x_numbers, { lag_ratio = 0.2 }))
  scene:wait()

  -- compare_to_sine_wave
  scene:section('So unlike a sine wave', { source = 298 })
  local phi, k, A = m.ValueTracker(0), m.ValueTracker(2 * math.pi), m.ValueTracker(1)
  local sine_wave = m.always_redraw(function()
    local a, kk, p = A:get_value(), k:get_value(), phi:get_value()
    return R.temp_graph(axes, function(x) return a * math.sin(kk * x - p) end, { pieces = 96 })
  end)
  scene:play(m.FadeIn(sine_wave, { run_time = 2 }))
  scene:wait()
  scene:play(m.ChangeValue(A, 1.25))
  scene:play(m.ChangeValue(A, 0.75))
  scene:play(m.ChangeValue(phi, -math.pi / 2))
  scene:play(m.ChangeValue(k, 6 * math.pi))
  scene:play(m.ChangeValue(k, 4 * math.pi))
  scene:play(m.ChangeValue(k, math.pi), m.ChangeValue(A, 4 / math.pi), { run_time = 3 })
  scene:wait()

  -- sum_of_sine_waves
  scene:section('A sum of cosine waves', { source = 310 })
  local count = 6
  local sine_graphs = R.sine_graphs(axes, count)
  local partial_sums = R.partial_sums(axes, count)
  local curr = partial_sums[1]
  curr:set_color(m.WHITE)
  scene:play(m.FadeOut(sine_wave), m.FadeIn(curr), m.FadeOut(rods))
  for j = 2, count do
    local sg, ps = sine_graphs[j], partial_sums[j]
    scene:play(m.Create(sg))
    scene:play(curr:animate():set_stroke(nil, 1, 0.25), m.ReplacementTransform(sg, ps))
    curr = ps
  end
end
