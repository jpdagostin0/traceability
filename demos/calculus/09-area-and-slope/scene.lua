-- What does area have to do with slope?
--
-- Adapted from 3Blue1Brown's "What does area have to do with slope?"
-- (Essence of Calculus, chapter 9; scenes in _2017/eoc/chapter9.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- The average of sin x on [0, pi]: finite samples whose mean settles near
-- 2/pi, the area 2 under the arch turned into a rectangle of the same area,
-- and below it the antiderivative -cos x, whose secant slope over [0, pi] is
-- the same 2/pi: the average of the slopes is the slope of the secant.
local m = require 'manim'

local scene = m.Scene({ title = 'Area and slope' })
local sin, cos, PI, floor = math.sin, math.cos, math.pi, math.floor

-- The reader shows the render in a tall column and a 2D scene keeps a fixed
-- height, so the layout is stacked inside a frame 10 units tall and about 8
-- wide: sin x on top, its antiderivative below, formulas at the bottom.
local FRAME_HEIGHT = 10
function pipeline.conf(t)
  t.camera = { { time = 0, focus = { 0, 0, 0 }, yaw = 0, pitch = 0,
    radius = FRAME_HEIGHT / (2 * math.tan(math.pi / 8)) } }
end
local function fmt(v, places) return m.format_number(v, places or 3) end
local function line(y, tex, opts)
  return m.Tex(tex, opts or { font_size = 32 }):move_to({ 0, y, 0 })
end
local AVG = 2 / PI

local function pi_labels(axes, y)
  local g = m.VGroup()
  for _, item in ipairs({ { PI / 2, '\\frac{\\pi}{2}' }, { PI, '\\pi' } }) do
    g:add(m.Tex(item[2], { font_size = 28 }):next_to(axes:c2p(item[1], y), m.DOWN, 0.15))
  end
  return g
end

-- Top: sin x on [0, pi].
local top = m.Axes({ x_range = { 0, 3.5, PI / 2 }, y_range = { 0, 1.2, 0.5 }, x_length = 6.6, y_length = 3.0 })
top:move_to({ 0.2, 3.05, 0 })
top.y_axis:add_numbers({ 0.5, 1 }, { font_size = 22, direction = m.LEFT, num_decimal_places = 1 })
local top_ticks = pi_labels(top, 0)
local sine = top:plot(sin, { x_range = { 0, PI }, color = m.BLUE, stroke_width = 5 })
local sine_label = m.Tex('\\sin x', { font_size = 30, color = m.BLUE }):move_to(top:c2p(2.9, 0.85))

-- Part 1: averages of N evenly spaced samples (midpoints of N pieces).
local N = m.ValueTracker(4)
local function sample_mean(n)
  local total = 0
  for i = 0, n - 1 do total = total + sin((i + 0.5) * PI / n) end
  return total / n
end
local samples = m.always_redraw(function()
  local n = floor(N:get_value() + 0.5)
  local g = m.VGroup()
  for i = 0, n - 1 do
    local x = (i + 0.5) * PI / n
    g:add(m.Line(top:c2p(x, 0), top:c2p(x, sin(x)), { color = m.YELLOW, stroke_width = n > 20 and 1.5 or 3 }))
    g:add(m.Dot(top:c2p(x, sin(x)), { color = m.YELLOW, radius = n > 20 and 0.04 or 0.07 }))
  end
  local mean = sample_mean(n)
  g:add(m.DashedLine(top:c2p(0, mean), top:c2p(PI, mean), { color = m.RED, stroke_width = 3 }))
  g:add(line(-2.75, string.format('N = %d:\\quad \\dfrac{1}{N}\\sum_{k} \\sin x_k = %s', n, fmt(mean, 4))))
  return g
end)

scene:play(m.Create(top), m.FadeIn(top_ticks))
scene:play(m.Create(sine), m.Write(sine_label))
scene:play(m.FadeIn(samples))
scene:wait(1)
scene:play(m.ChangeValue(N, 8, { run_time = 1.5 }))
scene:wait(0.5)
scene:play(m.ChangeValue(N, 16, { run_time = 1.5 }))
scene:wait(0.5)
scene:play(m.ChangeValue(N, 40, { run_time = 2 }))
scene:wait(1)

-- Part 2: the average as the height of a rectangle with the same area.
local area = top:get_area_under_graph(sine, { x_range = { 0, PI }, color = m.BLUE, fill_opacity = 0.5 })
local rect_corner_a, rect_corner_b = top:c2p(0, 0), top:c2p(PI, AVG)
local rect = m.Rectangle({ width = rect_corner_b[1] - rect_corner_a[1], height = rect_corner_b[2] - rect_corner_a[2] })
  :move_to((rect_corner_a + rect_corner_b) / 2):set_fill(m.RED, 0.28):set_stroke(m.RED, 3)
local area_text = line(-2.75, '\\int_0^{\\pi} \\sin x\\,dx = 2')
local avg_text = line(-3.65, '\\text{average} = \\dfrac{1}{\\pi}\\int_0^{\\pi} \\sin x\\,dx = \\dfrac{2}{\\pi} \\approx 0.6366',
  { font_size = 30, color = m.RED })

scene:play(m.FadeOut(samples), m.FadeIn(area), m.Write(area_text))
scene:remove(unpack(samples:get_family()))
scene:wait(1)
scene:play(m.ReplacementTransform(area, rect, { run_time = 2 }))
scene:play(m.Write(avg_text))
scene:wait(1.5)

-- Part 3: below, the antiderivative -cos x; its slopes are the values of sin x.
local bottom = m.Axes({ x_range = { 0, 3.5, PI / 2 }, y_range = { -1.2, 1.2, 1 }, x_length = 6.6, y_length = 3.2 })
bottom:move_to({ 0.2, -0.75, 0 })
bottom.y_axis:add_numbers({ -1, 1 }, { font_size = 22, direction = m.LEFT })
local bottom_ticks = pi_labels(bottom, 0)
local neg_cos = bottom:plot(function(x) return -cos(x) end, { x_range = { 0, PI }, color = m.GREEN, stroke_width = 5 })
local neg_cos_label = m.Tex('F(x) = -\\cos x', { font_size = 30, color = m.GREEN }):move_to(bottom:c2p(0.95, 0.85))
local secant = m.Line(bottom:c2p(0, -1), bottom:c2p(PI, 1), { color = m.RED, stroke_width = 4 })
local secant_dots = m.VGroup(m.Dot(bottom:c2p(0, -1), { color = m.RED }), m.Dot(bottom:c2p(PI, 1), { color = m.RED }))
local slope_text = line(-3.15, '\\dfrac{F(\\pi) - F(0)}{\\pi - 0} = \\dfrac{1 - (-1)}{\\pi} = \\dfrac{2}{\\pi}', { font_size = 32, color = m.RED })

local x = m.ValueTracker(0.15)
local probe = m.always_redraw(function()
  local v = x:get_value()
  local p = bottom:c2p(v, -cos(v))
  local d = m.normalize(bottom:c2p(v + 1, -cos(v) + sin(v)) - bottom:c2p(v, -cos(v)))
  return m.VGroup(
    m.Line(p - d * 1.1, p + d * 1.1, { color = m.YELLOW, stroke_width = 4 }),
    m.Dot(p, { color = m.YELLOW }),
    m.DashedLine(top:c2p(v, 0), top:c2p(v, sin(v)), { color = m.YELLOW, stroke_width = 3 }),
    m.Dot(top:c2p(v, sin(v)), { color = m.YELLOW }),
    line(-4.15, '\\text{slope of } F \\text{ at } x = ' .. fmt(v, 2) .. ':\\ \\sin x = ' .. fmt(sin(v), 3),
      { font_size = 30, color = m.YELLOW })
  )
end)

scene:play(m.FadeOut(area_text), m.FadeOut(avg_text), m.Create(bottom), m.FadeIn(bottom_ticks))
scene:play(m.Create(neg_cos), m.Write(neg_cos_label))
scene:play(m.FadeIn(probe))
scene:play(m.ChangeValue(x, PI - 0.15, { run_time = 5, rate_func = m.linear }))
scene:play(m.Create(secant), m.FadeIn(secant_dots), m.Write(slope_text))
scene:play(m.ChangeValue(x, PI / 2 - 0.1, { run_time = 2 }))
scene:play(m.ChangeValue(x, math.asin(AVG), { run_time = 1.5 }))
scene:wait(2)

scene:install()
