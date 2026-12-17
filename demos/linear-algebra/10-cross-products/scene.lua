-- Cross products
--
-- Adapted from 3Blue1Brown's "Cross products" (Essence of Linear Algebra,
-- chapter 10; scenes in _2016/eola/chapter8.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- Timeline (seconds):
--    0-12  in the plane: the parallelogram of v and w and its signed area,
--          which turns negative when w swings clockwise past v
--   12-16  the camera tilts into space
--   16-23  v and w in space; their cross product grows out of the
--          parallelogram, perpendicular to it, as long as its area
--   23-36  w turns: the cross product follows, shrinks to zero when w lines up
--          with v, and comes back pointing the other way
local m = require 'manim'

local SAFE_X = 2.9 -- the reader's render is narrower than manim's frame
local function top_left(mob)
  mob:to_edge(m.UP, 0.3)
  return mob:set_x(-SAFE_X + mob:get_width() / 2)
end
local function below(mob, above)
  return mob:next_to(above, m.DOWN, 0.2):align_to(above, m.LEFT)
end

local V_COLOR, W_COLOR, X_COLOR = m.TEAL, m.MAROON_B, m.YELLOW

local function parallelogram(v, w, color, opacity)
  return m.Polygon(m.ORIGIN, v, v + w, w, {
    color = color, fill_color = color, fill_opacity = opacity, stroke_width = 2,
  })
end

local scene = m.ThreeDScene({ title = 'Cross products' })
scene:set_camera_orientation({ phi = 0, theta = -90 * m.DEGREES, zoom = 1.0, focus = { 1.2, 1.0, 0 } })

local plane = m.NumberPlane({ x_range = { -6, 7, 1 }, y_range = { -5, 6, 1 } })
plane.background_lines:set_stroke(m.BLUE_D, 2, 0.4)

-- Part 1: the plane. v fixed, w turning at its own length sqrt(5).
local v2 = m.vec(3, 1, 0)
local w_angle = m.ValueTracker(math.atan2(2, 1))
local function w2_now()
  local a = w_angle:get_value()
  return m.vec(math.sqrt(5) * math.cos(a), math.sqrt(5) * math.sin(a), 0)
end
local function det2()
  local w = w2_now()
  return v2[1] * w[2] - v2[2] * w[1]
end
local v2_arrow = m.Vector(v2, { color = V_COLOR, tip_length = 0.25 })
local v2_label = m.Tex('\\vec v', { color = V_COLOR, font_size = 40 }):move_to(v2 + m.vec(0.3, -0.35, 0))
local w2_arrow = m.always_redraw(function()
  return m.Vector(w2_now(), { color = W_COLOR, tip_length = 0.25 })
end)
local w2_label = m.always_redraw(function()
  return m.Tex('\\vec w', { color = W_COLOR, font_size = 40 }):move_to(w2_now() * 1.2)
end)
local area2 = m.always_redraw(function()
  return parallelogram(v2, w2_now(), det2() >= 0 and X_COLOR or m.RED, 0.35)
end)
local readout2 = m.always_redraw(function()
  local d = det2()
  local t = m.Tex(string.format('\\vec v\\times\\vec w = %.2f', d), {
    font_size = 36, color = d >= 0 and X_COLOR or m.RED_B,
  })
  return top_left(t):fix_in_frame()
end)

scene:add(plane, area2, v2_arrow, v2_label, w2_arrow, w2_label)
scene:add_fixed_in_frame_mobjects(readout2)
scene:wait(2.5)
scene:play(w_angle:animate():set_value(-35 * m.DEGREES), { run_time = 4 })
scene:wait(1.5)
scene:play(w_angle:animate():set_value(math.atan2(2, 1)), { run_time = 3 })
scene:wait(1)

