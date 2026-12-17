-- Implicit differentiation
--
-- Adapted from 3Blue1Brown's "Implicit differentiation, what's going on
-- here?" (Essence of Calculus, chapter 6; scenes in _2017/eoc/chapter6.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- Four parts: the tangent to the circle x^2 + y^2 = 25 at (3, 4); a sliding
-- ladder whose ends obey the same equation; the function S = x^2 + y^2 and
-- how a small step changes it (dS = 2x dx + 2y dy); and the graph of ln x,
-- whose slope implicit differentiation finds to be 1/x.
local m = require 'manim'

local scene = m.Scene({ title = 'Implicit differentiation' })

-- The reader shows the render in a tall column and a 2D scene keeps a fixed
-- height, so the layout is stacked (figure above, formulas below) inside a
-- frame 10 units tall and about 8 wide.
local FRAME_HEIGHT = 10
function pipeline.conf(t)
  t.camera = { { time = 0, focus = { 0, 0, 0 }, yaw = 0, pitch = 0,
    radius = FRAME_HEIGHT / (2 * math.tan(math.pi / 8)) } }
end
local TEXT_TOP = -2.0
local function below(group)
  group:move_to({ 0, 0, 0 })
  group:shift({ 0, TEXT_TOP - group:get_top()[2], 0 })
  return group
end
local sqrt, atan2, cos, sin = math.sqrt, math.atan2, math.cos, math.sin

local function fmt(v, places) return m.format_number(v, places or 2) end

