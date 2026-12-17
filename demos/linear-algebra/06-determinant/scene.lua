-- The determinant
--
-- Adapted from 3Blue1Brown's "The determinant" (Essence of Linear Algebra,
-- chapter 6; scenes in _2016/eola/chapter5.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- Timeline (seconds):
--    0-9   the plane seen from above: the unit square under A (det 3)
--    9-17  a matrix B that flips the plane (det -2), watched passing det 0
--   17-21  the camera tilts and k-hat joins i-hat and j-hat on a unit cube
--   21-32  the cube becomes a parallelepiped under C (det 2), seen orbiting
-- A readout in the corner always shows the signed area (then volume) of the
-- yellow shape, computed from where the basis vectors are at that moment.
local m = require 'manim'

local A = { { 2, 1 }, { -1, 1 } }   -- det 3
local A_inv = { { 1 / 3, -1 / 3 }, { 1 / 3, 2 / 3 } }
local B = { { -1, 1 }, { 1, 1 } }   -- det -2
local B_inv = { { -1 / 2, 1 / 2 }, { 1 / 2, 1 / 2 } }
local C = { { 1, 1, 0 }, { 0, 1, 1 }, { 1, 0, 1 } } -- det 2

-- Text fixed in the frame stays within x = +-2.9 of the centre: the Demos
-- reader's render is narrower than manim's 16:9 frame (8 units tall, about 6
-- wide there), so manim's corners would fall off its sides.
local SAFE_X = 2.9
local function top_left(mob)
  mob:to_edge(m.UP, 0.3)
  return mob:set_x(-SAFE_X + mob:get_width() / 2)
end

local scene = m.ThreeDScene({ title = 'The determinant' })
scene:set_camera_orientation({ phi = 0, theta = -90 * m.DEGREES, zoom = 1.05, focus = { 0.6, 0.6, 0 } })

local background = m.NumberPlane({ x_range = { -6, 7, 1 }, y_range = { -5, 6, 1 } })
background:fade(0.8)
local plane = m.NumberPlane({ x_range = { -6, 7, 1 }, y_range = { -5, 6, 1 } })
plane.background_lines:set_stroke(m.BLUE_D, 2, 0.55)

local i_hat = m.Vector({ 1, 0, 0 }, { color = m.GREEN, tip_length = 0.25 })
local j_hat = m.Vector({ 0, 1, 0 }, { color = m.RED, tip_length = 0.25 })
local k_hat = m.Vector({ 0, 0, 1 }, { color = m.BLUE, tip_length = 0.25 })

local function face(a, b, c, d, opacity)
  return m.Polygon(a, b, c, d, {
    color = m.YELLOW, fill_color = m.YELLOW, fill_opacity = opacity, stroke_width = 2,
  })
end

local square = face({ 0, 0, 0 }, { 1, 0, 0 }, { 1, 1, 0 }, { 0, 1, 0 }, 0.45)

-- The unit cube on i-hat, j-hat and k-hat, one polygon per face.
local cube = m.VGroup(
  face({ 0, 0, 0 }, { 1, 0, 0 }, { 1, 1, 0 }, { 0, 1, 0 }, 0.3),
  face({ 0, 0, 1 }, { 1, 0, 1 }, { 1, 1, 1 }, { 0, 1, 1 }, 0.3),
  face({ 0, 0, 0 }, { 1, 0, 0 }, { 1, 0, 1 }, { 0, 0, 1 }, 0.3),
  face({ 0, 1, 0 }, { 1, 1, 0 }, { 1, 1, 1 }, { 0, 1, 1 }, 0.3),
  face({ 0, 0, 0 }, { 0, 1, 0 }, { 0, 1, 1 }, { 0, 0, 1 }, 0.3),
  face({ 1, 0, 0 }, { 1, 1, 0 }, { 1, 1, 1 }, { 1, 0, 1 }, 0.3)
)

local z_axis = m.Line({ 0, 0, -0.01 }, { 0, 0, 2.4 }, { color = m.WHITE, stroke_width = 2 })

local function label(vector, tex, color, dir)
  return m.always_redraw(function()
    local e = vector:get_end()
    return m.Tex(tex, { color = color, font_size = 36 }):move_to(e + m.tovec(dir) * 0.35)
  end)
end
local i_label = label(i_hat, '\\hat\\imath', m.GREEN, { 0.3, -0.6, 0 })
local j_label = label(j_hat, '\\hat\\jmath', m.RED, { -0.6, 0.3, 0 })
local k_label = label(k_hat, '\\hat k', m.BLUE, { -0.5, 0, 0.3 })

