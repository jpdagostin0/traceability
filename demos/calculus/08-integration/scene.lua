-- Integration and the fundamental theorem of calculus
--
-- Adapted from 3Blue1Brown's "Integration and the fundamental theorem of
-- calculus" (Essence of Calculus, chapter 8; scenes in _2017/eoc/chapter8.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- A car's velocity v(t) = t(8 - t) over eight seconds. Distance is the area
-- under the graph: Riemann sums with ever thinner rectangles approach it.
-- Then the area up to a moving end time T grows at the rate v(T), which is
-- why an antiderivative of v computes the area.
local m = require 'manim'

local scene = m.Scene({ title = 'Integration' })

-- The reader shows the render in a tall column and a 2D scene keeps a fixed
-- height, so the layout is stacked (figure above, formulas below) inside a
-- frame 10 units tall and about 8 wide.
local FRAME_HEIGHT = 10
function pipeline.conf(t)
  t.camera = { { time = 0, focus = { 0, 0, 0 }, yaw = 0, pitch = 0,
    radius = FRAME_HEIGHT / (2 * math.tan(math.pi / 8)) } }
end
local TEXT_TOP = -1.3
local function fmt(v, places) return m.format_number(v, places or 2) end

local function v(t) return t * (8 - t) end
local function s(T) return 4 * T * T - T ^ 3 / 3 end

local axes = m.Axes({ x_range = { 0, 8, 1 }, y_range = { 0, 16, 2 }, x_length = 6.2, y_length = 5.2 })
axes:move_to({ 0.1, 2.1, 0 })
axes.x_axis:add_numbers({ 1, 2, 3, 4, 5, 6, 7, 8 }, { font_size = 22 })
axes.y_axis:add_numbers({ 4, 8, 12, 16 }, { font_size = 22, direction = m.LEFT })
local labels = m.VGroup(
  m.Tex('t', { font_size = 30 }):next_to(axes.x_axis:get_right(), m.UP, 0.2),
  m.Tex('v \\,(\\text{m/s})', { font_size = 28 }):next_to(axes.y_axis:get_top(), m.RIGHT, 0.2)
)
local graph = axes:plot(v, { color = m.BLUE, stroke_width = 5 })
local graph_label = m.Tex('v(t) = t(8 - t)', { font_size = 30, color = m.BLUE })
graph_label:move_to(axes:c2p(7, 15.8))
graph_label:shift({ axes:c2p(8.1, 0)[1] - graph_label:get_right()[1], 0, 0 })

local function line(y, tex, opts)
  return m.Tex(tex, opts or { font_size = 34 }):move_to({ 0, TEXT_TOP - y, 0 })
end

-- Part 1: Riemann sums with dt = 1, 1/2, 1/4, 1/8, 1/16.
local dts = { 1, 0.5, 0.25, 0.125, 0.0625 }
local rects, sums = {}, {}
for i, dt in ipairs(dts) do
  rects[i] = axes:get_riemann_rectangles(graph, {
    x_range = { 0, 8 }, dx = dt, fill_opacity = 0.75, stroke_width = dt > 0.1 and 1.5 or 0.5,
    colors = { m.BLUE_D, m.GREEN },
  })
  local total = 0
  for k = 0, 8 / dt - 1 do total = total + v(k * dt) * dt end
  sums[i] = line(1.05, string.format('dt = %s:\\quad \\sum_k v(t_k)\\,dt = %s',
    ({ '1', '\\tfrac12', '\\tfrac14', '\\tfrac18', '\\tfrac1{16}' })[i], fmt(total, 4)))
end
local sum_def = line(0.3, '\\text{distance} \\approx \\sum_k v(t_k)\\,dt')
local exact = line(1.85, '\\int_0^8 t(8 - t)\\,dt = \\tfrac{256}{3} \\approx 85.3333', { font_size = 34, color = m.YELLOW })

scene:play(m.Create(axes), m.Write(labels))
scene:play(m.Create(graph), m.Write(graph_label))
scene:play(m.Write(sum_def))
scene:play(m.FadeIn(rects[1], { run_time = 1.5 }), m.FadeIn(sums[1]))
scene:wait(1)
for i = 2, #dts do
  scene:play(m.ReplacementTransform(rects[i - 1], rects[i]), m.FadeTransform(sums[i - 1], sums[i]), { run_time = 1.2 })
  scene:wait(0.6)
end
scene:play(m.Write(exact))
scene:wait(1.5)
local last = rects[#dts]
scene:play(m.FadeOut(last), m.FadeOut(sums[#dts]), m.FadeOut(exact), m.FadeOut(sum_def))
scene:remove(unpack(last:get_family()))

-- Part 2: the area up to T grows at the rate v(T).
local T = m.ValueTracker(0.5)
local dT = 0.35
local sweep = m.always_redraw(function()
  local t = T:get_value()
  local area = axes:get_area_under_graph(graph, { x_range = { 0, t }, color = m.BLUE, fill_opacity = 0.55 })
  local t2 = math.min(8, t + dT)
  local sliver = m.Polygon(axes:c2p(t, 0), axes:c2p(t2, 0), axes:c2p(t2, v(t)), axes:c2p(t, v(t)))
    :set_fill(m.YELLOW, 0.8):set_stroke(m.YELLOW, 1)
  return m.VGroup(area, sliver,
    m.DashedLine(axes:c2p(t, 0), axes:c2p(t, v(t)), { color = m.WHITE, stroke_width = 2 }),
    m.Tex('T', { font_size = 30 }):next_to(axes:c2p(t, 0), m.DOWN, 0.4),
    line(0.95, 's(T) = \\int_0^T v(t)\\,dt = ' .. fmt(s(t), 2), { font_size = 34 }),
    line(1.6, 'v(T) = ' .. fmt(v(t), 2) .. '\\ \\text{m/s}', { font_size = 34, color = m.YELLOW }))
end)
local rate = line(0.25, 'ds \\approx v(T)\\,dT \\;\\Rightarrow\\; \\frac{ds}{dT} = v(T)', { font_size = 36 })

scene:play(m.FadeIn(sweep), m.Write(rate))
scene:play(m.ChangeValue(T, 7.6, { run_time = 6, rate_func = m.linear }))
scene:play(m.ChangeValue(T, 4, { run_time = 2 }))
scene:wait(1)

-- Part 3: an antiderivative evaluates the integral.
local ftc = m.VGroup(
  m.Tex('s(T) = 4T^2 - \\tfrac13 T^3', { font_size = 32 }),
  m.Tex('\\int_0^8 v(t)\\,dt = s(8) - s(0) = \\tfrac{256}{3}', { font_size = 32, color = m.YELLOW })
):arrange(m.DOWN, 0.25)
ftc:move_to({ 0, TEXT_TOP - 2.75, 0 })
scene:play(m.Write(ftc, { run_time = 2 }))
scene:play(m.ChangeValue(T, 8, { run_time = 2 }))
scene:wait(2)

scene:install()
