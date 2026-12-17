-- The paradox of the derivative
--
-- Adapted from 3Blue1Brown's "The paradox of the derivative" (Essence of
-- Calculus, chapter 2; scenes in _2017/eoc/chapter2.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- A car drives along a road with s(t) = t^3 metres after t seconds. Its
-- distance-time graph is traced as it goes. At t = 1 a secant through t and
-- t + dt shows the average speed ds/dt over the interval; as dt shrinks the
-- secant becomes the tangent, of slope 3t^2 = 3. The tangent then slides
-- along the graph, down to t = 0, where the speed is exactly 0 although the
-- car is about to move.
local m = require 'manim'

local function s(t) return t * t * t end

local scene = m.Scene({ title = 'The paradox of the derivative' })

-- Everything stays inside x = -5.3 .. 5.3, the part of the frame a 4:3 figure shows.
local road = m.NumberLine({ x_range = { 0, 12, 1 }, length = 9.0, include_tip = false, color = m.GREY_B })
road:move_to(m.vec(-0.45, 3.0, 0))
road:add_numbers({ 0, 2, 4, 6, 8, 10, 12 }, { font_size = 22 })
local road_label = m.Tex('s\\ (\\text{m})', { font_size = 30 }):next_to(road, m.RIGHT, m.SMALL_BUFF)

local axes = m.Axes({
  x_range = { 0, 2.4, 0.5 }, y_range = { 0, 12, 2 }, x_length = 4.2, y_length = 4.4,
  axis_config = { include_tip = false },
})
axes:move_to(m.vec(-2.5, -1.15, 0))
axes.x_axis:add_numbers({ 1, 2 }, { font_size = 24 })
axes.y_axis:add_numbers({ 2, 4, 6, 8, 10, 12 }, { font_size = 22, direction = m.LEFT })
local labels = axes:get_axis_labels('t', 's(t) = t^3')
labels:get(2):set_color(m.BLUE)
local graph = axes:plot(s, { x_range = { 0, 2.29 }, color = m.BLUE, stroke_width = 4 })

-- `clock` is the moment shown; `dt` the width of the secant.
local clock = m.ValueTracker(0)
local dt = m.ValueTracker(0.5)

local function car_at(x)
  local p = road:n2p(x)
  local body = m.Rectangle({ width = 0.6, height = 0.24, color = m.BLUE, fill_color = m.BLUE_D, fill_opacity = 1,
    stroke_width = 2 }):move_to(p + m.vec(-0.3, 0.32, 0))
  local cab = m.Rectangle({ width = 0.3, height = 0.16, color = m.BLUE, fill_color = m.BLUE_D, fill_opacity = 1,
    stroke_width = 2 }):move_to(p + m.vec(-0.33, 0.52, 0))
  local wheels = m.VGroup(m.Dot(p + m.vec(-0.48, 0.18, 0), { radius = 0.07, color = m.GREY_A }),
    m.Dot(p + m.vec(-0.12, 0.18, 0), { radius = 0.07, color = m.GREY_A }))
  return m.VGroup(body, cab, wheels)
end

local car = m.always_redraw(function() return car_at(s(clock:get_value())) end)
local traced = m.always_redraw(function()
  local t = math.max(clock:get_value(), 1e-3)
  return axes:plot(s, { x_range = { 0, t }, color = m.BLUE, stroke_width = 4, samples = 48 })
end)
local marker = m.always_redraw(function()
  local t = clock:get_value()
  local p = axes:c2p(t, s(t))
  return m.VGroup(
    m.DashedLine(axes:c2p(t, 0), p, { color = m.GREY_B, stroke_width = 2 }),
    m.DashedLine(p, m.vec(road:n2p(s(t))[1], p[2], 0), { color = m.GREY_D, stroke_width = 1 }),
    m.Dot(p, { color = m.YELLOW, radius = 0.07 })
  )
end)
local clock_label = m.always_redraw(function()
  return m.Tex(string.format('t = %.2f\\,\\text{s}, \\quad s = %.2f\\,\\text{m}', clock:get_value(), s(clock:get_value())),
    { font_size = 30 }):move_to(m.vec(0.25, 1.9, 0), m.LEFT)
end)