-- det = (i x j) . k with the three vectors where they are now; the label
-- says area until the cube appears at `cube_time`.
local cube_time = math.huge
local readout = m.always_redraw(function()
  local i, j, k = i_hat:get_end(), j_hat:get_end(), k_hat:get_end()
  local d = m.dot(m.cross(i, j), k)
  local what = pipeline.timeline.getTime() >= cube_time and '\\text{volume}' or '\\text{area}'
  local color = d < -1e-3 and m.RED_B or m.YELLOW
  local t = m.Tex(string.format('%s = %.2f', what, d), { color = color, font_size = 36 })
  t:to_edge(m.DOWN, 0.35)
  t:fix_in_frame()
  return t
end)

local function matrix_card(rows, name)
  local mx = m.Matrix(rows, { font_size = 36 })
  local lhs = m.Tex(name .. ' =', { font_size = 36 })
  local g = top_left(m.VGroup(lhs, mx):arrange(m.RIGHT, 0.15))
  return g
end
local card_A = matrix_card(A, 'A')
local card_B = matrix_card(B, 'B')
local card_C = matrix_card(C, 'C')
local det_A = m.Tex('\\det A = 3', { font_size = 36, color = m.YELLOW }):next_to(card_A, m.DOWN, 0.25):align_to(card_A, m.LEFT)
local det_B = m.Tex('\\det B = -2', { font_size = 36, color = m.RED_B }):next_to(card_B, m.DOWN, 0.25):align_to(card_B, m.LEFT)
local det_C = m.Tex('\\det C = 2', { font_size = 36, color = m.YELLOW }):next_to(card_C, m.DOWN, 0.25):align_to(card_C, m.LEFT)

local function apply_all(matrix, opts, extra)
  local list = {
    m.ApplyMatrix(matrix, plane), m.ApplyMatrix(matrix, square),
    m.ApplyMatrix(matrix, i_hat), m.ApplyMatrix(matrix, j_hat),
  }
  for _, a in ipairs(extra or {}) do list[#list + 1] = a end
  list[#list + 1] = opts
  scene:play(unpack(list))
end

-- Area in 2D.
scene:add(background, plane, square, i_hat, j_hat, i_label, j_label)
scene:add_fixed_in_frame_mobjects(readout)
scene:wait(1)
scene:add_fixed_in_frame_mobjects(card_A)
scene:play(m.FadeIn(card_A), { run_time = 0.8 })
apply_all(A, { run_time = 3 })
scene:add_fixed_in_frame_mobjects(det_A)
scene:play(m.FadeIn(det_A, { shift = m.DOWN * 0.2 }), m.Indicate(square, { color = m.YELLOW }))
scene:wait(1.2)
apply_all(A_inv, { run_time = 1.5 }, { m.FadeOut(card_A), m.FadeOut(det_A) })
scene:remove(card_A, det_A)

-- A flip of orientation.
scene:add_fixed_in_frame_mobjects(card_B)
scene:play(m.FadeIn(card_B), { run_time = 0.8 })
apply_all(B, { run_time = 4, rate_func = m.linear })
scene:add_fixed_in_frame_mobjects(det_B)
scene:play(m.FadeIn(det_B, { shift = m.DOWN * 0.2 }))
scene:wait(1.2)
apply_all(B_inv, { run_time = 1.5 }, { m.FadeOut(card_B), m.FadeOut(det_B) })
scene:remove(card_B, det_B)

-- Volume in 3D.
scene:move_camera({
  phi = 62 * m.DEGREES, theta = -50 * m.DEGREES, zoom = 1.25, focus = { 0.8, 0.7, 1.3 }, run_time = 3,
  added_anims = { m.FadeOut(square), m.FadeOut(plane) },
})
scene:remove(square, plane)
cube_time = scene:duration()
scene:play(m.Create(z_axis), m.GrowArrow(k_hat), m.FadeIn(k_label), m.FadeIn(cube), { run_time = 1.5 })
scene:add_fixed_in_frame_mobjects(card_C)
scene:play(m.FadeIn(card_C), { run_time = 0.8 })
scene:begin_ambient_camera_rotation(0.12)
scene:play(
  m.ApplyMatrix(C, cube), m.ApplyMatrix(C, i_hat), m.ApplyMatrix(C, j_hat), m.ApplyMatrix(C, k_hat),
  { run_time = 4 }
)
scene:add_fixed_in_frame_mobjects(det_C)
scene:play(m.FadeIn(det_C, { shift = m.DOWN * 0.2 }))
scene:wait(5)
scene:stop_ambient_camera_rotation()

scene:install()
