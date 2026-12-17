-- Dot products and duality
--
-- Adapted from 3Blue1Brown's "Dot products and duality" (Essence of Linear
-- Algebra, chapter 9; scenes in _2016/eola/chapter7.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- Timeline (seconds):
--    0-13  w turns around the origin; its projection onto v and the readout
--          of v . w change sign as w crosses the perpendicular to v
--   13-17  a tilted number line through the unit vector u replaces v and w
--   17-25  zoomed in: i-hat and j-hat drop perpendicularly onto it, landing
--          on u_x and u_y
--   25-36  projecting the whole plane onto the line: the grid collapses onto
--          it, and a row of dots lands on evenly spaced numbers
local m = require 'manim'

local SAFE_X = 2.9 -- the reader's render is narrower than manim's frame
local function top_left(mob)
  mob:to_edge(m.UP, 0.3)
  return mob:set_x(-SAFE_X + mob:get_width() / 2)
end
local function below(mob, above)
  return mob:next_to(above, m.DOWN, 0.2):align_to(above, m.LEFT)
end

local scene = m.ThreeDScene({ title = 'Dot products and duality' })
scene:set_camera_orientation({ phi = 0, theta = -90 * m.DEGREES, zoom = 0.95, focus = { 0.4, 0.6, 0 } })

local plane = m.NumberPlane({ x_range = { -7, 7, 1 }, y_range = { -6, 6, 1 } })
plane.background_lines:set_stroke(m.BLUE_D, 2, 0.45)

-- Part 1: v fixed, w turning at radius 2.
local v = m.vec(3, 1, 0)
local v_arrow = m.Vector(v, { color = m.YELLOW, tip_length = 0.25 })
local v_label = m.Tex('\\vec v', { color = m.YELLOW, font_size = 40 }):move_to(v + m.vec(0.3, -0.35, 0))
local v_line = m.Line(v * -2, v * 2, { color = m.YELLOW, stroke_width = 1.5, stroke_opacity = 0.5 })
local angle = m.ValueTracker(70 * m.DEGREES)
local function w_now()
  local a = angle:get_value()
  return m.vec(2 * math.cos(a), 2 * math.sin(a), 0)
end
local function proj_now()
  local w = w_now()
  return v * (m.dot(v, w) / m.dot(v, v))
end
local w_arrow = m.always_redraw(function()
  return m.Vector(w_now(), { color = m.TEAL, tip_length = 0.25 })
end)
local w_label = m.always_redraw(function()
  local w = w_now()
  return m.Tex('\\vec w', { color = m.TEAL, font_size = 40 }):move_to(w * 1.18)
end)
local drop = m.always_redraw(function()
  return m.DashedLine(w_now(), proj_now(), { color = m.GREY_B, stroke_width = 2 })
end)
local shadow = m.always_redraw(function()
  local d = m.dot(v, w_now())
  return m.Line(m.ORIGIN, proj_now(), { color = d >= 0 and m.GREEN or m.RED, stroke_width = 8 })
end)
local readout = m.always_redraw(function()
  local d = m.dot(v, w_now())
  local t = m.Tex(string.format('\\vec v\\cdot\\vec w = %.2f', d), {
    font_size = 36, color = d >= 0 and m.GREEN or m.RED_B,
  })
  return top_left(t):fix_in_frame()
end)

scene:add(plane, v_line, v_arrow, v_label)
scene:play(m.GrowArrow(w_arrow), m.FadeIn(w_label), { run_time = 1 })
scene:add(drop, shadow)
scene:add_fixed_in_frame_mobjects(readout)
scene:wait(1.5)
scene:play(angle:animate():set_value(150 * m.DEGREES), { run_time = 4 })
scene:wait(1)
scene:play(angle:animate():set_value(15 * m.DEGREES), { run_time = 4 })
scene:wait(1)

-- Part 2: the number line through u-hat.
local ua = math.atan2(1, 2)              -- u-hat along (2, 1)
local u = m.vec(math.cos(ua), math.sin(ua), 0)
local n = m.vec(u[2], -u[1], 0)         -- the line's normal, below-right
local line = m.NumberLine({ x_range = { -5, 5, 1 }, color = m.GREY_A })
line:rotate(ua, { about_point = m.ORIGIN })
-- The numbers are separate so they can step aside while the scene zooms in.
local numbers = m.VGroup()
for k = -5, 5 do
  if k ~= 0 then
    numbers:add(m.Tex(tostring(k), { font_size = 28, color = m.GREY_A }):move_to(u * k + n * 0.35))
  end
