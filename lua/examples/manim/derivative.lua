-- The derivative as a slope, after 3Blue1Brown's "Essence of calculus",
-- chapter 2: a secant line through two points of a graph turns into the
-- tangent line as the second point slides towards the first.
local m = require 'manim'

local function f(x) return 0.1 * x ^ 3 - 0.6 * x + 1.5 end
local x0 = 1

local scene = m.Scene({
  title = 'Derivative as a slope',
  description = 'A cubic graph with a secant line through two points that turns into the tangent as the second point slides towards the first.',
})

local axes = m.Axes({ x_range = { -1, 5, 1 }, y_range = { -1, 6, 1 }, x_length = 9, y_length = 6 })
axes:to_edge(m.DOWN, 0.4)
local labels = axes:get_axis_labels('x', 'y')
local graph = axes:plot(f, { color = m.BLUE, x_range = { -0.8, 4.4 } })
local formula = m.Tex('f(x) = 0.1x^3 - 0.6x + 1.5', { color = m.BLUE, font_size = 36 })
formula:to_corner(m.UL)

-- dx shrinks from 2 to almost 0 over the timeline; the secant follows it.
local dx = m.ValueTracker(2)
local secant = m.always_redraw(function()
  return axes:get_secant_slope_group(x0, graph, {
    dx = dx:get_value(), secant_line_length = 6, secant_line_color = m.YELLOW,
  })
end)
local dots = m.always_redraw(function()
  local h = dx:get_value()
  return m.VGroup(
    m.Dot(axes:i2gp(x0, graph), { color = m.YELLOW }),
    m.Dot(axes:i2gp(x0 + h, graph), { color = m.YELLOW })
  )
end)
local slope = m.always_redraw(function()
  local h = dx:get_value()
  local value = (f(x0 + h) - f(x0)) / h
  return m.Tex(string.format('\\frac{df}{dx} \\approx %.3f', value), { font_size = 36 })
    :next_to(formula, m.DOWN, m.MED_LARGE_BUFF):align_to(formula, m.LEFT)
end)
local exact = m.Tex("f'(1) = 0.3 - 0.6 = -0.3", { color = m.YELLOW, font_size = 36 })
exact:next_to(formula, m.DOWN, 1.4):align_to(formula, m.LEFT)

scene:play(m.Create(axes), m.Write(labels))
scene:play(m.Create(graph), m.Write(formula))
scene:play(m.FadeIn(secant), m.FadeIn(dots))
scene:add(slope)
scene:wait(0.5)
scene:play(m.ChangeValue(dx, 0.01, { run_time = 4 }))
scene:play(m.Write(exact))
scene:wait(1)

scene:install()
