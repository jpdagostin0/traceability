-- Eigenvectors and eigenvalues
--
-- Adapted from 3Blue1Brown's "Eigenvectors and eigenvalues" (Essence of
-- Linear Algebra, chapter 14; scenes in _2016/eola/chapter10.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- A = [[1, 1], [2, 0]] moves most vectors off the line they span, but
-- (1, 1) is only stretched by 2 and (1, -2) is flipped (eigenvalue -1).
-- Then a 3D rotation by 120 degrees about (1, 1, 1): i -> j -> k -> i, and
-- the axis is the eigenvector with eigenvalue 1. The 3D part is projected
-- by hand (proj.lua) with a slowly circling viewpoint.

local m = require 'manim'
local P = require 'proj'

local A = { { 1, 1 }, { 2, 0 } }
local Ainv = { { 0, 0.5 }, { 1, -0.5 } }
local E1, E2, OFF = m.YELLOW, m.PINK, m.GREY_B

local scene = m.Scene({ title = 'Eigenvectors and eigenvalues' })

--- `mob` on a dark backing at a corner of the frame.
local function corner(mob, dir)
  return mob:add_background_rectangle({ buff = 0.15, fill_opacity = 0.85 }):to_corner(dir, 0.3)
end

--- A label in the plane next to a point.
local function tag(tex, color, at, dir)
  local g = m.Tex(tex, { color = color, font_size = 34 }):add_background_rectangle({ buff = 0.05, fill_opacity = 0.85 })
  return g:next_to(at, dir, 0.1)
end

local plane = m.NumberPlane({ x_range = { -12, 12, 1 }, y_range = { -8, 8, 1 } })
local i_hat = m.Vector({ 1, 0 }, { color = m.GREEN })
local j_hat = m.Vector({ 0, 1 }, { color = m.RED })

local matrix = corner(m.VGroup(
  m.Tex('A =', { font_size = 36 }),
  m.Matrix(A, { font_size = 38 }):set_column_colors(m.GREEN, m.RED)
):arrange(m.RIGHT, 0.12), m.UL)

--- The dashed line a direction spans.
local function span(dir, color)
  local s = 12 / math.sqrt(dir[1] ^ 2 + dir[2] ^ 2)
  return m.DashedLine({ -dir[1] * s, -dir[2] * s, 0 }, { dir[1] * s, dir[2] * s, 0 },
    { color = color, stroke_width = 3, dash_length = 0.15 })
end
local w = m.Vector({ -1, 1 }, { color = OFF })
local w_span = span({ -1, 1 }, OFF)
local e1 = m.Vector({ 1, 1 }, { color = E1 })
local e1_span = span({ 1, 1 }, E1)
local e2 = m.Vector({ 1, -2 }, { color = E2 })
local e2_span = span({ 1, -2 }, E2)

local off_label = tag('A\\mathbf{w} \\text{ leaves the line of } \\mathbf{w}', OFF, m.vec(0, -2, 0), m.RIGHT)
local l1 = tag('A\\mathbf{v}_1 = 2\\mathbf{v}_1', E1, m.vec(2.25, 2, 0), m.RIGHT)
local l2 = tag('A\\mathbf{v}_2 = -\\mathbf{v}_2', E2, m.vec(-1.25, 2, 0), m.LEFT)
local rule = corner(m.Tex('A\\mathbf{v} = \\lambda \\mathbf{v}', { font_size = 42 }), m.UR)