scene:play(m.Create(road), m.Write(road_label), m.Create(axes), m.Write(labels), { run_time = 1.5 })
scene:add(traced, marker, car, clock_label)
scene:play(m.ChangeValue(clock, 2, { run_time = 4, rate_func = m.linear }))
scene:wait(0.5)
scene:play(m.FadeIn(graph), m.ChangeValue(clock, 1, { run_time = 1.5 }))
scene:remove(traced)

-- The secant over [t, t + dt] and the average speed it measures.
local secant = m.always_redraw(function()
  local t, h = clock:get_value(), dt:get_value()
  local g = axes:get_secant_slope_group(t, graph, {
    dx = h, secant_line_length = 4.5, secant_line_color = m.YELLOW, dx_line_color = m.GREEN, df_line_color = m.RED,
  })
  local fade = math.min(1, h / 0.15)
  if fade > 0.05 then
    g:add(m.Tex('dt', { font_size = 28, color = m.GREEN, opacity = fade })
      :next_to(g.dx_line, m.DOWN, m.SMALL_BUFF))
    g:add(m.Tex('ds', { font_size = 28, color = m.RED, opacity = fade })
      :next_to(g.df_line, m.RIGHT, m.SMALL_BUFF))
  end
  g:add(m.Dot(axes:c2p(t + h, s(t + h)), { color = m.YELLOW, radius = 0.06 }))
  return g
end)
local readout = m.always_redraw(function()
  local t, h = clock:get_value(), dt:get_value()
  local ds = s(t + h) - s(t)
  local x0 = 0.25
  local g = m.VGroup(
    m.Tex(string.format('dt = %.3f', h), { font_size = 32, color = m.GREEN }),
    m.Tex(string.format('ds = %.4f', ds), { font_size = 32, color = m.RED }),
    m.Tex(string.format('\\frac{ds}{dt} = %.3f', ds / h), { font_size = 36, color = m.YELLOW }),
    m.Tex(string.format('3t^2 = %.3f', 3 * t * t), { font_size = 32, color = m.BLUE })
  )
  g:arrange(m.DOWN, 0.28, { aligned_edge = m.LEFT })
  g:move_to(m.vec(x0, 0.0, 0), m.LEFT)
  return g
end)

scene:play(m.FadeIn(secant), m.FadeIn(readout))
scene:wait(1)
scene:play(m.ChangeValue(dt, 0.001, { run_time = 4 }))
scene:wait(1)

-- The algebra behind the numbers: ds/dt = 3t^2 + 3t dt + dt^2.
local expansion = m.Tex('\\frac{(t+dt)^3 - t^3}{dt} = 3t^2 + 3t\\,dt + dt^2', { font_size = 28 })
  :move_to(m.vec(0.25, -2.2, 0), m.LEFT)
local limit = m.Tex('\\lim_{dt \\to 0} \\frac{ds}{dt} = 3t^2', { font_size = 30, color = m.YELLOW })
  :next_to(expansion, m.DOWN, m.MED_SMALL_BUFF):align_to(expansion, m.LEFT)
scene:play(m.Write(expansion))
scene:play(m.Write(limit))
scene:wait(1)

-- The tangent slides along the graph, then down to t = 0.
scene:play(m.ChangeValue(clock, 2, { run_time = 2.5 }))
scene:play(m.ChangeValue(clock, 0, { run_time = 3.5 }))
local paradox = m.VGroup(
  m.Tex("s'(0) = 0", { font_size = 36, color = m.YELLOW }),
  m.Text('yet the car starts moving', { font_size = 30, color = m.YELLOW })
):arrange(m.DOWN, 0.2, { aligned_edge = m.LEFT }):move_to(m.vec(0.25, -2.45, 0), m.LEFT)
scene:play(m.FadeOut(expansion), m.FadeOut(limit))
scene:play(m.Write(paradox))
scene:play(m.ChangeValue(clock, 0.8, { run_time = 2.5, rate_func = m.rush_into }))
scene:wait(1.5)

scene:install()
