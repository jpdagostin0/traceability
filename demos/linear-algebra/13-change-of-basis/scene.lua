-- Change of basis
--
-- Adapted from 3Blue1Brown's "Change of basis" (Essence of Linear Algebra,
-- chapter 13; scenes in _2016/eola/chapter9.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- A second basis b1 = (1, 1), b2 = (-1, 2). The matrix P with those columns
-- moves our grid onto the new one and translates new coordinates into ours:
-- P (3, -1) = (4, 1). A quarter turn M, written in the new basis, is
-- P^-1 M P = 1/3 [[-1, -5], [2, 1]]: its first column says that M b1 is
-- -1/3 b1 + 2/3 b2.

local m = require 'manim'

local P = { { 1, -1 }, { 1, 2 } }
local B1, B2 = m.GREEN, m.RED
local NEW = m.TEAL   -- the second coordinate system's grid
local V = m.YELLOW

-- The whole frame stays in sight on any canvas; the panels are fixed in the
-- frame, at its corners, as the camera moves closer.
local scene = m.Scene({ title = 'Change of basis', fit = 'contain' })
scene:set_camera_orientation({ focus = m.vec(0.8, 0.9, 0), zoom = 0.95 })
-- The closer frame of the second half.
local near = { focus = m.vec(-0.4, 0.5, 0), zoom = 1.7 }

--- `mob` on a dark backing, for legibility over the grid.
local function boxed(mob, buff)
  return mob:add_background_rectangle({ buff = buff or 0.15, fill_opacity = 0.85 })
end

local function grid(color, opacity)
  return m.NumberPlane({
    x_range = { -12, 12, 1 }, y_range = { -10, 10, 1 },
    background_line_style = { stroke_color = color, stroke_width = 2, stroke_opacity = opacity },
  })
end

local ours = grid(m.BLUE_D, 1)
local i_hat = m.Vector({ 1, 0 }, { color = B1 })
local j_hat = m.Vector({ 0, 1 }, { color = B2 })
local v = m.Vector({ 4, 1 }, { color = V })
local v_ours = boxed(m.Tex('\\begin{bmatrix} 4 \\\\ 1 \\end{bmatrix}', { color = V, font_size = 34 }), 0.06)
v_ours:next_to(m.vec(4, 1, 0), m.RIGHT, 0.1)

-- The second grid: our grid moved by P.
local theirs = grid(NEW, 0.9)
local b1 = m.Vector({ 1, 0 }, { color = B1 })
local b2 = m.Vector({ 0, 1 }, { color = B2 })
local b1_label = boxed(m.Tex('\\mathbf{b}_1', { color = B1, font_size = 36 }), 0.05)
b1_label:next_to(m.vec(1, 1, 0), m.DR, 0.05)
local b2_label = boxed(m.Tex('\\mathbf{b}_2', { color = B2, font_size = 36 }), 0.05)
b2_label:next_to(m.vec(-1, 2, 0), m.RIGHT, 0.1)

-- (4, 1) = 3 b1 - b2, tip to tail.
local three_b1 = m.Vector({ 3, 3 }, { color = B1 })
local minus_b2 = m.Arrow({ 3, 3, 0 }, { 4, 1, 0 }, { color = B2, buff = 0 })
local v_theirs = boxed(m.Tex('\\begin{bmatrix} 3 \\\\ -1 \\end{bmatrix}_{\\mathbf{b}}', { color = V, font_size = 34 }), 0.06)
v_theirs:next_to(v_ours, m.DOWN, 0.1):align_to(v_ours, m.LEFT)

local translate = boxed(m.VGroup(
  m.Text('new coordinates $\\to$ ours', { font_size = 30 }),
  m.VGroup(
    m.Matrix(P, { font_size = 36 }):set_column_colors(B1, B2),
    m.Tex('\\begin{bmatrix} 3 \\\\ -1 \\end{bmatrix}', { font_size = 36, color = V }),
    m.Tex('=', { font_size = 36 }),
    m.Tex('\\begin{bmatrix} 4 \\\\ 1 \\end{bmatrix}', { font_size = 36, color = V })
  ):arrange(m.RIGHT, 0.12)
):arrange(m.DOWN, 0.25, { aligned_edge = m.LEFT }))
translate:fix_in_frame():to_corner(m.UL, 0.3)
local back = boxed(m.Text('ours $\\to$ new: $P^{-1} = \\tfrac13\\begin{bmatrix} 2 & 1 \\\\ -1 & 1 \\end{bmatrix}$', { font_size = 30 }))
back:fix_in_frame():to_corner(m.DL, 0.3)

