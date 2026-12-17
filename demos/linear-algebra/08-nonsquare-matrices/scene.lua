-- Nonsquare matrices as transformations between dimensions
--
-- Adapted from 3Blue1Brown's "Nonsquare matrices as transformations between
-- dimensions" (Essence of Linear Algebra, chapter 8; scenes in
-- _2016/eola/footnote2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
--
-- Timeline (seconds):
--    0-11  a 3x2 matrix M lifts the plane into space, onto a tilted plane
--   11-23  a 2x3 matrix N presses space down onto the floor, seen from above
--   23-34  a 1x2 matrix [1 2] sends the plane onto the number line; a row of
--          evenly spaced dots stays evenly spaced
-- Two-dimensional outputs live in the floor z = 0, one-dimensional ones on
-- the x axis, so every map is drawn as a 3x3 matrix with zero rows or columns.
local m = require 'manim'

local M = { { 2, 0 }, { -1, 1 }, { -2, 1 } }
local M3 = { { 2, 0, 0 }, { -1, 1, 0 }, { -2, 1, 0 } }
local N = { { 1, 0, 1 }, { 0, 1, -1 } }
local N3 = { { 1, 0, 1 }, { 0, 1, -1 }, { 0, 0, 0 } }
local R3 = { { 1, 2, 0 }, { 0, 0, 0 }, { 0, 0, 0 } }

-- Text fixed in the frame stays within x = +-2.9 of the centre: the reader's
-- render is narrower than manim's 16:9 frame.
local SAFE_X = 2.9
local function top_left(mob)
  mob:to_edge(m.UP, 0.3)
  return mob:set_x(-SAFE_X + mob:get_width() / 2)
end
local function card(...)
  return top_left(m.VGroup(...):arrange(m.RIGHT, 0.15))
end
local function below(mob, above)
  return mob:next_to(above, m.DOWN, 0.2):align_to(above, m.LEFT)
end

local function basis_vectors(with_k)
  local g = m.VGroup(
    m.Vector({ 1, 0, 0 }, { color = m.GREEN, tip_length = 0.22 }),
    m.Vector({ 0, 1, 0 }, { color = m.RED, tip_length = 0.22 })
  )
  if with_k then g:add(m.Vector({ 0, 0, 1 }, { color = m.BLUE, tip_length = 0.22 })) end
  return g
end
local function tip_label(vector, tex, color, offset)
  return m.always_redraw(function()
    return m.Tex(tex, { color = color, font_size = 36 }):move_to(vector:get_end() + m.tovec(offset))
  end)
end

local scene = m.ThreeDScene({ title = 'Nonsquare matrices' })
scene:set_camera_orientation({ phi = 65 * m.DEGREES, theta = -60 * m.DEGREES, zoom = 0.8, focus = { 0, 0, 0.6 } })

-- 2D -> 3D.
local floor = m.NumberPlane({ x_range = { -4, 4, 1 }, y_range = { -4, 4, 1 } })
floor:fade(0.85)
local z_axis = m.Line({ 0, 0, -2.5 }, { 0, 0, 2.5 }, { color = m.GREY_B, stroke_width = 2 })
local sheet = m.NumberPlane({ x_range = { -2, 2, 1 }, y_range = { -2, 2, 1 } })
sheet.background_lines:set_stroke(m.BLUE_D, 2, 0.7)
local basis2 = basis_vectors(false)
local i_label = tip_label(basis2.submobjects[1], '\\hat\\imath', m.GREEN, { 0.1, -0.35, 0.25 })
local j_label = tip_label(basis2.submobjects[2], '\\hat\\jmath', m.RED, { -0.3, 0.1, 0.3 })

local card_M = card(m.Tex('M =', { font_size = 36 }), m.Matrix(M, { font_size = 36 }))
local note_M = below(m.Tex('\\text{2D} \\to \\text{3D}', { font_size = 36, color = m.YELLOW }), card_M)

scene:add(floor, z_axis, sheet, basis2, i_label, j_label)
scene:add_fixed_in_frame_mobjects(card_M, note_M)
scene:play(m.FadeIn(card_M), m.FadeIn(note_M), { run_time = 1 })
scene:wait(1)
local ambient_rate, ambient_from = 0.05, scene:duration()
scene:begin_ambient_camera_rotation(ambient_rate)
scene:play(m.ApplyMatrix(M3, sheet), m.ApplyMatrix(M3, basis2), { run_time = 4 })
scene:wait(4.5)
scene:stop_ambient_camera_rotation()
-- The ambient rotation's angle stays added to every later camera angle.
local ambient_turn = ambient_rate * (scene:duration() - ambient_from)

