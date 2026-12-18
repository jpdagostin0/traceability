-- Cramer's rule, explained geometrically
--
-- Adapted from 3Blue1Brown's "Cramer's rule, explained geometrically"
-- (Essence of Linear Algebra, chapter 12; scenes in _2018/cramer.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- The system 2x - y = 3, x + y = 3 as a puzzle: which input lands on (3, 3)
-- under A? The parallelogram of i-hat and the input has area y; after A its
-- area is det(A) y and it is spanned by A's first column and the output, so
-- y = det([a1 | b]) / det(A). The same with j-hat gives x.

local m = require 'manim'

local A = { { 2, -1 }, { 1, 1 } }
local Ainv = { { 1 / 3, 1 / 3 }, { -1 / 3, 2 / 3 } }
local v = { 2, 1 }   -- the mystery input
local b = { 3, 3 }   -- where it lands

local INPUT, OUTPUT = m.YELLOW, m.PINK
local focus = m.vec(2.4, 1.3, 0)

-- The whole frame stays in sight on any canvas; the panels are fixed in the
-- frame, at its corners, whatever the camera looks at.
local scene = m.Scene({ title = "Cramer's rule", fit = 'contain' })
scene:set_camera_orientation({ focus = focus, zoom = 0.92 })

--- `mob` on a dark backing, for legibility over the grid.
local function boxed(mob, buff)
  return mob:add_background_rectangle({ buff = buff or 0.15, fill_opacity = 0.85 })
end

--- A matrix whose columns have their own colours.
local function colored(rows, ...)
  return m.Matrix(rows, { font_size = 40 }):set_column_colors(...)
end

local function tex(s) return m.Tex(s, { font_size = 36 }) end

local background = m.NumberPlane({ x_range = { -10, 14, 1 }, y_range = { -7, 10, 1 } })
background:fade(0.8)
local plane = m.NumberPlane({ x_range = { -10, 14, 1 }, y_range = { -7, 10, 1 } })
local i_hat = m.Vector({ 1, 0 }, { color = m.GREEN })
local j_hat = m.Vector({ 0, 1 }, { color = m.RED })
local input = m.Vector(v, { color = INPUT })

-- The system and its matrix form, top left.
local system = m.Tex('\\begin{aligned} 2x - y &= 3 \\\\ x + y &= 3 \\end{aligned}', { font_size = 40 })
local matrix_form = m.VGroup(
  colored(A, m.GREEN, m.RED),
  m.Tex('\\begin{bmatrix} x \\\\ y \\end{bmatrix}', { font_size = 40, color = INPUT }),
  m.Tex('=', { font_size = 40 }),
  m.Tex('\\begin{bmatrix} 3 \\\\ 3 \\end{bmatrix}', { font_size = 40, color = OUTPUT })
):arrange(m.RIGHT, 0.12)
local left = boxed(m.VGroup(system, matrix_form):arrange(m.DOWN, 0.35, { aligned_edge = m.LEFT }))
left:fix_in_frame():to_corner(m.UL, 0.3)

local input_label = boxed(m.Tex('\\begin{bmatrix} x \\\\ y \\end{bmatrix}', { color = INPUT, font_size = 36 }), 0.08)
input_label:next_to(m.vec(2, 1, 0), m.DR, 0.08)

-- The parallelogram whose signed area is y.
local para_y = m.Polygon({ 0, 0 }, { 1, 0 }, { 3, 1 }, { 2, 1 },
  { color = INPUT, fill_color = INPUT, fill_opacity = 0.35, stroke_width = 3 })
local area_y = boxed(m.Text('Area $= y$', { font_size = 36, color = INPUT }), 0.08)
area_y:move_to(m.vec(1.5, -0.55, 0))

-- After A: spanned by the first column and the output.
local area_y_after = boxed(m.Text('Area $= \\det(A)\\, y$', { font_size = 36, color = INPUT }), 0.08)
area_y_after:move_to(m.vec(5.0, 1.6, 0))
local solve_y = boxed(m.VGroup(
  m.Tex('y = \\frac{\\text{area after } A}{\\det(A)}', { font_size = 36 }),
  m.VGroup(tex('='), tex('\\det'), colored({ { 2, 3 }, { 1, 3 } }, m.GREEN, OUTPUT), tex('/ \\, 3 = 3/3 = 1'))
    :arrange(m.RIGHT, 0.12)
):arrange(m.DOWN, 0.25, { aligned_edge = m.LEFT }))
solve_y:fix_in_frame():to_corner(m.DR, 0.3)

-- The parallelogram whose signed area is x.
local para_x = m.Polygon({ 0, 0 }, { 2, 1 }, { 2, 2 }, { 0, 1 },
  { color = m.TEAL, fill_color = m.TEAL, fill_opacity = 0.35, stroke_width = 3 })
local area_x = boxed(m.Text('Area $= x$', { font_size = 36, color = m.TEAL }), 0.08)
area_x:move_to(m.vec(3.3, 1.7, 0))
local area_x_after = boxed(m.Text('Area $= \\det(A)\\, x$', { font_size = 36, color = m.TEAL }), 0.08)
area_x_after:move_to(m.vec(5.4, 1.1, 0))
local solve_x = boxed(m.VGroup(
  m.Tex('x = \\frac{\\text{area after } A}{\\det(A)}', { font_size = 36 }),
  m.VGroup(tex('='), tex('\\det'), colored({ { 3, -1 }, { 3, 1 } }, OUTPUT, m.RED), tex('/ \\, 3 = 6/3 = 2'))
    :arrange(m.RIGHT, 0.12)
):arrange(m.DOWN, 0.25, { aligned_edge = m.LEFT }))
solve_x:fix_in_frame():to_corner(m.DR, 0.3)

local function output_tag(dir)
  local tag = boxed(m.Tex('\\begin{bmatrix} 3 \\\\ 3 \\end{bmatrix}', { color = OUTPUT, font_size = 36 }), 0.06)
  return tag:next_to(m.vec(3, 3, 0), dir, 0.1)
end
-- Outside the parallelogram of each half.
local output_label = output_tag(m.UL)
local output_label_x = output_tag(m.DR)

local moving = { plane, i_hat, j_hat, input }

local function apply(matrix, extra, opts)
  local anims = {}
  for _, mob in ipairs(moving) do anims[#anims + 1] = m.ApplyMatrix(matrix, mob) end
  for _, mob in ipairs(extra or {}) do anims[#anims + 1] = m.ApplyMatrix(matrix, mob) end
  anims[#anims + 1] = opts or { run_time = 3 }
  return unpack(anims)
end

-- 0-4: the plane, the basis and the system.
scene:add(background)
scene:play(m.Create(plane, { run_time = 1.5, lag_ratio = 0.05 }))
scene:play(m.GrowArrow(i_hat), m.GrowArrow(j_hat))
scene:play(m.FadeIn(left, { shift = m.DOWN * 0.3 }))
-- 4-6: the mystery input.
scene:play(m.GrowArrow(input), m.FadeIn(input_label))
scene:wait(0.5)
-- 6-9: its y coordinate as an area.
scene:play(m.DrawBorderThenFill(para_y), m.FadeOut(input_label), { run_time = 1.5 })
scene:play(m.FadeIn(area_y))
scene:wait(1)
-- 9-14: apply A; the area scales by det A = 3.
scene:play(m.FadeOut(area_y, { run_time = 0.5 }))
scene:play(apply(A, { para_y }))
input:set_color(OUTPUT)
scene:play(m.FadeIn(output_label), m.FadeIn(area_y_after))
scene:wait(1)
-- 14-17: read y off the output.
scene:play(m.Write(solve_y, { run_time = 1.5 }))
scene:wait(1.5)
-- 17-21: back to the input; the x parallelogram.
scene:play(m.FadeOut(area_y_after), m.FadeOut(output_label), m.FadeOut(para_y), m.FadeOut(solve_y), { run_time = 0.6 })
input:set_color(INPUT)
scene:play(apply(Ainv, nil, { run_time = 2 }))
scene:play(m.DrawBorderThenFill(para_x, { run_time = 1.5 }))
scene:play(m.FadeIn(area_x))
scene:wait(1)
-- 21-27: apply A again and read x off.
scene:play(m.FadeOut(area_x, { run_time = 0.5 }))
scene:play(apply(A, { para_x }))
input:set_color(OUTPUT)
scene:play(m.FadeIn(output_label_x), m.FadeIn(area_x_after))
scene:play(m.Write(solve_x, { run_time = 1.5 }))
scene:wait(2)

scene:install()