end
local u_arrow = m.Vector(u, { color = m.YELLOW, tip_length = 0.22, stroke_width = 7 })
local u_label = m.Tex('\\hat u', { color = m.YELLOW, font_size = 40 }):move_to(u * 1.1 - n * 0.4)
local card = top_left(m.Tex('\\hat u = (u_x, u_y)', { font_size = 36, color = m.YELLOW }))

scene:play(m.FadeOut(w_arrow), m.FadeOut(w_label), m.FadeOut(drop), m.FadeOut(shadow), m.FadeOut(readout),
  m.FadeOut(v_arrow), m.FadeOut(v_label), m.FadeOut(v_line), { run_time = 1 })
scene:remove(w_arrow, w_label, drop, shadow, readout, v_arrow, v_label, v_line)
scene:add_fixed_in_frame_mobjects(card)
scene:play(m.Create(line), m.FadeIn(numbers), m.GrowArrow(u_arrow), m.FadeIn(u_label), m.FadeIn(card), { run_time = 2 })
scene:wait(1)

-- Part 3: where i-hat and j-hat land.
local i_hat = m.Vector({ 1, 0, 0 }, { color = m.GREEN, tip_length = 0.22 })
local j_hat = m.Vector({ 0, 1, 0 }, { color = m.RED, tip_length = 0.22 })
local i_foot = u * u[1]
local j_foot = u * u[2]
local i_drop = m.DashedLine({ 1, 0, 0 }, i_foot, { color = m.GREEN, stroke_width = 2 })
local j_drop = m.DashedLine({ 0, 1, 0 }, j_foot, { color = m.RED, stroke_width = 2 })
local i_dot = m.Dot(i_foot, { color = m.GREEN, radius = 0.08 })
local j_dot = m.Dot(j_foot, { color = m.RED, radius = 0.08 })
local i_text = m.Tex('u_x', { color = m.GREEN, font_size = 20 }):move_to(i_foot - n * 0.2)
local j_text = m.Tex('u_y', { color = m.RED, font_size = 20 }):move_to((m.vec(0, 1, 0) + j_foot) / 2 + u * 0.15)
local row = below(m.Tex('\\begin{bmatrix} u_x & u_y \\end{bmatrix}', { font_size = 36 }), card)

scene:move_camera({ phi = 0, theta = -90 * m.DEGREES, zoom = 2.6, focus = { 0.5, 0.45, 0 }, run_time = 1.5,
  added_anims = { m.GrowArrow(i_hat), m.GrowArrow(j_hat), m.FadeOut(numbers),
    u_label:animate():scale(0.5):move_to(u * 1.25 - n * 0.2) } })
scene:play(m.Create(i_drop), m.Create(j_drop), { run_time = 1.5 })
scene:play(m.FadeIn(i_dot), m.FadeIn(j_dot), m.FadeIn(i_text), m.FadeIn(j_text), { run_time = 1 })
scene:add_fixed_in_frame_mobjects(row)
scene:play(m.FadeIn(row, { shift = m.DOWN * 0.2 }), { run_time = 1 })
scene:wait(2.5)

-- Part 4: project the whole plane, and a row of dots, onto the line.
local P = { { u[1] * u[1], u[1] * u[2], 0 }, { u[1] * u[2], u[2] * u[2], 0 }, { 0, 0, 0 } }
local grid = m.NumberPlane({ x_range = { -4, 4, 1 }, y_range = { -3, 3, 1 } })
grid.background_lines:set_stroke(m.TEAL, 2, 0.6)
local dots = m.VGroup()
for s = -3, 3 do
  dots:add(m.Dot({ -1 + 0.8 * s, 1.5, 0 }, { color = m.YELLOW, radius = 0.07 }))
end
scene:play(m.FadeOut(i_drop), m.FadeOut(j_drop), m.FadeOut(i_dot), m.FadeOut(j_dot), m.FadeOut(i_text),
  m.FadeOut(j_text), m.FadeIn(grid), m.FadeIn(dots), { run_time = 1.2 })
scene:remove(i_drop, j_drop, i_dot, j_dot, i_text, j_text)
scene:move_camera({ phi = 0, theta = -90 * m.DEGREES, zoom = 0.95, focus = { 0.4, 0.6, 0 }, run_time = 1.5,
  added_anims = { m.FadeIn(numbers), u_label:animate():scale(2):move_to(u * 1.1 - n * 0.4) } })
scene:play(m.ApplyMatrix(P, grid), m.ApplyMatrix(P, dots), m.ApplyMatrix(P, i_hat), m.ApplyMatrix(P, j_hat),
  { run_time = 4 })
scene:wait(4)

scene:install()