-- 3D -> 2D.
local function make_lattice(n)
  local g = m.VGroup()
  local style = { color = m.BLUE_D, stroke_width = 1.5, stroke_opacity = 0.55 }
  for a = -n, n do
    for b = -n, n do
      g:add(m.Line({ -n, a, b }, { n, a, b }, style))
      g:add(m.Line({ a, -n, b }, { a, n, b }, style))
      g:add(m.Line({ a, b, -n }, { a, b, n }, style))
    end
  end
  return g
end
local lattice = make_lattice(1)
local basis3 = basis_vectors(true)
local i3 = tip_label(basis3.submobjects[1], '\\hat\\imath', m.GREEN, { 0.1, -0.35, 0.25 })
local j3 = tip_label(basis3.submobjects[2], '\\hat\\jmath', m.RED, { 0.3, 0.1, 0.3 })
local k3 = tip_label(basis3.submobjects[3], '\\hat k', m.BLUE, { -0.3, 0, 0.25 })
local card_N = card(m.Tex('N =', { font_size = 36 }), m.Matrix(N, { font_size = 36 }))
local note_N = below(m.Tex('\\text{3D} \\to \\text{2D}', { font_size = 36, color = m.YELLOW }), card_N)

scene:play(m.FadeOut(sheet), m.FadeOut(basis2), m.FadeOut(i_label), m.FadeOut(j_label), m.FadeOut(card_M),
  m.FadeOut(note_M), { run_time = 1 })
scene:remove(sheet, basis2, i_label, j_label, card_M, note_M)
scene:add_fixed_in_frame_mobjects(card_N, note_N)
scene:play(m.FadeIn(lattice), m.FadeIn(basis3), m.FadeIn(i3), m.FadeIn(j3), m.FadeIn(k3), m.FadeIn(card_N),
  m.FadeIn(note_N), { run_time = 1.2 })
scene:wait(0.5)
scene:play(m.ApplyMatrix(N3, lattice), m.ApplyMatrix(N3, basis3), { run_time = 4 })
scene:move_camera({ phi = 0, theta = -90 * m.DEGREES - ambient_turn, zoom = 1.1, focus = { 0.2, 0, 0 }, run_time = 2.5,
  added_anims = { m.FadeOut(z_axis) } })
scene:remove(z_axis)
scene:wait(2.5)

-- 2D -> 1D.
local number_line = m.NumberLine({ x_range = { -6, 6, 1 }, include_numbers = true, color = m.GREY_A })
number_line:shift(m.DOWN * 2.4)
local plane1 = m.NumberPlane({ x_range = { -3, 3, 1 }, y_range = { -3, 3, 1 } })
plane1.background_lines:set_stroke(m.BLUE_D, 2, 0.6)
local basis1 = basis_vectors(false)
local i1 = tip_label(basis1.submobjects[1], '\\hat\\imath', m.GREEN, { 0.1, -0.35, 0 })
local j1 = tip_label(basis1.submobjects[2], '\\hat\\jmath', m.RED, { -0.3, 0.1, 0 })
local dots = m.VGroup()
for s = -3, 3 do
  dots:add(m.Dot({ s, -0.5 + 0.25 * s, 0 }, { color = m.YELLOW, radius = 0.07 }))
end
local card_R = card(m.Tex('\\begin{bmatrix} 1 & 2 \\end{bmatrix}', { font_size = 36 }),
  m.Tex(':\\ \\text{2D} \\to \\text{1D}', { font_size = 36, color = m.YELLOW }))

scene:play(m.FadeOut(lattice), m.FadeOut(basis3), m.FadeOut(i3), m.FadeOut(j3), m.FadeOut(k3), m.FadeOut(card_N),
  m.FadeOut(note_N), m.FadeOut(floor), { run_time = 1 })
scene:remove(lattice, basis3, i3, j3, k3, card_N, note_N, floor)
scene:add_fixed_in_frame_mobjects(card_R)
scene:play(m.FadeIn(plane1), m.FadeIn(basis1), m.FadeIn(i1), m.FadeIn(j1), m.FadeIn(dots), m.FadeIn(card_R),
  { run_time = 1.2 })
scene:wait(1)
-- The output line is the x axis; move it down onto the number line afterwards.
scene:play(m.ApplyMatrix(R3, plane1), m.ApplyMatrix(R3, basis1), m.ApplyMatrix(R3, dots), { run_time = 3.5 })
local drop = m.DOWN * 2.4
scene:play(m.FadeIn(number_line), plane1:animate():shift(drop), basis1:animate():shift(drop),
  dots:animate():shift(drop), { run_time = 1.5 })
scene:wait(3)

scene:install()
