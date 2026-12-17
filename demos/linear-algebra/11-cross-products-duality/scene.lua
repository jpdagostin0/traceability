-- Cross products in the light of linear transformations
--
-- Adapted from 3Blue1Brown's "Cross products in the light of linear
-- transformations" (Essence of Linear Algebra, chapter 11; scenes in
-- _2016/eola/chapter8p2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
--
-- Timeline (seconds):
--    0-4   v and w with their parallelogram; a third vector x grows and the
--          parallelepiped on x, v, w appears, with its signed volume
--    4-8   x slides parallel to the parallelogram: the volume does not change
--    8-14  x moves through the plane: the volume falls through 0 to negative
--          and comes back
--   14-19  the height of x above the plane, and the vector p = v x w: the
--          volume is p . x
--   19-29  the camera circles while x wanders, the readouts agreeing
local m = require 'manim'

local SAFE_X = 2.9 -- the reader's render is narrower than manim's frame
local function top_left(mob)
  mob:to_edge(m.UP, 0.3)
  return mob:set_x(-SAFE_X + mob:get_width() / 2)
end

local V_COLOR, W_COLOR, X_COLOR, P_COLOR = m.TEAL, m.MAROON_B, m.ORANGE, m.YELLOW

local v = m.vec(2, 0, 0.4)
local w = m.vec(0.4, 1.6, 0.3)
local p = m.cross(v, w)                    -- (-0.64, -0.44, 3.2)
local n = m.normalize(p)
local e1 = m.normalize(v)                  -- an orthonormal basis of the plane
local e2 = m.normalize(m.cross(n, e1))

-- x = a e1 + b e2 + h n; only h changes the volume det[x v w] = h |p|.
local a, b, h = m.ValueTracker(0.3), m.ValueTracker(0.4), m.ValueTracker(0)
local function x_now()
  return e1 * a:get_value() + e2 * b:get_value() + n * h:get_value()
end
local function volume() return m.dot(x_now(), p) end

local scene = m.ThreeDScene({ title = 'Cross products and duality' })
scene:set_camera_orientation({ phi = 64 * m.DEGREES, theta = -55 * m.DEGREES, zoom = 1.0, focus = { 0.6, 0.5, 1.2 } })

local floor = m.NumberPlane({ x_range = { -3, 4, 1 }, y_range = { -3, 4, 1 } })
floor:fade(0.8)
local z_axis = m.Line({ 0, 0, -2 }, { 0, 0, 3.6 }, { color = m.GREY_B, stroke_width = 2 })

local function face(c1, c2, c3, c4, color, opacity)
  return m.Polygon(c1, c2, c3, c4, { color = color, fill_color = color, fill_opacity = opacity, stroke_width = 1.5 })
end
local base = face(m.ORIGIN, v, v + w, w, m.GREY_B, 0.35)
local v_arrow = m.Vector(v, { color = V_COLOR, tip_length = 0.22 })
local w_arrow = m.Vector(w, { color = W_COLOR, tip_length = 0.22 })
local v_label = m.Tex('\\vec v', { color = V_COLOR, font_size = 36 }):move_to(v + m.vec(0.3, -0.3, 0))
local w_label = m.Tex('\\vec w', { color = W_COLOR, font_size = 36 }):move_to(w + m.vec(-0.2, 0.3, 0.1))

local x_arrow = m.always_redraw(function()
  local x = x_now()
  if m.norm(x) < 0.05 then return m.Dot(m.ORIGIN, { color = X_COLOR, radius = 0.05 }) end
  return m.Vector(x, { color = X_COLOR, tip_length = 0.22 })
end)
local x_label = m.always_redraw(function()
  return m.Tex('\\vec x', { color = X_COLOR, font_size = 36 }):move_to(x_now() + m.vec(-0.25, 0, 0.25))
end)
local solid = m.always_redraw(function()
  local x = x_now()
  local color = volume() >= 0 and X_COLOR or m.RED
  return m.VGroup(
    face(x, x + v, x + v + w, x + w, color, 0.18),
    face(m.ORIGIN, v, x + v, x, color, 0.18),
    face(w, v + w, x + v + w, x + w, color, 0.18),
    face(m.ORIGIN, w, x + w, x, color, 0.18),
    face(v, v + w, x + v + w, x + v, color, 0.18)
  )
end)
local readout = m.always_redraw(function()
  local d = volume()
  local t = m.Tex(string.format('\\det[\\,\\vec x\\ \\vec v\\ \\vec w\\,] = %.2f', d), {
    font_size = 34, color = d >= 0 and X_COLOR or m.RED_B,
  })
  return top_left(t):fix_in_frame()
end)

-- Part 1: the parallelogram, then x and the parallelepiped.
scene:add(floor, z_axis, base, v_arrow, w_arrow, v_label, w_label)
scene:wait(1)
scene:add(solid, x_arrow, x_label)
scene:add_fixed_in_frame_mobjects(readout)
scene:play(h:animate():set_value(1), { run_time = 3 })

-- Part 2: sliding parallel to the plane changes nothing.
scene:play(a:animate():set_value(1.6), b:animate():set_value(-0.2), { run_time = 2 })
scene:play(a:animate():set_value(0.3), b:animate():set_value(0.4), { run_time = 2 })

-- Part 3: through the plane and back.
scene:play(h:animate():set_value(-0.7), { run_time = 3 })
scene:wait(0.5)
scene:play(h:animate():set_value(1), { run_time = 2.5 })

-- Part 4: the height, and p = v x w.
local height = m.always_redraw(function()
  local x = x_now()
  return m.DashedLine(x, x - n * h:get_value(), { color = X_COLOR, stroke_width = 2.5 })
end)
local p_arrow = m.Vector(p, { color = P_COLOR, tip_length = 0.28 })
-- Right of the shaft (the camera's right is about (0.82, 0.57, 0)): the
-- reader's narrow render cuts off anything far to the left.
local p_label = m.Tex('\\vec p = \\vec v\\times\\vec w', { color = P_COLOR, font_size = 34 })
  :move_to(p * 0.72 + m.vec(0.82, 0.57, 0) * 1.0)
local dot_readout = m.always_redraw(function()
  local t = m.Tex(string.format('\\vec p\\cdot\\vec x = %.2f', m.dot(p, x_now())), { font_size = 34, color = P_COLOR })
  -- Placed directly: an always_redraw mobject has no bounds to sit below.
  return top_left(t):shift(m.DOWN * 0.6):fix_in_frame()
end)
scene:play(m.Create(height), { run_time = 1.5 })
scene:play(m.GrowArrow(p_arrow), m.FadeIn(p_label), { run_time = 2 })
scene:add_fixed_in_frame_mobjects(dot_readout)
scene:play(m.FadeIn(dot_readout), { run_time = 1 })
scene:wait(0.5)

-- Part 5: x wanders; the two readouts agree.
scene:begin_ambient_camera_rotation(0.08)
scene:play(a:animate():set_value(-0.8), h:animate():set_value(1.6), { run_time = 3 })
scene:play(b:animate():set_value(1.4), h:animate():set_value(0.5), { run_time = 3 })
scene:play(a:animate():set_value(0.3), b:animate():set_value(0.4), h:animate():set_value(1), { run_time = 3 })
scene:wait(1)
scene:stop_ambient_camera_rotation()

scene:install()
