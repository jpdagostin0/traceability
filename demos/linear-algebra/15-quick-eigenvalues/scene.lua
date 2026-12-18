-- A quick trick for computing eigenvalues
--
-- Adapted from 3Blue1Brown's "A quick trick for computing eigenvalues"
-- (Essence of Linear Algebra, chapter 15; scenes in _2021/quick_eigen.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- A = [[8, 4], [2, 6]]: the mean of the eigenvalues is m = (8 + 6) / 2 = 7
-- and their product is p = det A = 40. Two numbers 7 - d and 7 + d multiply
-- to 49 - d^2, so d^2 = 9 and the eigenvalues are 4 and 10. A square of side
-- m cut and rearranged shows m^2 = p + d^2.

local m = require 'manim'
--- `mob` on a dark backing, drawn over the plots and grids added later.
local function boxed(mob, buff)
  return mob:add_background_rectangle({ buff = buff or 0.15, fill_opacity = 0.85 }):set_z_index(10)
end

local MEAN, PROD, DIST = m.YELLOW, m.TEAL, m.PINK
local scene = m.Scene({ title = 'A quick trick for eigenvalues' })

-- The matrix with its diagonal highlighted, and the two facts.
local matrix = m.Matrix({ { 8, 4 }, { 2, 6 } }, { font_size = 40, h_buff = 1 })
local cells = matrix:get_mob_matrix()
cells[1][1]:set_color(MEAN)
cells[2][2]:set_color(MEAN)
local mat_row = m.VGroup(m.Tex('A =', { font_size = 40 }), matrix):arrange(m.RIGHT, 0.12)
local fact_m = m.Tex('m = \\frac{8 + 6}{2} = 7', { font_size = 38, color = MEAN })
local fact_p = m.Tex('p = \\det A = 48 - 8 = 40', { font_size = 38, color = PROD })
local facts = boxed(m.VGroup(mat_row, fact_m, fact_p):arrange(m.DOWN, 0.3, { aligned_edge = m.LEFT }))
facts:to_corner(m.UL, 0.3)

-- A number line from 0 to 12.
local unit = 0.72
local origin_x = -4.3
local line_y = -2.4
local nl = m.NumberLine({ x_range = { 0, 12, 1 }, length = 12 * unit, include_numbers = true, font_size = 26 })
nl:move_to(m.vec(origin_x + 6 * unit, line_y, 0))
local function at(x) return m.vec(origin_x + x * unit, line_y, 0) end

local spread = m.ValueTracker(0)
local dots = m.always_redraw(function()
  local dd = spread:get_value()
  local g = m.VGroup()
  if dd > 0 then
    g:add(m.Line(at(7 - dd) + m.UP * 0.35, at(7 + dd) + m.UP * 0.35, { color = DIST, stroke_width = 3 }))
    g:add(m.Dot(at(7 - dd), { color = m.WHITE, radius = 0.1 }))
    g:add(m.Dot(at(7 + dd), { color = m.WHITE, radius = 0.1 }))
  end
  g:add(m.Dot(at(7), { color = MEAN, radius = 0.11 }))
  return g
end)
local m_tag = m.Tex('m', { color = MEAN, font_size = 36 }):next_to(at(7), m.DOWN, 0.55)
local l1_tag = m.Tex('\\lambda_1 = m - d', { font_size = 32 }):next_to(at(4), m.UP, 0.85)
local l2_tag = m.Tex('\\lambda_2 = m + d', { font_size = 32 }):next_to(at(10), m.UP, 0.85)
local d_tag = m.Tex('d', { color = DIST, font_size = 32 }):next_to(at(8.5) + m.UP * 0.35, m.UP, 0.08)
local product = boxed(m.Tex('\\lambda_1 \\lambda_2 = (m - d)(m + d) = m^2 - d^2', { font_size = 38 }))
product:move_to(m.vec(0.2, -0.2, 0))

-- The picture of m^2 = p + d^2: unit squares of side s.
local s = 0.4
local o = m.vec(-1.0, -3.4, 0)
local function rect(x0, y0, x1, y1, color, opacity)
  return m.Polygon(o + m.vec(x0 * s, y0 * s, 0), o + m.vec(x1 * s, y0 * s, 0),
    o + m.vec(x1 * s, y1 * s, 0), o + m.vec(x0 * s, y1 * s, 0),
    { color = color, fill_color = color, fill_opacity = opacity or 0.5, stroke_width = 3 })
end
local big = rect(0, 0, 7, 7, MEAN, 0.25)
local big_tag = m.Tex('m^2 = 49', { color = MEAN, font_size = 36 }):move_to(o + m.vec(3.5 * s, 3.5 * s, 0))
local base = rect(0, 0, 7, 4, PROD, 0.45)
local strip = rect(0, 4, 4, 7, PROD, 0.45)
local corner_sq = rect(4, 4, 7, 7, DIST, 0.55)
local moved = rect(7, 0, 10, 4, PROD, 0.45)
local rect_tag = m.Tex('\\lambda_1 \\lambda_2 = 4 \\cdot 10 = p', { color = m.WHITE, font_size = 32 })
rect_tag:move_to(o + m.vec(5 * s, 2 * s, 0))
local d_sq_tag = m.Tex('d^2 = 9', { color = m.WHITE, font_size = 32 }):move_to(o + m.vec(5.5 * s, 5.5 * s, 0))
local side_m = m.Tex('m', { color = MEAN, font_size = 32 }):next_to(o + m.vec(0, 3.5 * s, 0), m.LEFT, 0.1)
local side_d = m.Tex('d', { color = DIST, font_size = 32 }):next_to(o + m.vec(5.5 * s, 7 * s, 0), m.UP, 0.1)
local width_tag = m.Tex('m + d', { font_size = 30 }):next_to(o + m.vec(5 * s, 0, 0), m.DOWN, 0.1)
local height_tag = m.Tex('m - d', { font_size = 30 }):next_to(o + m.vec(10 * s, 2 * s, 0), m.RIGHT, 0.1)

local formula = boxed(m.VGroup(
  m.Tex('\\lambda = m \\pm \\sqrt{m^2 - p}', { font_size = 44 }),
  m.Tex('= 7 \\pm \\sqrt{49 - 40} = 7 \\pm 3', { font_size = 38 })
):arrange(m.DOWN, 0.25, { aligned_edge = m.LEFT }))
formula:to_corner(m.UR, 0.3)

-- 0-5: the matrix, its mean and product of eigenvalues.
scene:play(m.FadeIn(facts:get(1), { run_time = 0.5 }), m.Write(mat_row, { run_time = 1.5 }))
scene:play(m.Indicate(cells[1][1], { color = MEAN }), m.Indicate(cells[2][2], { color = MEAN }))
scene:play(m.Write(fact_m))
scene:play(m.Write(fact_p))
scene:wait(0.5)
-- 5-12: the eigenvalues sit symmetrically about m.
scene:play(m.Create(nl), m.FadeIn(dots), m.FadeIn(m_tag))
scene:play(m.ChangeValue(spread, 3, { run_time = 2 }))
scene:play(m.FadeIn(l1_tag), m.FadeIn(l2_tag), m.FadeIn(d_tag))
scene:play(m.Write(product, { run_time = 1.5 }))
scene:wait(1.5)
-- 12-13: clear the line.
scene:play(m.FadeOut(nl), m.FadeOut(dots), m.FadeOut(m_tag), m.FadeOut(l1_tag), m.FadeOut(l2_tag),
  m.FadeOut(d_tag), m.FadeOut(product), { run_time = 0.6 })
-- 13-22: a square of side m, cut and rearranged into p plus d^2.
scene:play(m.DrawBorderThenFill(big, { run_time = 1.2 }), m.FadeIn(big_tag), m.FadeIn(side_m))
scene:wait(0.5)
scene:play(m.FadeOut(big_tag, { run_time = 0.4 }))
scene:remove(big)
scene:add(base, strip, corner_sq)
scene:play(m.FadeIn(side_d), m.Indicate(corner_sq, { color = DIST }))
scene:play(m.Transform(strip, moved, { run_time = 2 }), m.FadeOut(side_m, { run_time = 0.5 }))
scene:play(m.FadeIn(rect_tag), m.FadeIn(d_sq_tag), m.FadeIn(width_tag), m.FadeIn(height_tag))
scene:wait(1)
-- 22-28: the formula.
scene:play(m.Write(formula, { run_time = 2 }))
scene:wait(3)

scene:install()