-- A quarter turn, seen in the new basis.
local TURNED = m.GOLD
local turning = grid(TURNED, 0.55)
turning:apply_matrix(P)
local c1 = m.Vector({ 1, 1 }, { color = B1, stroke_width = 5 })
local c2 = m.Vector({ -1, 2 }, { color = B2, stroke_width = 5 })
local c1_label = boxed(m.Tex('M\\mathbf{b}_1', { color = B1, font_size = 30 }), 0.04)
c1_label:next_to(m.vec(-1, 1, 0), m.UL, 0.04)
local c2_label = boxed(m.Tex('M\\mathbf{b}_2', { color = B2, font_size = 30 }), 0.04)
c2_label:next_to(m.vec(-2, -1, 0), m.DOWN, 0.06)
local turn_label = boxed(m.Tex('M = \\begin{bmatrix} 0 & -1 \\\\ 1 & 0 \\end{bmatrix}', { font_size = 36 }))
turn_label:fix_in_frame():to_corner(m.UL, 0.3)
local in_new = boxed(m.VGroup(
  m.Tex('P^{-1} M P = \\frac13 \\begin{bmatrix} -1 & -5 \\\\ 2 & 1 \\end{bmatrix}', { font_size = 36 }),
  m.Tex('M\\mathbf{b}_1 = -\\tfrac13 \\mathbf{b}_1 + \\tfrac23 \\mathbf{b}_2', { font_size = 34, color = V })
):arrange(m.DOWN, 0.25, { aligned_edge = m.LEFT }))
in_new:fix_in_frame():to_corner(m.DR, 0.3)
-- M b1 = (-1, 1) as -1/3 b1 + 2/3 b2, along the unturned grid.
local part1 = m.Vector({ -1 / 3, -1 / 3 }, { color = B1, stroke_width = 4, tip_length = 0.15 })
local part2 = m.Arrow({ -1 / 3, -1 / 3, 0 }, { -1, 1, 0 }, { color = B2, buff = 0, stroke_width = 4, tip_length = 0.18 })

-- 0-4: our grid and a vector.
scene:play(m.Create(ours, { run_time = 1.5, lag_ratio = 0.05 }))
scene:play(m.GrowArrow(i_hat), m.GrowArrow(j_hat))
scene:play(m.GrowArrow(v), m.FadeIn(v_ours))
scene:wait(0.5)
-- 4-9: P carries our grid and basis onto the new ones.
scene:play(m.FadeOut(v_ours, { run_time = 0.4 }))
ours:fade(0.7)
scene:add(ours)
scene:add(theirs, b1, b2, v)
scene:play(m.ApplyMatrix(P, theirs), m.ApplyMatrix(P, b1), m.ApplyMatrix(P, b2), { run_time = 3 })
scene:play(m.FadeIn(b1_label), m.FadeIn(b2_label))
-- 9-14: the same vector in new coordinates.
scene:play(m.GrowArrow(three_b1, { run_time = 1.2 }))
scene:play(m.GrowArrow(minus_b2, { run_time = 0.8 }))
scene:play(m.FadeIn(v_theirs), m.FadeIn(v_ours))
scene:play(m.FadeIn(translate, { shift = m.DOWN * 0.3 }))
scene:play(m.FadeIn(back, { shift = m.UP * 0.3 }))
scene:wait(2)
-- 16-22: a quarter turn of the plane, watched from closer.
scene:play(m.FadeOut(three_b1), m.FadeOut(minus_b2), m.FadeOut(v_theirs), m.FadeOut(v_ours), m.FadeOut(v),
  m.FadeOut(translate), m.FadeOut(back), m.FadeOut(b1_label), m.FadeOut(b2_label), m.FadeOut(ours), m.FadeOut(i_hat),
  m.FadeOut(j_hat), { run_time = 0.8 })
scene:move_camera({ focus = near.focus, zoom = near.zoom, run_time = 1.5 })
scene:add(turning, c1, c2)
scene:play(m.FadeIn(turn_label), m.FadeIn(b1_label), m.FadeIn(b2_label))
scene:play(m.Rotate(turning, math.pi / 2, { about_point = m.ORIGIN }),
  m.Rotate(c1, math.pi / 2, { about_point = m.ORIGIN }),
  m.Rotate(c2, math.pi / 2, { about_point = m.ORIGIN }), { run_time = 3 })
scene:play(m.FadeIn(c1_label), m.FadeIn(c2_label))
-- 24-31: where b1 lands, in new coordinates.
scene:play(m.GrowArrow(part1), { run_time = 0.8 })
scene:play(m.GrowArrow(part2), { run_time = 1 })
scene:play(m.FadeIn(in_new, { shift = m.UP * 0.2 }))
scene:play(m.Indicate(c1))
scene:wait(3)

scene:install()
