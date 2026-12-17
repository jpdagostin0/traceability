-- Partial derivatives and tangent planes
--
-- Adapted from 3Blue1Brown's multivariable calculus lessons for Khan
-- Academy ("Partial derivatives and graphs"), drawing on _2017/gradient.py
-- (ExampleGraphHoldXConstant, ExampleGraphHoldYConstant,
-- TakePartialDerivatives) of github.com/3b1b/videos. CC BY-NC-SA 4.0, see
-- demos/LICENSE.
--
-- The saddle f(x, y) = 1 + (x^2 - y^2) / 4 over [-2, 2]^2 and the point
-- P = (1, 1, 1) on it. The plane y = 1 slices out a curve whose slope at P
-- is the partial derivative in x (1/2); the plane x = 1 slices out one whose
-- slope is the partial derivative in y (-1/2). The two tangent lines span
-- the tangent plane z = 1 + (x - 1)/2 - (y - 1)/2, and zooming in on P shows
-- the surface flattening onto it.

local m = require 'manim'

local DEG = m.DEGREES

local function f(x, y) return 1 + (x * x - y * y) / 4 end
local function fx(x, _) return x / 2 end
local function fy(_, y) return -y / 2 end

local R = 2
local X0, Y0 = 1, 1
local Z0 = f(X0, Y0)
local P = { X0, Y0, Z0 }
local SX, SY = fx(X0, Y0), fy(X0, Y0)

local X_COLOR, Y_COLOR = m.GREEN, m.RED

local scene = m.ThreeDScene({ title = 'Partial derivatives and tangent planes' })
scene:set_camera_orientation({ phi = 68 * DEG, theta = -58 * DEG, zoom = 0.95, focus = { 0, 0, 0.6 } })

local axes = m.ThreeDAxes({
  x_range = { -R, R, 1 }, y_range = { -R, R, 1 }, z_range = { 0, 2.6, 1 },
  x_length = 2 * R, y_length = 2 * R, z_length = 2.6,
})
local labels = m.VGroup(
  m.Tex('x', { font_size = 36, color = X_COLOR }):move_to({ R + 0.4, 0, 0 }),
  m.Tex('y', { font_size = 36, color = Y_COLOR }):move_to({ 0, R + 0.4, 0 }),
  m.Tex('z', { font_size = 36 }):move_to({ 0, 0, 2.95 })
)

local formula = m.Tex('f(x, y) = 1 + \\tfrac{1}{4}(x^2 - y^2)', { font_size = 30 })
formula:move_to({ 0, 3.45, 0 })
formula:fix_in_frame()

