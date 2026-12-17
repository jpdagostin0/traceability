-- The essence of calculus
--
-- Adapted from 3Blue1Brown's "The essence of calculus" (Essence of
-- Calculus, chapter 1; scenes in _2017/eoc/chapter1.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- A disc of radius R = 2 is cut into thin rings. Each ring unrolls into a
-- strip of length 2 pi r and thickness dr, and the strips stand up as bars
-- under the graph of 2 pi r. Thinner rings fill the triangle below that
-- line, whose area is pi R^2. The last part asks the same kind of question
-- about the area under x^2.
local m = require 'manim'

local TAU, PI = m.TAU, m.PI
local R = 2

local scene = m.Scene({ title = 'The essence of calculus' })

--- FadeOut for each mobject (a FadeOut of a new group would leave its
--- members, added one by one, on screen), then the options.
local function fade_out(list, opts)
  local anims = {}
  for i, mob in ipairs(list) do anims[i] = m.FadeOut(mob) end
  if opts then anims[#anims + 1] = opts end
  return unpack(anims)
end

-- The disc: radius R drawn at `sc` screen units per unit.
local center = m.vec(-3.25, -1.0, 0)
local sc = 0.95

-- Axes for r (0 to 2.4) against 2 pi r (0 to 14).
local axes = m.Axes({
  x_range = { 0, 2.4, 0.5 }, y_range = { 0, 14, 2 }, x_length = 4.2, y_length = 6,
  axis_config = { include_tip = false, font_size = 24 },
})
axes:move_to(m.vec(2.85, 0.1, 0))
axes.x_axis:add_numbers({ 1, 2 }, { font_size = 24 })
axes.y_axis:add_numbers({ 2, 4, 6, 8, 10, 12 }, { font_size = 24, direction = m.LEFT })
local r_label = m.Tex('r', { font_size = 36 }):next_to(axes.x_axis:get_right(), m.RIGHT, m.SMALL_BUFF)
local axes_title = m.Tex('2\\pi r', { font_size = 36, color = m.YELLOW })
  :next_to(axes:c2p(0, 14), m.RIGHT, m.SMALL_BUFF)
local o = axes:c2p(0, 0)
local sx = axes:c2p(1, 0)[1] - o[1]
local sy = axes:c2p(0, 1)[2] - o[2]

--- One ring [r, r + dr] at stage `a` of its trip: a = 0 is the ring on the
--- disc, a = 1 the bar of width dr and height 2 pi r over r on the axes.
--- The strip uncurls (its curvature falls to zero) while it moves, turns a
--- quarter turn and takes the axes' scales.
local function strip(r, dr, a, color, n)
  n = n or 40
  local Theta = TAU * (1 - a)
  local L = 2 * PI * r * ((1 - a) * sc + a * sy)
  local T = dr * ((1 - a) * sc + a * sx)
  local start = center + m.vec(0, -r * sc, 0)
  local finish = axes:c2p(r, 0)
  local A = start + (finish - start) * a
  local phi = a * PI / 2
  local pts_in, pts_out = {}, {}
  for i = 0, n do
    local s = L * i / n
    local x, y, h
    if Theta < 1e-4 then
      h = phi
      x, y = s * math.cos(phi), s * math.sin(phi)
    else
      local rho = L / Theta
      h = phi + Theta * i / n
      x = rho * (math.sin(h) - math.sin(phi))
      y = -rho * (math.cos(h) - math.cos(phi))
    end
    local px, py = A[1] + x, A[2] + y
    pts_in[#pts_in + 1] = { px, py, 0 }
    -- The outer edge lies to the right of the direction of travel.
    pts_out[#pts_out + 1] = { px + T * math.sin(h), py - T * math.cos(h), 0 }
  end
  for i = #pts_out, 1, -1 do pts_in[#pts_in + 1] = pts_out[i] end
  return m.VMobject(pts_in, {
    closed = true, fill_color = color, fill_opacity = 0.85, stroke_color = m.BLACK, stroke_width = 1,
  })
end

--- All `count` rings, ring k at stage a_k (later rings start later).
local function rings(count, a)
  local colors = m.color_gradient({ m.BLUE, m.GREEN }, count)
  local dr = R / count
  local lag = 0.5
  local g = m.VGroup()
  for k = 0, count - 1 do
    local ak = math.max(0, math.min(1, a * (1 + lag) - lag * k / math.max(1, count - 1)))
    ak = m.smooth(ak)
    g:add(strip(k * dr, dr, ak, colors[k + 1], count > 20 and 12 or 40))
  end
  return g
end

-- Chapter 1: the disc and its radius.
local disc = m.Circle({ radius = R * sc, arc_center = center, color = m.WHITE, stroke_width = 3 })
local radius = m.Line(center, center + m.vec(R * sc, 0, 0), { color = m.MAROON_B, stroke_width = 4 })
local brace = m.Brace(radius, m.UP, { color = m.MAROON_B })
local R_label = brace:get_tex('R', { color = m.MAROON_B })
-- Everything stays inside x = -5.3 .. 5.3, the part of the frame a 4:3 figure shows.
local question = m.Tex('\\text{Area} = \\;?', { font_size = 44 }):move_to(m.vec(-5.2, 3.4, 0), m.LEFT)

scene:play(m.Create(radius), m.GrowFromCenter(brace), m.Write(R_label))
scene:play(m.Rotate(radius, TAU - 0.001, { about_point = center }), m.Create(disc), { run_time = 2 })
scene:play(m.Write(question))

-- Thin rings: ten of width dr = 0.2.
local unroll = m.ValueTracker(0)
local coarse = m.always_redraw(function() return rings(10, unroll:get_value()) end)
scene:play(m.FadeIn(coarse), m.FadeOut(brace), m.FadeOut(R_label), { run_time = 1.5 })

-- One ring picked out: radius r = 1.2, thickness dr = 0.2.
local ring = m.VGroup(
  m.Circle({ radius = 1.2 * sc, arc_center = center, color = m.YELLOW, stroke_width = 4 }),
  m.Circle({ radius = 1.4 * sc, arc_center = center, color = m.YELLOW, stroke_width = 4 }))
local ring_area = m.Tex('\\text{ring} \\approx 2\\pi r \\cdot dr', { font_size = 40, color = m.YELLOW })
  :next_to(question, m.DOWN, m.MED_SMALL_BUFF):align_to(question, m.LEFT)
scene:play(m.Create(ring), m.Write(ring_area), { run_time = 1.5 })
scene:wait(1.5)
scene:play(m.FadeOut(ring))

-- The axes, then the rings unroll onto them as bars.
scene:play(m.Create(axes), m.Write(r_label), m.Write(axes_title), { run_time = 1.5 })
scene:play(m.ChangeValue(unroll, 1, { run_time = 5, rate_func = m.linear }))
scene:wait(0.5)

-- The bars stand under the line y = 2 pi r.
local line = axes:plot(function(r) return TAU * r end, { x_range = { 0, 2.2 }, color = m.YELLOW, stroke_width = 4 })
scene:play(m.Create(line), { run_time = 1.5 })
scene:wait(1)

-- Thinner rings: forty of width 0.05 fill the triangle.
local fine = m.always_redraw(function() return rings(40, 1) end)
scene:play(m.FadeOut(coarse), m.FadeIn(fine), { run_time = 1.5 })
scene:wait(1)

local triangle = m.Polygon(axes:c2p(0, 0), axes:c2p(R, 0), axes:c2p(R, TAU * R),
  { color = m.YELLOW, fill_color = m.YELLOW, fill_opacity = 0.35, stroke_width = 3 })
local base = m.Brace(m.Line(axes:c2p(0, 0), axes:c2p(R, 0)), m.DOWN)
local base_label = base:get_tex('R')
local answer = m.Tex('\\tfrac12 \\cdot R \\cdot 2\\pi R = \\pi R^2', { font_size = 40, color = m.YELLOW })
  :next_to(ring_area, m.DOWN, m.MED_SMALL_BUFF):align_to(question, m.LEFT)
local filled = m.Circle({ radius = R * sc, arc_center = center, color = m.WHITE, stroke_width = 3,
  fill_color = m.BLUE_E, fill_opacity = 0.75 })
scene:play(m.FadeOut(fine), m.FadeIn(triangle), m.GrowFromCenter(base), m.Write(base_label), { run_time = 1.5 })
scene:play(m.Write(answer), m.FadeIn(filled), { run_time = 1.5 })
scene:wait(2)

-- Part two: the area under x^2 from 0 to x, A(x), and its change dA.
scene:play(fade_out({ axes, r_label, axes_title, line, triangle, base, base_label, disc, filled,
  radius, question, ring_area, answer }, { run_time = 1 }))

local axes2 = m.Axes({
  x_range = { 0, 3.2, 1 }, y_range = { 0, 9, 1 }, x_length = 6.6, y_length = 5.6,
  axis_config = { include_tip = false },
})
axes2:move_to(m.vec(1.6, -0.55, 0))
axes2.x_axis:add_numbers({ 1, 2, 3 }, { font_size = 28 })
axes2.y_axis:add_numbers({ 2, 4, 6, 8 }, { font_size = 28, direction = m.LEFT })
local parabola = axes2:plot(function(x) return x * x end, { x_range = { 0, 3 }, color = m.BLUE, stroke_width = 4 })
local parabola_label = m.Tex('y = x^2', { color = m.BLUE, font_size = 40 }):next_to(axes2:c2p(3, 9), m.LEFT)

local x = m.ValueTracker(1.5)
local dx = m.ValueTracker(0.4)
local area = m.always_redraw(function()
  return axes2:get_area_under_graph(parabola, { x_range = { 0, x:get_value() }, color = m.TEAL, fill_opacity = 0.6 })
end)
local sliver = m.always_redraw(function()
  local a, h = x:get_value(), dx:get_value()
  return axes2:get_area_under_graph(parabola, { x_range = { a, a + h }, color = m.YELLOW, fill_opacity = 0.85 })
end)
local labels = m.always_redraw(function()
  local a, h = x:get_value(), dx:get_value()
  local A = m.Tex('A(x)', { font_size = 36 }):move_to(axes2:c2p(a * 0.7, a * a * 0.22))
  local tick = m.Tex('x', { font_size = 32 }):next_to(axes2:c2p(a, 0), m.DOWN, m.SMALL_BUFF)
  local dA = m.Tex('dA', { font_size = 32, color = m.YELLOW })
    :next_to(axes2:c2p(a + h, (a + h) * (a + h)), m.RIGHT, m.SMALL_BUFF)
  return m.VGroup(A, tick, dA)
end)
local readout = m.always_redraw(function()
  local a, h = x:get_value(), dx:get_value()
  local exact = ((a + h) ^ 3 - a ^ 3) / 3
  return m.Tex(string.format('\\frac{dA}{dx} \\approx \\frac{%.4f}{%.3f} = %.3f \\quad x^2 = %.3f',
    exact, h, exact / h, a * a), { font_size = 38 }):move_to(m.vec(-5.2, 3.3, 0), m.LEFT)
end)
local result = m.Tex('\\frac{dA}{dx} = x^2', { font_size = 48, color = m.YELLOW })
  :move_to(m.vec(-5.2, 2.0, 0), m.LEFT)

scene:play(m.Create(axes2), m.Create(parabola), m.Write(parabola_label), { run_time = 1.5 })
scene:play(m.FadeIn(area), m.FadeIn(labels))
scene:play(m.FadeIn(sliver), m.FadeIn(readout))
scene:play(m.ChangeValue(dx, 0.01, { run_time = 3 }))
scene:play(m.Write(result))
scene:play(m.ChangeValue(x, 2.5, { run_time = 2.5 }))
scene:wait(1.5)

scene:install()