local function apply(matrix_, mobs, opts)
  local anims = {}
  for _, mob in ipairs(mobs) do anims[#anims + 1] = m.ApplyMatrix(matrix_, mob) end
  anims[#anims + 1] = opts
  return unpack(anims)
end

-- 0-3: the plane and the matrix.
scene:play(m.Create(plane, { run_time = 1.5, lag_ratio = 0.05 }))
scene:play(m.GrowArrow(i_hat), m.GrowArrow(j_hat), m.FadeIn(matrix))
-- 3-9: a typical vector leaves its span.
scene:play(m.GrowArrow(w), m.Create(w_span))
scene:play(apply(A, { plane, i_hat, j_hat, w }, { run_time = 3 }))
scene:play(m.FadeIn(off_label))
scene:wait(0.5)
-- 9-12: undo; the two special directions.
scene:play(m.FadeOut(off_label, { run_time = 0.4 }))
scene:play(apply(Ainv, { plane, i_hat, j_hat, w }, { run_time = 1.5 }))
scene:play(m.FadeOut(w), m.FadeOut(w_span), m.GrowArrow(e1), m.GrowArrow(e2), m.Create(e1_span), m.Create(e2_span))
-- 12-19: they stay on their lines.
scene:play(apply(A, { plane, i_hat, j_hat, e1, e2 }, { run_time = 3 }))
scene:play(m.FadeIn(l1), m.FadeIn(l2))
scene:play(m.FadeIn(rule))
scene:wait(1.5)

-- 19-20: clear the plane.
local fade2d = {}
for _, mob in ipairs({ plane, i_hat, j_hat, e1, e2, e1_span, e2_span, l1, l2, matrix, rule }) do
  fade2d[#fade2d + 1] = m.FadeOut(mob)
end
fade2d[#fade2d + 1] = { run_time = 1 }
scene:play(unpack(fade2d))

-- The 3D part: a turn about (1, 1, 1), seen from a circling viewpoint.
local k = { 1 / math.sqrt(3), 1 / math.sqrt(3), 1 / math.sqrt(3) }
local turn = m.ValueTracker(0)    -- rotation angle
local view = m.ValueTracker(0)    -- camera azimuth offset
local shown = m.ValueTracker(0)   -- 0..1: how much of the 3D figure is drawn
local axis_on = m.ValueTracker(0)

local L = 1.6
local function space()
  local cam = P.camera(-0.35 + view:get_value(), 0.42, 1.35, m.vec(0, -0.2, 0))
  local reveal = shown:get_value()
  local g = m.VGroup()
  if reveal <= 0 then return g end
  -- Floor grid and axes.
  for x = -3, 3 do
    g:add(m.Line(cam.point({ x, -3, 0 }), cam.point({ x, 3, 0 }), { color = m.BLUE_D, stroke_width = 1.5, opacity = 0.45 * reveal }))
    g:add(m.Line(cam.point({ -3, x, 0 }), cam.point({ 3, x, 0 }), { color = m.BLUE_D, stroke_width = 1.5, opacity = 0.45 * reveal }))
  end
  for _, e in ipairs({ { 3.4, 0, 0 }, { 0, 3.4, 0 }, { 0, 0, 2.6 } }) do
    g:add(m.Arrow(cam.point({ -e[1], -e[2], -e[3] }), cam.point(e),
      { color = m.GREY_A, stroke_width = 2, buff = 0, tip_length = 0.18, opacity = reveal }))
  end
  -- Rotation axis behind the figure where it is behind.
  local a = axis_on:get_value()
  local function axis_part(s0, s1)
    return m.Line(cam.point({ k[1] * s0, k[2] * s0, k[3] * s0 }), cam.point({ k[1] * s1, k[2] * s1, k[3] * s1 }),
      { color = E1, stroke_width = 5, opacity = a })
  end
  if a > 0 then g:add(axis_part(-3.2, 0)) end
  -- The turning triangle and basis arrows, far ones first.
  local ang = turn:get_value()
  local tips = {}
  for n, b in ipairs({ { L, 0, 0 }, { 0, L, 0 }, { 0, 0, L } }) do tips[n] = P.rotate(b, k, ang) end
  g:add(m.Polygon(cam.point(tips[1]), cam.point(tips[2]), cam.point(tips[3]),
    { color = m.TEAL, fill_color = m.TEAL, fill_opacity = 0.35 * reveal, stroke_width = 2, opacity = reveal }))
  local order = { 1, 2, 3 }
  table.sort(order, function(p, q) return cam.depth(tips[p]) < cam.depth(tips[q]) end)
  local colors = { m.GREEN, m.RED, m.BLUE }
  for _, n in ipairs(order) do
    g:add(m.Arrow(cam.point({ 0, 0, 0 }), cam.point(tips[n]),
      { color = colors[n], stroke_width = 6, buff = 0, tip_length = 0.25, opacity = reveal }))
  end
  if a > 0 then
    g:add(axis_part(0, 3.2))
    g:add(m.Arrow(cam.point({ 0, 0, 0 }), cam.point({ k[1] * 1.9, k[2] * 1.9, k[3] * 1.9 }),
      { color = E1, stroke_width = 7, buff = 0, tip_length = 0.28, opacity = a }))
  end
  return g
end
local figure = m.always_redraw(space)
scene:add(figure)

local rot_label = corner(m.Tex('R = \\begin{bmatrix} 0 & 0 & 1 \\\\ 1 & 0 & 0 \\\\ 0 & 1 & 0 \\end{bmatrix}',
  { font_size = 38 }), m.UL)
local basis_note = corner(m.Text('$\\hat\\imath \\to \\hat\\jmath \\to \\hat k \\to \\hat\\imath$', { font_size = 34 }), m.DL)
local axis_label = corner(m.Tex('R\\begin{bmatrix} 1 \\\\ 1 \\\\ 1 \\end{bmatrix} = 1 \\cdot \\begin{bmatrix} 1 \\\\ 1 \\\\ 1 \\end{bmatrix}',
  { font_size = 38, color = E1 }), m.UR)

-- 20-30: the figure, a third of a turn, the axis, another third.
local T = 20
local function orbit(dt) -- the view keeps circling through every step
  T = T + dt
  return m.ChangeValue(view, 0.12 * (T - 20), { rate_func = m.linear, run_time = dt })
end
scene:play(m.ChangeValue(shown, 1, { run_time = 1.5 }), m.FadeIn(rot_label), orbit(1.5))
scene:play(m.ChangeValue(turn, 2 * math.pi / 3, { run_time = 2.5 }), m.FadeIn(basis_note), orbit(2.5))
scene:play(m.ChangeValue(axis_on, 1, { run_time = 1 }), orbit(1))
scene:play(m.FadeIn(axis_label), orbit(1))
scene:play(m.ChangeValue(turn, 4 * math.pi / 3, { run_time = 2.5 }), orbit(2.5))
scene:play(orbit(3))

scene:install()
