-- Visualizing the chain rule and product rule
--
-- Adapted from 3Blue1Brown's "Visualizing the chain rule and product rule"
-- (Essence of Calculus, chapter 4; scenes in _2017/eoc/chapter4.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- Part one: f(x) = sin(x) x^2 as the area of a box of width sin(x) and
-- height x^2. Nudging x adds a strip on the side, d(sin x) * x^2, a strip on
-- top, sin(x) * d(x^2), and a corner too small to matter. Part two:
-- sin(x^2) as three number lines, x -> x^2 -> sin(x^2); a nudge dx on the
-- first line is stretched by 2x on the second and by cos(x^2) on the third.
local m = require 'manim'

local scene = m.Scene({ title = 'Visualizing the chain rule and product rule' })

--- FadeOut for each mobject, then the options (a FadeOut of a new group
--- would leave members added one by one on screen).
local function fade_out(list, opts)
  local anims = {}
  for i, mob in ipairs(list) do anims[i] = m.FadeOut(mob) end
  anims[#anims + 1] = opts or { run_time = 1 }
  return unpack(anims)
end

-- Everything stays inside x = -5.3 .. 5.3, the part of the frame a 4:3 figure shows.
local LEFT_EDGE = -5.1

-- Part 1: the product. Width sin(x) at 4 units per unit, height x^2 at 1.6.
local WX, HY = 4, 1.6
local o = m.vec(-4.6, -3.2, 0)
local x = m.ValueTracker(1)
local dx = m.ValueTracker(0)

local slider = m.NumberLine({ x_range = { 0, 2, 0.5 }, length = 4.4, include_tip = false, color = m.GREY_B })
slider:move_to(m.vec(2.6, -3.0, 0))
slider:add_numbers({ 0, 0.5, 1, 1.5, 2 }, { font_size = 22 })
local slider_label = m.Tex('x', { font_size = 32 }):next_to(slider, m.LEFT, m.SMALL_BUFF)

local function box_rect(x0, y0, x1, y1, color, op)
  return m.Polygon(o + m.vec(x0 * WX, y0 * HY, 0), o + m.vec(x1 * WX, y0 * HY, 0), o + m.vec(x1 * WX, y1 * HY, 0),
    o + m.vec(x0 * WX, y1 * HY, 0), { color = color, fill_color = color, fill_opacity = op, stroke_width = 2 })
end

local product = m.always_redraw(function()
  local a, h = x:get_value(), dx:get_value()
  local w, ht = math.sin(a), a * a
  local w2, ht2 = math.sin(a + h), (a + h) * (a + h)
  local g = m.VGroup(box_rect(0, 0, w, ht, m.BLUE, 0.75))
  g:add(m.Tex('\\sin(x)', { font_size = 30, color = m.GREEN }):move_to(o + m.vec(w * WX / 2, -0.3, 0)))
  g:add(m.Tex('x^2', { font_size = 30, color = m.RED }):move_to(o + m.vec(-0.05, ht * HY / 2, 0), m.RIGHT))
  if h > 1e-3 then
    g:add(box_rect(w, 0, w2, ht, m.GREEN, 0.85))
    g:add(box_rect(0, ht, w, ht2, m.RED, 0.85))
    g:add(box_rect(w, ht, w2, ht2, m.GREY_B, 0.85))
  end
  -- The slider's handle.
  g:add(m.Triangle({ color = m.YELLOW, fill_opacity = 1, stroke_width = 0 }):scale(0.12):rotate(math.pi)
    :move_to(slider:n2p(a) + m.vec(0, 0.2, 0)))
  if h > 1e-3 then
    g:add(m.Line(slider:n2p(a), slider:n2p(a + h), { color = m.YELLOW, stroke_width = 6 }))
  end
  return g
end)
local product_eq = m.VGroup(
  m.Tex('f(x) = \\sin(x)\\, x^2', { font_size = 38 }),
  m.Tex('df \\approx \\sin(x)\\, d(x^2) + x^2\\, d(\\sin x)', { font_size = 34 }),
  m.Tex('\\frac{df}{dx} = \\sin(x)\\, 2x + x^2 \\cos(x)', { font_size = 34, color = m.YELLOW })
):arrange(m.DOWN, 0.3, { aligned_edge = m.LEFT }):move_to(m.vec(LEFT_EDGE, 2.6, 0), m.LEFT)
local readout = m.always_redraw(function()
  local a, h = x:get_value(), dx:get_value()
  local exact = math.sin(a + h) * (a + h) ^ 2 - math.sin(a) * a * a
  local top = math.sin(a) * ((a + h) ^ 2 - a * a)
  local side = a * a * (math.sin(a + h) - math.sin(a))
  local g = m.VGroup(
    m.Tex(string.format('x = %.2f,\\; dx = %.2f', a, h), { font_size = 30 }),
    m.Tex(string.format('\\text{top} = %.4f', top), { font_size = 30, color = m.RED }),
    m.Tex(string.format('\\text{side} = %.4f', side), { font_size = 30, color = m.GREEN }),
    m.Tex(string.format('df = %.4f', exact), { font_size = 30 })
  ):arrange(m.DOWN, 0.18, { aligned_edge = m.LEFT })
  return g:move_to(m.vec(1.6, -0.6, 0), m.LEFT)
end)

scene:play(m.Create(slider), m.Write(slider_label), m.FadeIn(product), m.Write(product_eq:get(1)), { run_time = 1.5 })
scene:play(m.ChangeValue(x, 1.6, { run_time = 2 }))
scene:play(m.ChangeValue(x, 1, { run_time = 2 }))
scene:play(m.ChangeValue(dx, 0.15, { run_time = 1.5 }), m.FadeIn(readout))
scene:play(m.Write(product_eq:get(2)))
scene:wait(1.5)
scene:play(m.Write(product_eq:get(3)))
scene:play(m.ChangeValue(dx, 0.02, { run_time = 2 }))
scene:wait(1)
scene:play(fade_out({ product, readout, slider, slider_label, product_eq:get(1), product_eq:get(2), product_eq:get(3) }))

-- Part 2: the composition, as three number lines.
local L = 8.6
local X0 = -3.9
local function line(lo, hi, step, y, numbers)
  local nl = m.NumberLine({ x_range = { lo, hi, step }, length = L, include_tip = false, color = m.GREY_B })
  nl:move_to(m.vec(X0 + L / 2, y, 0))
  nl:add_numbers(numbers, { font_size = 22 })
  return nl
end
local lx = line(0, 3, 0.5, 1.6, { 0, 1, 2, 3 })
local lu = line(0, 9, 1, -0.4, { 0, 1, 2, 3, 4, 5, 6, 7, 8, 9 })
local ly = line(-1, 1, 0.25, -2.4, { -1, -0.5, 0, 0.5, 1 })
local names = m.VGroup(
  m.Tex('x', { font_size = 34 }):next_to(lx:n2p(0), m.UP + m.LEFT, 0.15),
  m.Tex('x^2', { font_size = 34, color = m.RED }):next_to(lu:n2p(0), m.UP + m.LEFT, 0.15),
  m.Tex('\\sin(x^2)', { font_size = 34, color = m.GREEN }):move_to(ly:n2p(-1) + m.vec(-0.1, 0.45, 0), m.LEFT)
)
local cx = m.ValueTracker(1.5)
local cdx = m.ValueTracker(0)
local chain = m.always_redraw(function()
  local a, h = cx:get_value(), cdx:get_value()
  local u, u2 = a * a, (a + h) * (a + h)
  local y, y2 = math.sin(u), math.sin(u2)
  local g = m.VGroup(
    m.Dot(lx:n2p(a), { color = m.YELLOW, radius = 0.08 }),
    m.Dot(lu:n2p(u), { color = m.YELLOW, radius = 0.08 }),
    m.Dot(ly:n2p(y), { color = m.YELLOW, radius = 0.08 }),
    m.Arrow(lx:n2p(a) + m.vec(0, -0.45, 0), lu:n2p(u) + m.vec(0, 0.45, 0),
      { color = m.GREY_A, stroke_width = 3, buff = 0, tip_length = 0.18 }),
    m.Arrow(lu:n2p(u) + m.vec(0, -0.5, 0), ly:n2p(y) + m.vec(0, 0.45, 0),
      { color = m.GREY_A, stroke_width = 3, buff = 0, tip_length = 0.18 })
  )
  if h > 1e-3 then
    local fade = math.min(1, (h - 0.03) / 0.05)
    g:add(m.Line(lx:n2p(a), lx:n2p(a + h), { color = m.YELLOW, stroke_width = 8 }))
    g:add(m.Line(lu:n2p(u), lu:n2p(u2), { color = m.RED, stroke_width = 8 }))
    g:add(m.Line(ly:n2p(y), ly:n2p(y2), { color = m.GREEN, stroke_width = 8 }))
    if fade > 0 then
      g:add(m.Tex('dx', { font_size = 28, color = m.YELLOW }):next_to(lx:n2p(a + h / 2), m.DOWN, 0.3):set_opacity(fade))
      g:add(m.Tex('d(x^2)', { font_size = 28, color = m.RED }):next_to(lu:n2p(u2), m.UR, 0.08):set_opacity(fade))
      g:add(m.Tex('d(\\sin(x^2))', { font_size = 28, color = m.GREEN }):next_to(ly:n2p((y + y2) / 2), m.DOWN, 0.5)
        :set_opacity(fade))
    end
  end
  return g
end)
local chain_readout = m.always_redraw(function()
  local a, h = cx:get_value(), cdx:get_value()
  local u = a * a
  local top = m.VGroup(m.Tex(string.format('x = %.2f', a), { font_size = 30 }))
  if h > 1e-3 then
    top:add(m.Tex(string.format('dx = %.3f', h), { font_size = 30, color = m.YELLOW }))
  end
  local rows = m.VGroup(top:arrange(m.RIGHT, 0.5))
  if h > 1e-3 then
    rows:add(m.VGroup(
      m.Tex(string.format('\\frac{d(\\sin(x^2))}{dx} = %.3f', (math.sin((a + h) ^ 2) - math.sin(u)) / h),
        { font_size = 30, color = m.GREEN }),
      m.Tex(string.format('\\cos(x^2)\\,2x = %.3f', math.cos(u) * 2 * a), { font_size = 30, color = m.BLUE })
    ):arrange(m.RIGHT, 0.5))
  end
  return rows:arrange(m.DOWN, 0.2, { aligned_edge = m.LEFT }):move_to(m.vec(LEFT_EDGE, 3.15, 0), m.LEFT)
end)
local chain_rule = m.Tex('\\frac{d}{dx}\\sin(x^2) = \\cos(x^2) \\cdot 2x', { font_size = 38, color = m.YELLOW })
  :move_to(m.vec(LEFT_EDGE, -3.4, 0), m.LEFT)

scene:play(m.Create(lx), m.Create(lu), m.Create(ly), m.Write(names), { run_time = 1.5 })
scene:play(m.FadeIn(chain), m.FadeIn(chain_readout))
scene:play(m.ChangeValue(cx, 2.2, { run_time = 2.5 }))
scene:play(m.ChangeValue(cx, 1.5, { run_time = 2 }))
scene:play(m.ChangeValue(cdx, 0.1, { run_time = 1.5 }))
scene:wait(2)
scene:play(m.Write(chain_rule))
scene:play(m.ChangeValue(cdx, 0.005, { run_time = 2.5 }))
scene:play(m.ChangeValue(cx, 0.8, { run_time = 3 }))
scene:wait(1.5)

scene:install()
