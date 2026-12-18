-- Abstract vector spaces
--
-- Adapted from 3Blue1Brown's "Abstract vector spaces" (Essence of Linear
-- Algebra, chapter 16; scenes in _2016/eola/chapter11.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- Functions add and scale point by point, like coordinates. Then
-- polynomials of degree at most 3 in the basis 1, x, x^2, x^3: the
-- derivative is linear and its matrix sends the coefficients of
-- p = 2 + x + 3x^2 - x^3 to those of p' = 1 + 6x - 3x^2.

local m = require 'manim'
--- `mob` on a dark backing, drawn over the plots and grids added later.
local function boxed(mob, buff)
  return mob:add_background_rectangle({ buff = buff or 0.15, fill_opacity = 0.85 }):set_z_index(10)
end

local F, G, SUM = m.BLUE, m.YELLOW, m.GREEN
local scene = m.Scene({ title = 'Abstract vector spaces' })

-- Part 1: adding and scaling functions.
local axes = m.Axes({ x_range = { -4, 4, 1 }, y_range = { -3, 3, 1 }, x_length = 9, y_length = 5.4 })
axes:shift(m.DOWN * 0.5)
local function f(x) return 1 + 0.6 * math.sin(1.4 * x) end
local function g(x) return 0.06 * x * x * x - 0.4 * x end
local gf = axes:plot(f, { color = F, x_range = { -4, 4 } })
local gg = axes:plot(g, { color = G, x_range = { -4, 4 } })
local f_tag = m.Tex('f', { color = F, font_size = 40 }):next_to(axes:c2p(-3.6, f(-3.6)), m.UP, 0.15)
local g_tag = m.Tex('g', { color = G, font_size = 40 }):next_to(axes:c2p(-3.6, g(-3.6)), m.DOWN, 0.15)

