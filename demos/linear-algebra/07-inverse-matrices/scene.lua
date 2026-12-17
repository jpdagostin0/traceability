-- Inverse matrices, column space and null space
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (Essence of Linear Algebra, chapter 7; scenes in _2016/eola/chapter6.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- Timeline (seconds):
--    0-12  A x = v in the plane: x lands on v under A, and A^-1 plays it back
--   12-15  the camera tilts into space, a lattice of lines appears
--   15-25  P squashes space onto a plane (rank 2); a line of vectors, the
--          null space, collapses to the origin
--   25-37  Q squashes space onto a line (rank 1); a whole plane collapses
local m = require 'manim'

local A = { { 2, 1 }, { 1, 3 } }                     -- det 5
local A_inv = { { 3 / 5, -1 / 5 }, { -1 / 5, 2 / 5 } }
local x = { 1, 1, 0 }                                -- A x = v
local v = { 3, 4, 0 }
local P = { { 1, 0, 1 }, { 0, 1, 1 }, { 0.5, 0.5, 1 } } -- rank 2, column space z = (x + y) / 2
local Q = { { 1, 1, 0 }, { 1, 1, 0 }, { 0.5, 0.5, 0 } } -- rank 1, column space along (2, 2, 1)

-- Text fixed in the frame stays within x = +-2.9 of the centre: the Demos
-- reader's render is narrower than manim's 16:9 frame (8 units tall, about 6
-- wide there), so manim's corners would fall off its sides.
local SAFE_X = 2.9
local function top_left(mob)
  mob:to_edge(m.UP, 0.3)
  return mob:set_x(-SAFE_X + mob:get_width() / 2)
end

local scene = m.ThreeDScene({ title = 'Inverse matrices, column space and null space' })
scene:set_camera_orientation({ phi = 0, theta = -90 * m.DEGREES, zoom = 0.9, focus = { 1.2, 2.0, 0 } })

local background = m.NumberPlane({ x_range = { -6, 8, 1 }, y_range = { -5, 8, 1 } })
background:fade(0.8)
local plane = m.NumberPlane({ x_range = { -6, 8, 1 }, y_range = { -5, 8, 1 } })
plane.background_lines:set_stroke(m.BLUE_D, 2, 0.55)

local x_vec = m.Vector(x, { color = m.YELLOW, tip_length = 0.25 })
local v_dot = m.Dot(v, { color = m.PINK, radius = 0.1 })
local v_label = m.Tex('\\vec v', { color = m.PINK, font_size = 44 }):next_to(v_dot, m.RIGHT, 0.15)
local x_label = m.always_redraw(function()
  return m.Tex('\\vec x', { color = m.YELLOW, font_size = 44 }):move_to(x_vec:get_end() + m.vec(-0.4, 0.25, 0))
end)

local function card(...)
  local g = top_left(m.VGroup(...):arrange(m.RIGHT, 0.15))
  return g
end
local eq = card(m.Tex('A\\vec x = \\vec v,\\quad A =', { font_size = 36 }), m.Matrix(A, { font_size = 36 }))
local sol = m.Tex('\\vec x = A^{-1}\\vec v = (1, 1)', { font_size = 36, color = m.YELLOW })
sol:next_to(eq, m.DOWN, 0.25):align_to(eq, m.LEFT)

-- The plane: x travels to v under A, then A^-1 brings everything back.
scene:add(background, plane, v_dot, v_label, x_vec, x_label)
scene:add_fixed_in_frame_mobjects(eq)
scene:play(m.FadeIn(eq), { run_time = 1 })
scene:wait(0.5)
scene:play(m.ApplyMatrix(A, plane), m.ApplyMatrix(A, x_vec), { run_time = 3 })
scene:play(m.Flash(v_dot, { color = m.PINK }))
scene:wait(0.5)
scene:play(m.ApplyMatrix(A_inv, plane), m.ApplyMatrix(A_inv, x_vec), { run_time = 3 })
scene:add_fixed_in_frame_mobjects(sol)
scene:play(m.FadeIn(sol, { shift = m.DOWN * 0.2 }))
scene:wait(1)

-- Into space: a lattice of lines along the axes, and the basis vectors.
local function make_lattice()
  local g, n = m.VGroup(), 2
  local style = { color = m.BLUE_D, stroke_width = 1.5, stroke_opacity = 0.6 }
  for a = -n, n do
    for b = -n, n do
      g:add(m.Line({ -n, a, b }, { n, a, b }, style))
      g:add(m.Line({ a, -n, b }, { a, n, b }, style))
      g:add(m.Line({ a, b, -n }, { a, b, n }, style))
    end
  end
  return g
end
local function make_basis()
  return m.VGroup(
    m.Vector({ 1, 0, 0 }, { color = m.GREEN, tip_length = 0.22 }),
    m.Vector({ 0, 1, 0 }, { color = m.RED, tip_length = 0.22 }),
    m.Vector({ 0, 0, 1 }, { color = m.BLUE, tip_length = 0.22 })
  )
end
local lattice, basis = make_lattice(), make_basis()

scene:move_camera({
  phi = 70 * m.DEGREES, theta = -40 * m.DEGREES, zoom = 0.62, focus = { 0, 0, 1.5 }, run_time = 3,
  added_anims = { m.FadeOut(plane), m.FadeOut(background), m.FadeOut(x_vec), m.FadeOut(x_label),
    m.FadeOut(v_dot), m.FadeOut(v_label), m.FadeOut(eq), m.FadeOut(sol), m.FadeIn(lattice), m.FadeIn(basis) },
})
scene:remove(plane, background, x_vec, x_label, v_dot, v_label, eq, sol)
scene:begin_ambient_camera_rotation(0.03)

-- Rank 2: space onto the plane z = (x + y) / 2; the line along (1, 1, -1)
-- dies (a faint copy stays behind to show where it was).
local null_line = m.Line({ -2, -2, 2 }, { 2, 2, -2 }, { color = m.YELLOW, stroke_width = 5 })
local null_ghost = null_line:copy():set_stroke(m.YELLOW, 3, 0.35)
local col_plane = m.Polygon({ -3.5, -3.5, -3.5 }, { 3.5, -3.5, 0 }, { 3.5, 3.5, 3.5 }, { -3.5, 3.5, 0 }, {
  color = m.TEAL, fill_color = m.TEAL, fill_opacity = 0.25, stroke_width = 1.5,
})
local card_P = card(m.Tex('P =', { font_size = 36 }), m.Matrix({ { 1, 0, 1 }, { 0, 1, 1 }, { '\\tfrac12', '\\tfrac12', 1 } },
  { font_size = 36 }))
local rank_P = m.Tex('\\operatorname{rank} P = 2', { font_size = 36, color = m.TEAL })
rank_P:next_to(card_P, m.DOWN, 0.25):align_to(card_P, m.LEFT)
local null_P = m.Tex('\\text{null space: } t\\,(1, 1, -1)', { font_size = 36, color = m.YELLOW })
null_P:next_to(rank_P, m.DOWN, 0.2):align_to(card_P, m.LEFT)

scene:add_fixed_in_frame_mobjects(card_P)
scene:add(null_ghost)
scene:play(m.FadeIn(card_P), m.Create(null_line), { run_time = 1.2 })
scene:wait(0.5)
scene:play(m.ApplyMatrix(P, lattice), m.ApplyMatrix(P, basis), m.ApplyMatrix(P, null_line), { run_time = 3.5 })
scene:add_fixed_in_frame_mobjects(rank_P, null_P)
scene:play(m.FadeIn(col_plane), m.FadeIn(rank_P), m.FadeIn(null_P), { run_time = 1.2 })
scene:wait(2.5)

-- P has no inverse: fade the squashed lattice into a fresh one, then
-- rank 1: space onto a line; the plane x + y = 0 dies.
scene:play(m.FadeOut(col_plane), m.FadeOut(card_P), m.FadeOut(rank_P), m.FadeOut(null_P), m.FadeOut(null_line),
  m.FadeOut(null_ghost), { run_time = 0.8 })
scene:remove(col_plane, card_P, rank_P, null_P, null_line, null_ghost)
local lattice_b, basis_b = make_lattice(), make_basis()
scene:play(m.FadeOut(lattice), m.FadeOut(basis), m.FadeIn(lattice_b), m.FadeIn(basis_b), { run_time = 1.2 })
scene:remove(lattice, basis)

local null_plane = m.Polygon({ 2, -2, -2 }, { 2, -2, 2 }, { -2, 2, 2 }, { -2, 2, -2 }, {
  color = m.YELLOW, fill_color = m.YELLOW, fill_opacity = 0.3, stroke_width = 2,
})
local null_plane_ghost = null_plane:copy():set_fill(m.YELLOW, 0.1):set_stroke(m.YELLOW, 1.5, 0.35)
local col_line = m.Line({ -4, -4, -2 }, { 4, 4, 2 }, { color = m.TEAL, stroke_width = 5 })
local card_Q = card(m.Tex('Q =', { font_size = 36 }), m.Matrix({ { 1, 1, 0 }, { 1, 1, 0 }, { '\\tfrac12', '\\tfrac12', 0 } },
  { font_size = 36 }))
local rank_Q = m.Tex('\\operatorname{rank} Q = 1', { font_size = 36, color = m.TEAL })
rank_Q:next_to(card_Q, m.DOWN, 0.25):align_to(card_Q, m.LEFT)
local null_Q = m.Tex('\\text{null space: } x + y = 0', { font_size = 36, color = m.YELLOW })
null_Q:next_to(rank_Q, m.DOWN, 0.2):align_to(card_Q, m.LEFT)

scene:add_fixed_in_frame_mobjects(card_Q)
scene:add(null_plane_ghost)
scene:play(m.FadeIn(card_Q), m.FadeIn(null_plane), { run_time = 1.2 })
scene:wait(0.5)
scene:play(m.ApplyMatrix(Q, lattice_b), m.ApplyMatrix(Q, basis_b), m.ApplyMatrix(Q, null_plane), { run_time = 3.5 })
scene:add_fixed_in_frame_mobjects(rank_Q, null_Q)
scene:play(m.Create(col_line), m.FadeIn(rank_Q), m.FadeIn(null_Q), { run_time = 1.2 })
scene:wait(3)
scene:stop_ambient_camera_rotation()

scene:install()