local surface = m.Surface(function(u, v) return { u, v, f(u, v) } end, {
  u_range = { -R, R }, v_range = { -R, R }, resolution = { 40, 40 }, color = m.BLUE_E, opacity = 0.88,
})
local mesh = m.VGroup()
for k = 0, 8 do
  local c = -R + 2 * R * k / 8
  local a, b = {}, {}
  for s = 0, 40 do
    local t = -R + 2 * R * s / 40
    a[#a + 1] = { t, c, f(t, c) }
    b[#b + 1] = { c, t, f(c, t) }
  end
  mesh:add(m.VMobject(a, { color = m.BLUE_B, stroke_width = 1.3, stroke_opacity = 0.75 }))
  mesh:add(m.VMobject(b, { color = m.BLUE_B, stroke_width = 1.3, stroke_opacity = 0.75 }))
end

scene:play(m.Create(axes), m.Write(labels), m.Write(formula), { run_time = 1.5 })
scene:play(m.Create(surface, { run_time = 2 }))
scene:play(m.Create(mesh, { lag_ratio = 0.03, run_time = 1.2 }))

-- The point P over (1, 1).
local base = m.Dot({ X0, Y0, 0 }, { color = m.YELLOW, radius = 0.06 })
local drop = m.DashedLine({ X0, Y0, 0 }, P, { color = m.YELLOW, stroke_width = 2 })
local dot = m.Dot(P, { color = m.YELLOW, radius = 0.08 })
local p_label = m.Tex('P', { font_size = 36, color = m.YELLOW }):move_to({ X0 + 0.25, Y0 - 0.25, Z0 + 0.35 })
scene:play(m.GrowFromCenter(base), m.Create(drop), m.GrowFromCenter(dot), m.Write(p_label))
scene:wait(0.5)

-- A vertical plane through P and the curve it cuts from the graph.
local function slice(along_x, color)
  local plane = m.Surface(function(u, v)
    -- Set a little behind the slice, as seen from the camera, so the curve
    -- and the tangent line stay in front of it.
    if along_x then return { u, Y0 + 0.03, v } end
    return { X0 - 0.03, u, v }
  end, { u_range = { -R, R }, v_range = { 0, 2.4 }, resolution = { 1, 1 }, color = m.GREY_B, opacity = 0.2 })
  local pts = {}
  for s = 0, 60 do
    local t = -R + 2 * R * s / 60
    pts[#pts + 1] = along_x and { t, Y0, f(t, Y0) + 0.01 } or { X0, t, f(X0, t) + 0.01 }
  end
  return plane, m.VMobject(pts, { color = color, stroke_width = 6 })
end

-- The tangent line at P along a direction, and a run-of-one, rise-of-slope step.
local function tangent(dir, slope, color)
  local d = m.vec(dir[1], dir[2], slope)
  local line = m.Line(m.vec(P[1], P[2], P[3]) - d * 1.3, m.vec(P[1], P[2], P[3]) + d * 1.3,
    { color = color, stroke_width = 5 })
  local corner = { P[1] + dir[1], P[2] + dir[2], P[3] }
  local tip = { corner[1], corner[2], P[3] + slope }
  local run = m.Line(P, corner, { color = m.WHITE, stroke_width = 3 })
  local rise = m.Line(corner, tip, { color = m.YELLOW, stroke_width = 4 })
  return line, m.VGroup(run, rise)
end

-- Hold y = 1: the slope along x.
local x_plane, x_curve = slice(true, X_COLOR)
local x_line, x_step = tangent({ 1, 0 }, SX, X_COLOR)
local hold_y = m.Tex('y = 1 \\text{ held fixed}', { font_size = 28, color = Y_COLOR })
hold_y:move_to({ 0, 2.95, 0 })
hold_y:fix_in_frame()
local slice_x = m.Tex('z = f(x, 1) = \\tfrac34 + \\tfrac14 x^2', { font_size = 28, color = X_COLOR })
slice_x:move_to({ 0, -3.1, 0 })
slice_x:fix_in_frame()
local px = m.Tex('\\frac{\\partial f}{\\partial x}(1, 1) = \\tfrac12', { font_size = 30, color = X_COLOR })
px:move_to({ 0, -3.1, 0 })
px:fix_in_frame()

scene:play(m.FadeIn(x_plane), m.Write(hold_y), surface:animate():set_opacity(0.3), mesh:animate():set_opacity(0.3))
scene:play(m.Create(x_curve), m.Write(slice_x), { run_time = 1.5 })
scene:move_camera({ phi = 84 * DEG, theta = -90 * DEG, zoom = 1.05, focus = { 0, 0, 0.9 }, run_time = 2.5 })
scene:play(m.Create(x_line), { run_time = 1.2 })
scene:play(m.Create(x_step), m.FadeOut(slice_x), m.Write(px), { run_time = 1.2 })
scene:wait(2)

-- Hold x = 1: the slope along y.
local y_plane, y_curve = slice(false, Y_COLOR)
local y_line, y_step = tangent({ 0, 1 }, SY, Y_COLOR)
local hold_x = m.Tex('x = 1 \\text{ held fixed}', { font_size = 28, color = X_COLOR })
hold_x:move_to({ 0, 2.95, 0 })
hold_x:fix_in_frame()
local slice_y = m.Tex('z = f(1, y) = \\tfrac54 - \\tfrac14 y^2', { font_size = 28, color = Y_COLOR })
slice_y:move_to({ 0, -3.1, 0 })
slice_y:fix_in_frame()
local py = m.Tex('\\frac{\\partial f}{\\partial y}(1, 1) = -\\tfrac12', { font_size = 30, color = Y_COLOR })
py:move_to({ 0, -3.1, 0 })
py:fix_in_frame()

scene:play(m.FadeOut(x_plane), m.FadeOut(x_step), m.FadeOut(px), m.FadeOut(hold_y))
scene:move_camera({
  phi = 70 * DEG, theta = -30 * DEG, zoom = 0.95, focus = { 0, 0, 0.6 }, run_time = 2,
  added_anims = { m.FadeIn(y_plane), m.Write(hold_x) },
})
scene:play(m.Create(y_curve), m.Write(slice_y), { run_time = 1.5 })
scene:move_camera({ phi = 84 * DEG, theta = 0 * DEG, zoom = 1.05, focus = { 0, 0, 0.9 }, run_time = 2.5 })
scene:play(m.Create(y_line), { run_time = 1.2 })
scene:play(m.Create(y_step), m.FadeOut(slice_y), m.Write(py), { run_time = 1.2 })
scene:wait(2)

-- The two tangent lines span the tangent plane.
local H = 1.3
local tplane = m.Surface(function(u, v)
  local x, y = X0 + u, Y0 + v
  return { x, y, Z0 + SX * u + SY * v }
end, { u_range = { -H, H }, v_range = { -H, H }, resolution = { 1, 1 }, color = m.YELLOW, opacity = 0.55 })
local plane_eq = m.Tex('z = 1 + \\tfrac12 (x - 1) - \\tfrac12 (y - 1)', { font_size = 30, color = m.YELLOW })
plane_eq:move_to({ 0, -3.1, 0 })
plane_eq:fix_in_frame()

scene:play(m.FadeOut(y_plane), m.FadeOut(y_step), m.FadeOut(py), m.FadeOut(hold_x))
scene:move_camera({
  phi = 62 * DEG, theta = 35 * DEG, zoom = 0.95, focus = { 0, 0, 0.6 }, run_time = 2.5,
  added_anims = { surface:animate():set_opacity(0.88), mesh:animate():set_opacity(0.75) },
})
scene:play(m.FadeIn(tplane), m.Write(plane_eq), { run_time = 1.5 })
scene:wait(1.5)

-- Zoom in on P: the surface and the plane become hard to tell apart.
scene:move_camera({
  phi = 72 * DEG, theta = 45 * DEG, zoom = 7, focus = P, run_time = 4,
  added_anims = { m.FadeOut(p_label), m.FadeOut(axes), m.FadeOut(labels), m.FadeOut(base), m.FadeOut(drop),
    m.FadeOut(formula), m.FadeOut(plane_eq), m.FadeOut(mesh), m.FadeOut(x_curve), m.FadeOut(y_curve),
    m.FadeOut(x_line), m.FadeOut(y_line), dot:animate():scale(0.25) },
})
scene:wait(2.5)
scene:move_camera({
  phi = 62 * DEG, theta = 35 * DEG, zoom = 0.95, focus = { 0, 0, 0.6 }, run_time = 3,
  added_anims = { m.FadeIn(axes), m.FadeIn(labels), m.FadeIn(p_label), m.FadeIn(formula), m.FadeIn(plane_eq),
    m.FadeIn(mesh), m.FadeIn(x_curve), m.FadeIn(y_curve), m.FadeIn(x_line), m.FadeIn(y_line),
    dot:animate():scale(4) },
})
scene:begin_ambient_camera_rotation(0.15)
scene:wait(4)
scene:stop_ambient_camera_rotation()

scene:install()
