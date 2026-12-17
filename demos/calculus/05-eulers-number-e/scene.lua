-- What's so special about Euler's number e?
--
-- Adapted from 3Blue1Brown's "What's so special about Euler's number e?"
-- (Essence of Calculus, chapter 5; scenes in _2017/eoc/chapter5.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- The graph of a^t with its tangent at t0. For every base the slope is the
-- height times a constant, (a^dt - 1)/dt in the limit: 0.693 for 2, 1.099
-- for 3. The slope triangle with run 1 has rise equal to the slope; turning
-- the base up to e = 2.718... makes that rise equal to the height. Finally
-- 2^t is redrawn as e^((ln 2) t).
local m = require 'manim'

local scene = m.Scene({ title = "What's so special about Euler's number e?" })
local E = math.exp(1)

-- Everything stays inside x = -5.3 .. 5.3, the part of the frame a 4:3 figure shows.
local LEFT_EDGE = -5.1

local axes = m.Axes({
  x_range = { -1, 3, 1 }, y_range = { 0, 10, 2 }, x_length = 5.8, y_length = 6.2,
  axis_config = { include_tip = false },
})
axes:move_to(m.vec(-2.1, -0.45, 0))
axes.x_axis:add_numbers({ -1, 1, 2, 3 }, { font_size = 26 })
axes.y_axis:add_numbers({ 2, 4, 6, 8, 10 }, { font_size = 26, direction = m.LEFT })
local t_label = m.Tex('t', { font_size = 34 }):next_to(axes:c2p(3, 0), m.UP + m.RIGHT, 0.1)

local base = m.ValueTracker(2)
local t0 = m.ValueTracker(1)
local show_triangle = m.ValueTracker(0)

--- The tangent line to y = a^t at t, cut to the axes' box.
local function tangent(a, t)
  local y, k = a ^ t, a ^ t * math.log(a)
  local function y_at(s) return y + k * (s - t) end
  local lo, hi = -1, 3
  if k > 0 then
    lo = math.max(lo, t + (0 - y) / k)
    hi = math.min(hi, t + (10 - y) / k)
  end
  return m.Line(axes:c2p(lo, y_at(lo)), axes:c2p(hi, y_at(hi)), { color = m.YELLOW, stroke_width = 4 })
end

local graph = m.always_redraw(function()
  local a = base:get_value()
  local top = math.log(10) / math.log(a)
  return axes:plot(function(t) return a ^ t end, { x_range = { -1, math.min(3, top) }, color = m.BLUE,
    stroke_width = 5, samples = 60 })
end)
local graph_label = m.always_redraw(function()
  local a = base:get_value()
  local text = string.format('%.2f^t', a)
  if math.abs(a - E) < 1e-3 then
    text = 'e^t'
  elseif math.abs(a - math.floor(a + 0.5)) < 1e-3 then
    text = string.format('%d^t', math.floor(a + 0.5))
  end
  return m.Tex(text, { font_size = 40, color = m.BLUE }):move_to(axes:c2p(0.2, 9.2), m.LEFT)
end)
local at_point = m.always_redraw(function()
  local a, t = base:get_value(), t0:get_value()
  local y, k = a ^ t, a ^ t * math.log(a)
  local p = axes:c2p(t, y)
  local g = m.VGroup(
    tangent(a, t),
    m.Line(axes:c2p(t, 0), p, { color = m.GREEN, stroke_width = 5 }),
    m.Dot(p, { color = m.YELLOW, radius = 0.08 })
  )
  local tri = show_triangle:get_value()
  if tri > 0.01 then
    -- Run 1 to the left of the point, rise = slope.
    local q = axes:c2p(t - 1, y - k)
    local r = axes:c2p(t, y - k)
    g:add(m.Line(q, r, { color = m.GREY_A, stroke_width = 3 }):set_opacity(tri))
    g:add(m.Line(r, p, { color = m.RED, stroke_width = 6 }):set_opacity(tri))
    g:add(m.Tex('1', { font_size = 28 }):next_to((q + r) / 2, m.UP, 0.08):set_opacity(tri))
    g:add(m.Tex('\\text{slope}', { font_size = 26, color = m.RED }):next_to((r + p) / 2, m.RIGHT, 0.12)
      :set_opacity(tri))
  end
  return g
end)
local readout = m.always_redraw(function()
  local a, t = base:get_value(), t0:get_value()
  local y, k = a ^ t, a ^ t * math.log(a)
  local dt = 0.001
  local rows = m.VGroup(
    m.Tex(string.format('a = %.4f', a), { font_size = 32 }),
    m.Tex(string.format('t = %.2f', t), { font_size = 32 }),
    m.Tex(string.format('\\text{height } a^t = %.3f', y), { font_size = 32, color = m.GREEN }),
    m.Tex(string.format('\\text{slope} = %.3f', k), { font_size = 32, color = m.YELLOW }),
    m.Tex(string.format('\\frac{\\text{slope}}{\\text{height}} = %.4f', k / y), { font_size = 32 }),
    m.Tex(string.format('\\frac{a^{dt} - 1}{dt} = %.4f', (a ^ dt - 1) / dt), { font_size = 30, color = m.GREY_A }),
    m.Tex('(dt = 0.001)', { font_size = 24, color = m.GREY_B })
  )
  return rows:arrange(m.DOWN, 0.2, { aligned_edge = m.LEFT }):move_to(m.vec(1.6, 1.25, 0), m.LEFT)
end)

scene:play(m.Create(axes), m.Write(t_label), { run_time = 1.5 })
scene:play(m.Create(graph), m.FadeIn(graph_label), { run_time = 1.5 })
scene:play(m.FadeIn(at_point), m.FadeIn(readout))
scene:wait(1)
-- The ratio stays put as the point moves: slope proportional to height.
scene:play(m.ChangeValue(t0, 2.6, { run_time = 3 }))
scene:play(m.ChangeValue(t0, -0.5, { run_time = 3 }))
scene:play(m.ChangeValue(t0, 1.5, { run_time = 2 }))
scene:wait(1)
-- Base 3.
scene:play(m.ChangeValue(base, 3, { run_time = 2.5 }))
scene:play(m.ChangeValue(t0, 0.5, { run_time = 2 }))
scene:wait(1)
-- The slope triangle, then the base that makes the slope equal the height.
scene:play(m.ChangeValue(show_triangle, 1))
scene:play(m.ChangeValue(base, 2, { run_time = 2 }))
scene:wait(0.5)
scene:play(m.ChangeValue(base, E, { run_time = 3 }))
local e_label = m.Tex('e = 2.71828\\ldots', { font_size = 40, color = m.YELLOW }):move_to(m.vec(1.6, -2.0, 0), m.LEFT)
local e_rule = m.Tex('\\frac{d}{dt} e^t = e^t', { font_size = 40, color = m.YELLOW })
  :next_to(e_label, m.DOWN, m.MED_LARGE_BUFF):align_to(e_label, m.LEFT)
scene:play(m.Write(e_label))
scene:play(m.Write(e_rule))
scene:play(m.ChangeValue(t0, 1.6, { run_time = 2.5 }))
scene:wait(1)

-- Every exponential is e to a multiple of t.
local rewrite = m.Tex('2^t = e^{(\\ln 2)\\, t}', { font_size = 38, color = m.BLUE })
  :move_to(m.vec(1.6, -2.0, 0), m.LEFT)
local rewrite_rule = m.Tex('\\frac{d}{dt} 2^t = (\\ln 2)\\, 2^t', { font_size = 38, color = m.BLUE })
  :next_to(rewrite, m.DOWN, m.MED_LARGE_BUFF):align_to(rewrite, m.LEFT)
scene:play(m.FadeOut(e_label), m.FadeOut(e_rule), m.ChangeValue(show_triangle, 0))
scene:play(m.ChangeValue(base, 2, { run_time = 2 }), m.Write(rewrite))
scene:play(m.Write(rewrite_rule))
scene:wait(2)

scene:install()