-- Part 2: into space.
local axes = m.VGroup(
  m.Line({ -3, 0, 0 }, { 3, 0, 0 }, { color = m.GREY_B, stroke_width = 2 }),
  m.Line({ 0, -3, 0 }, { 0, 3, 0 }, { color = m.GREY_B, stroke_width = 2 }),
  m.Line({ 0, 0, -2.5 }, { 0, 0, 3 }, { color = m.GREY_B, stroke_width = 2 })
)
local floor = m.NumberPlane({ x_range = { -3, 3, 1 }, y_range = { -3, 3, 1 } })
floor:fade(0.75)
scene:move_camera({
  phi = 60 * m.DEGREES, theta = -35 * m.DEGREES, zoom = 1.3, focus = { 0.1, 0.1, 0.8 }, run_time = 3.5,
  added_anims = { m.FadeOut(plane), m.FadeOut(area2), m.FadeOut(v2_arrow), m.FadeOut(v2_label), m.FadeOut(w2_arrow),
    m.FadeOut(w2_label), m.FadeOut(readout2), m.FadeIn(floor), m.FadeIn(axes) },
})
scene:remove(plane, area2, v2_arrow, v2_label, w2_arrow, w2_label, readout2)

-- Part 3: v and w in space and their cross product. w lies on a cone
-- around the z axis, at angle `turn` from the x axis.
local v = m.vec(1.5, 0, 0.5)
local turn = m.ValueTracker(90 * m.DEGREES)
local function w_now()
  local a = turn:get_value()
  return m.vec(1.5 * math.cos(a), 1.5 * math.sin(a), 0.5)
end
local function cross_now() return m.cross(v, w_now()) end

local v_arrow = m.Vector(v, { color = V_COLOR, tip_length = 0.22 })
local v_label = m.Tex('\\vec v', { color = V_COLOR, font_size = 36 }):move_to(v * 1.25 + m.vec(0, -0.2, 0))
local w_arrow = m.always_redraw(function()
  return m.Vector(w_now(), { color = W_COLOR, tip_length = 0.22 })
end)
local w_label = m.always_redraw(function()
  return m.Tex('\\vec w', { color = W_COLOR, font_size = 36 }):move_to(w_now() * 1.25)
end)
local area = m.always_redraw(function()
  return parallelogram(v, w_now(), m.GREY_B, 0.3)
end)
local grow = m.ValueTracker(0)
local cross_arrow = m.always_redraw(function()
  local c = cross_now() * grow:get_value()
  if m.norm(c) < 0.05 then return m.Dot(m.ORIGIN, { color = X_COLOR, radius = 0.06 }) end
  return m.Vector(c, { color = X_COLOR, tip_length = 0.25 })
end)
local cross_label = m.always_redraw(function()
  local c = cross_now() * grow:get_value()
  local t = m.Tex('\\vec v\\times\\vec w', { color = X_COLOR, font_size = 36 })
  t:set_opacity(m.norm(c) > 0.4 and grow:get_value() or 0)
  -- Beside the shaft, toward the camera's right, clear of the card above.
  return t:move_to(c * 0.7 + m.vec(0.57, 0.82, 0) * 0.65)
end)
local card = top_left(m.Tex('\\|\\vec v\\times\\vec w\\| = \\text{area}', { font_size = 36, color = X_COLOR }))
local readout = m.always_redraw(function()
  local t = m.Tex(string.format('= %.2f', m.norm(cross_now())), { font_size = 36, color = X_COLOR })
  return below(t, card):fix_in_frame()
end)

scene:play(m.GrowArrow(v_arrow), m.FadeIn(v_label), m.FadeIn(w_arrow), m.FadeIn(w_label), m.FadeIn(area),
  { run_time = 1.5 })
scene:add(cross_arrow, cross_label)
scene:play(grow:animate():set_value(1), { run_time = 2 })
scene:add_fixed_in_frame_mobjects(card, readout)
scene:play(m.FadeIn(card), m.FadeIn(readout), { run_time = 1 })
scene:wait(2.5)

-- Part 4: w turns past v; the cross product follows and flips.
scene:play(turn:animate():set_value(-80 * m.DEGREES), { run_time = 6 })
scene:wait(1.5)
scene:play(turn:animate():set_value(90 * m.DEGREES), { run_time = 4 })
scene:wait(1.5)

scene:install()