-- FadeOut of a fresh VGroup leaves its separately added members on screen,
-- so fade each one out.
local function fade_out(list, opts)
  local anims = {}
  for _, mob in ipairs(list) do anims[#anims + 1] = m.FadeOut(mob) end
  anims[#anims + 1] = opts or { run_time = 1 }
  scene:play(unpack(anims))
  -- Members added on their own (by LaggedStartMap, say) need removing too.
  for _, mob in ipairs(list) do scene:remove(unpack(mob:get_family())) end
end

-- Part 1: the circle and its tangent at (3, 4).
local plane = m.NumberPlane({
  x_range = { -6, 6, 1 }, y_range = { -6, 6, 1 }, x_length = 6.6, y_length = 6.6,
  background_line_style = { stroke_color = m.BLUE_E, stroke_width = 1.5, stroke_opacity = 0.8 },
})
plane:move_to({ 0, 1.45, 0 })
local function P(x, y) return plane:c2p(x, y) end
local unit = plane:get_width() / 12

local circle = m.Circle({ radius = 5 * unit, color = m.BLUE, stroke_width = 5 }):move_to(P(0, 0))
local equation = m.Tex('x^2 + y^2 = 5^2', { font_size = 40, color = m.BLUE })

local p0 = P(3, 4)
local dot = m.Dot(p0, { color = m.YELLOW })
local radius = m.Line(P(0, 0), p0, { color = m.GREY_B, stroke_width = 3 })
local dir = m.normalize(P(4, -3) - P(0, 0))
local tangent = m.Line(p0 - dir * 2.2, p0 + dir * 2.2, { color = m.YELLOW, stroke_width = 4 })
local point_label = m.Tex('(3, 4)', { font_size = 30 }):next_to(dot, m.LEFT, 0.15)

-- A small step along the tangent, drawn large, with its dx and dy legs.
local step_end = p0 + dir * 1.1
local dx_leg = m.Line(p0, { step_end[1], p0[2], 0 }, { color = m.GREEN, stroke_width = 5 })
local dy_leg = m.Line({ step_end[1], p0[2], 0 }, step_end, { color = m.RED, stroke_width = 5 })
local dx_label = m.Tex('dx', { font_size = 30, color = m.GREEN }):next_to(dx_leg, m.UP, 0.08)
local dy_label = m.Tex('dy', { font_size = 30, color = m.RED }):next_to(dy_leg, m.RIGHT, 0.08)

local steps1 = m.VGroup(
  m.Tex('2x\\,dx + 2y\\,dy = 0', { font_size = 38 }),
  m.Tex('\\frac{dy}{dx} = -\\frac{x}{y} = -\\frac{3}{4} \\text{ at } (3, 4)', { font_size = 38, color = m.YELLOW })
)
below(m.VGroup(equation, steps1.submobjects[1], steps1.submobjects[2]):arrange(m.DOWN, 0.3))

scene:play(m.Create(plane, { run_time = 1.5 }))
scene:play(m.Create(circle), m.Write(equation))
scene:play(m.FadeIn(dot, { scale = 0.5 }), m.Create(radius), m.Write(point_label))
scene:play(m.Create(tangent))
scene:play(m.Create(dx_leg), m.Create(dy_leg), m.Write(dx_label), m.Write(dy_label))
scene:play(m.LaggedStartMap(m.FadeIn, steps1, { lag_ratio = 0.5, run_time = 2 }))
scene:wait(1.5)
fade_out({ plane, circle, equation, dot, radius, tangent, point_label,
  dx_leg, dy_leg, dx_label, dy_label, steps1 })

-- Part 2: the ladder. Its top falls at 1 m/s from height 4.
local floor_y, wall_x, s = 0.7, -2.6, 0.92
local floor = m.Line({ wall_x - 0.3, floor_y, 0 }, { wall_x + 6.6, floor_y, 0 }, { color = m.GREY_B })
local wall = m.Line({ wall_x, floor_y, 0 }, { wall_x, floor_y + 4.2, 0 }, { color = m.GREY_B })
local hatch = m.VGroup()
for k = 0, 7 do
  local y = floor_y + 0.5 * k + 0.25
  hatch:add(m.Line({ wall_x - 0.25, y - 0.2, 0 }, { wall_x, y, 0 }, { color = m.GREY_D, stroke_width = 2 }))
end
local height = m.ValueTracker(4)
local function ends()
  local y = height:get_value()
  local x = sqrt(25 - y * y)
  return x, y, { wall_x + x * s, floor_y, 0 }, { wall_x, floor_y + y * s, 0 }
end
local ladder = m.always_redraw(function()
  local x, y, bottom, top = ends()
  return m.VGroup(
    m.Line(bottom, top, { color = m.LIGHT_BROWN, stroke_width = 8 }),
    m.Line({ wall_x, floor_y, 0 }, bottom, { color = m.GREEN, stroke_width = 6 }),
    m.Line({ wall_x, floor_y, 0 }, top, { color = m.RED, stroke_width = 6 }),
    m.Tex('x(t)', { font_size = 30, color = m.GREEN }):move_to({ (wall_x + bottom[1]) / 2, floor_y - 0.35, 0 }),
    m.Tex('y(t)', { font_size = 30, color = m.RED }):next_to(top, m.LEFT, 0.35):shift({ 0, -y * s / 2, 0 }),
    m.Tex('5', { font_size = 30, color = m.LIGHT_BROWN }):move_to((m.tovec(bottom) + m.tovec(top)) / 2 + m.vec(0.25, 0.25, 0))
  )
end)
local ladder_eq = m.VGroup(
  m.Tex('x(t)^2 + y(t)^2 = 5^2', { font_size = 34 }),
  m.Tex('2x\\,\\frac{dx}{dt} + 2y\\,\\frac{dy}{dt} = 0', { font_size = 34 }),
  m.Tex('\\frac{dx}{dt} = -\\frac{y}{x}\\,\\frac{dy}{dt}', { font_size = 34 })
):arrange(m.DOWN, 0.3)
below(ladder_eq):shift({ 0, 1.75, 0 })
local readout = m.always_redraw(function()
  local x, y = ends()
  return m.VGroup(
    m.Tex('x = ' .. fmt(x) .. ',\\ y = ' .. fmt(y), { font_size = 32 }),
    m.Tex('\\frac{dy}{dt} = -1,\\ \\frac{dx}{dt} = ' .. fmt(y / x), { font_size = 32, color = m.YELLOW })
  ):arrange(m.DOWN, 0.3):next_to(ladder_eq, m.DOWN, 0.4)
end)

scene:play(m.Create(floor), m.Create(wall), m.FadeIn(hatch))
scene:play(m.FadeIn(ladder))
scene:play(m.Write(ladder_eq, { run_time = 2 }))
scene:play(m.FadeIn(readout))
scene:wait(1)
scene:play(m.ChangeValue(height, 1, { run_time = 3, rate_func = m.linear }))
scene:wait(0.5)
scene:play(m.ChangeValue(height, 4, { run_time = 1 }))
scene:wait(1)
fade_out({ floor, wall, hatch, ladder, ladder_eq, readout })

-- Part 3: S(x, y) = x^2 + y^2 and the change a step makes to it.
scene:play(m.FadeIn(plane), m.FadeIn(circle), m.FadeIn(dot))
local levels = m.VGroup()
for _, r2 in ipairs({ 9, 16, 36 }) do
  levels:add(m.Circle({ radius = sqrt(r2) * unit, color = m.BLUE_B, stroke_width = 2, stroke_opacity = 0.5 }):move_to(P(0, 0)))
end
local s_def = m.Tex('S(x, y) = x^2 + y^2', { font_size = 36, color = m.BLUE })
local ds_def = m.Tex('dS = 2x\\,dx + 2y\\,dy', { font_size = 36 })
below(m.VGroup(s_def, ds_def):arrange(m.DOWN, 0.3))
local angle = m.ValueTracker(0)
local step_len = 1.5
local step = m.always_redraw(function()
  local a = angle:get_value()
  local c, sn = cos(a), sin(a)
  local ds = 6 * c + 8 * sn
  local color = math.abs(ds) < 0.6 and m.YELLOW or (ds > 0 and m.RED or m.GREEN)
  local tip = p0 + m.vec(c, sn, 0) * step_len
  local h = 0.02
  return m.VGroup(
    m.Arrow(p0, tip, { buff = 0, color = color, stroke_width = 5 }),
    m.Tex('dS \\approx 6(' .. fmt(h * c, 3) .. ') + 8(' .. fmt(h * sn, 3) .. ') = ' .. fmt(2 * 3 * h * c + 2 * 4 * h * sn, 3),
      { font_size = 32, color = color }):move_to({ 0, TEXT_TOP - 1.75, 0 })
  )
end)
local tangent_note = m.Tex('dS = 0 \\iff \\text{step along the tangent}', { font_size = 32, color = m.YELLOW })
tangent_note:move_to({ 0, TEXT_TOP - 2.55, 0 })

scene:play(m.Create(levels), m.Write(s_def))
scene:play(m.Write(ds_def))
scene:play(m.FadeIn(step))
scene:play(m.ChangeValue(angle, 2 * math.pi, { run_time = 6, rate_func = m.linear }))
scene:play(m.ChangeValue(angle, 2 * math.pi + atan2(-3, 4), { run_time = 1.5 }))
scene:play(m.Create(tangent), m.Write(tangent_note))
scene:wait(1.5)
fade_out({ plane, circle, dot, levels, s_def, ds_def, step, tangent, tangent_note })

-- Part 4: the slope of y = ln x.
local axes = m.Axes({ x_range = { 0, 8, 1 }, y_range = { -3, 3, 1 }, x_length = 7, y_length = 5.6,
  axis_config = { include_numbers = true, font_size = 22 } })
axes:move_to({ -0.15, 1.9, 0 })
local ln_graph = axes:plot(math.log, { x_range = { 0.05, 8 }, color = m.BLUE, stroke_width = 5, samples = 200 })
local ln_label = m.Tex('y = \\ln x', { font_size = 36, color = m.BLUE }):move_to(axes:c2p(6.2, 2.7))
local ln_steps = m.VGroup(
  m.Tex('e^y = x \\;\\Rightarrow\\; e^y\\,dy = dx', { font_size = 36 }),
  m.Tex('\\frac{dy}{dx} = \\frac{1}{e^y} = \\frac{1}{x}', { font_size = 36, color = m.YELLOW })
):arrange(m.DOWN, 0.35)
below(ln_steps)
local xt = m.ValueTracker(1)
local ln_tangent = m.always_redraw(function()
  local x = xt:get_value()
  local y = math.log(x)
  local p = axes:c2p(x, y)
  local d = m.normalize(axes:c2p(x + 1, y + 1 / x) - axes:c2p(x, y))
  return m.VGroup(
    m.Line(p - d * 2, p + d * 2, { color = m.YELLOW, stroke_width = 4 }),
    m.Dot(p, { color = m.YELLOW }),
    m.Tex('x = ' .. fmt(x) .. ',\\ \\text{slope} = ' .. fmt(1 / x, 3), { font_size = 34, color = m.YELLOW })
      :next_to(ln_steps, m.DOWN, 0.45)
  )
end)

scene:play(m.Create(axes), m.Create(ln_graph), m.Write(ln_label))
scene:play(m.LaggedStartMap(m.FadeIn, ln_steps, { lag_ratio = 0.5, run_time = 2 }))
scene:play(m.FadeIn(ln_tangent))
scene:play(m.ChangeValue(xt, 0.4, { run_time = 2 }))
scene:play(m.ChangeValue(xt, 6, { run_time = 4 }))
scene:play(m.ChangeValue(xt, 2, { run_time = 2 }))
scene:wait(1.5)

scene:install()