-- f + g grows from f as the yellow sample bars are stacked on it.
local stack = m.ValueTracker(0)
local xs = {}
for i = -7, 7 do xs[#xs + 1] = i * 0.5 end
local bars = m.always_redraw(function()
  local a = stack:get_value()
  local grp = m.VGroup()
  for _, x in ipairs(xs) do
    -- g(x) drawn from the x axis (a = 0) up to standing on f (a = 1).
    local y0 = a * f(x)
    grp:add(m.Line(axes:c2p(x, y0), axes:c2p(x, y0 + g(x)), { color = G, stroke_width = 4 }))
  end
  return grp
end)
local gsum = axes:plot(function(x) return f(x) + g(x) end, { color = SUM, x_range = { -4, 4 } })
local sum_tag = boxed(m.Tex('(f + g)(x) = f(x) + g(x)', { color = SUM, font_size = 36 }))
sum_tag:to_corner(m.UL, 0.3)
local scale_tag = boxed(m.Tex('(2f)(x) = 2 f(x)', { color = F, font_size = 36 }))
scale_tag:to_corner(m.UR, 0.3)
local g2f = axes:plot(function(x) return 2 * f(x) end, { color = F, x_range = { -4, 4 } })

-- Part 2: the derivative on polynomials as a matrix.
local P_COLOR, D_COLOR = m.TEAL, m.PINK
local paxes = m.Axes({ x_range = { -1, 3.2, 1 }, y_range = { -9, 9, 3 }, x_length = 3.4, y_length = 4.6 })
paxes:move_to(m.vec(-3.5, -1.2, 0))
local function p(x) return 2 + x + 3 * x * x - x * x * x end
local function dp(x) return 1 + 6 * x - 3 * x * x end
local gp = paxes:plot(p, { color = P_COLOR, x_range = { -1, 3.2 } })
local gdp = paxes:plot(dp, { color = D_COLOR, x_range = { -1, 3.2 } })
local p_tag = m.Tex('p(x) = 2 + x + 3x^2 - x^3', { color = P_COLOR, font_size = 32 })
local dp_tag = m.Tex("p'(x) = 1 + 6x - 3x^2", { color = D_COLOR, font_size = 32 })
local tags = boxed(m.VGroup(p_tag, dp_tag):arrange(m.DOWN, 0.15, { aligned_edge = m.LEFT }))
tags:to_corner(m.UL, 0.3)

local basis = boxed(m.VGroup(
  m.Text('basis', { font_size = 30, color = m.GREY_A }),
  m.Tex('1,\\; x,\\; x^2,\\; x^3', { font_size = 34 })
):arrange(m.RIGHT, 0.25))
basis:to_corner(m.UR, 0.3)
local COMPACT = { font_size = 34, h_buff = 0.8, v_buff = 0.75 }
local dmat = m.Matrix({ { 0, 1, 0, 0 }, { 0, 0, 2, 0 }, { 0, 0, 0, 3 }, { 0, 0, 0, 0 } }, COMPACT)
for i = 1, 3 do dmat:get_mob_matrix()[i][i + 1]:set_color(D_COLOR) end
local vin = m.Matrix({ 2, 1, 3, -1 }, COMPACT):set_column_colors(P_COLOR)
local vout = m.Matrix({ 1, 6, -3, 0 }, COMPACT):set_column_colors(D_COLOR)
local eq = m.VGroup(m.Tex('\\frac{d}{dx}', { font_size = 36 }), dmat, vin, m.Tex('=', { font_size = 36 }), vout)
  :arrange(m.RIGHT, 0.15)
local avail = 5.1 - (-1.4)
if eq:get_width() > avail then eq:scale(avail / eq:get_width()) end
eq:move_to(m.vec((5.1 + -1.4) / 2, -0.4, 0))
-- One column read out: the derivative of x^2.
local col_box = m.SurroundingRectangle(dmat:get_columns()[3], { color = m.YELLOW, buff = 0.08 })
local head = m.Tex("\\tfrac{d}{dx} x^2", { font_size = 28, color = m.YELLOW })
head:next_to(col_box, m.UP, 0.12)
local note = boxed(m.Tex('\\tfrac{d}{dx} x^2 = 2x = 0\\cdot 1 + 2\\cdot x + 0\\cdot x^2 + 0\\cdot x^3', { font_size = 30 }))
note:to_corner(m.DR, 0.3)

-- 0-4: two functions.
scene:play(m.Create(axes, { run_time = 1 }))
scene:play(m.Create(gf), m.Create(gg), m.FadeIn(f_tag), m.FadeIn(g_tag), { run_time = 1.5 })
scene:wait(0.5)
-- 3-10: their sum, point by point.
scene:play(m.FadeIn(bars), m.FadeIn(sum_tag))
scene:play(m.ChangeValue(stack, 1, { run_time = 2.5 }))
scene:play(m.Create(gsum, { run_time = 1.5 }))
scene:play(m.FadeOut(bars, { run_time = 0.5 }))
-- 10-13: scaling.
scene:play(m.FadeIn(scale_tag), m.TransformFromCopy(gf, g2f, { run_time = 1.5 }))
scene:wait(1)
-- 13-14: to polynomials.
scene:play(m.FadeOut(axes), m.FadeOut(gf), m.FadeOut(gg), m.FadeOut(gsum), m.FadeOut(g2f), m.FadeOut(f_tag),
  m.FadeOut(g_tag), m.FadeOut(sum_tag), m.FadeOut(scale_tag), { run_time = 0.8 })
-- 14-19: p and p'.
scene:play(m.Create(paxes, { run_time = 1 }), m.FadeIn(basis))
scene:play(m.Create(gp), m.FadeIn(p_tag))
scene:play(m.Create(gdp), m.FadeIn(dp_tag))
-- 19-24: the matrix.
scene:play(m.FadeIn(eq:get(1)), m.FadeIn(eq:get(2)), { run_time = 1.2 })
scene:play(m.FadeIn(eq:get(3)))
scene:play(m.FadeIn(eq:get(4)), m.FadeIn(eq:get(5)))
-- 24-30: reading a column.
scene:play(m.Create(col_box), m.FadeIn(head))
scene:play(m.FadeIn(note, { shift = m.UP * 0.2 }))
scene:wait(3)

scene:install()
