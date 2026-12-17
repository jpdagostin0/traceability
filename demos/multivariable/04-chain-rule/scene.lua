-- The multivariable chain rule
--
-- Adapted from 3Blue1Brown's multivariable calculus lessons for Khan
-- Academy ("Multivariable chain rule intuition", "Vector form of the
-- multivariable chain rule"), drawing on _2018/mvcr.py and _2017/gradient.py
-- of github.com/3b1b/videos. CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- f(x, y) = x^2 y over the disk of radius 1.25 and the unit circle
-- r(t) = (cos t, sin t), with the plane of inputs drawn as a floor below the
-- graph. A point runs round the circle on the floor while its lift runs
-- along the graph, and a
-- panel below plots the height h(t) = f(r(t)) against t. At t = pi/4 the
-- velocity r'(t), its components dx/dt and dy/dt, and the gradient appear,
-- and the slope of h is assembled as grad f . r' = -sqrt(2)/4.

local m = require 'manim'

local DEG = m.DEGREES
local sin, cos, sqrt, PI, TAU, floor = math.sin, math.cos, math.sqrt, math.pi, 2 * math.pi, math.floor

local function f(x, y) return x * x * y end
local function h(t) return f(cos(t), sin(t)) end
local function dh(t) return -2 * cos(t) * sin(t) ^ 2 + cos(t) ^ 3 end

local R = 1.25 -- radius of the disk the graph is drawn over
local FLOOR = -1 -- height at which the plane of inputs is drawn
local T0 = PI / 4
local X0, Y0 = cos(T0), sin(T0)
local Z0 = f(X0, Y0)
local FX, FY = 2 * X0 * Y0, X0 * X0 -- 1 and 1/2
local VX, VY = -sin(T0), cos(T0)
local SLOPE = dh(T0) -- -sqrt(2)/4

local X_COLOR, Y_COLOR = m.GREEN, m.RED

local scene = m.ThreeDScene({ title = 'The multivariable chain rule' })
scene:set_camera_orientation({ phi = 62 * DEG, theta = -55 * DEG, zoom = 1.15, focus = { 0, 0, -0.85 } })

local E = R + 0.35
local axes = m.VGroup(
  m.Polygon({ -E, -E, FLOOR }, { E, -E, FLOOR }, { E, E, FLOOR }, { -E, E, FLOOR },
    { color = m.GREY_D, stroke_width = 1, fill_color = m.GREY_E, fill_opacity = 0.5 }),
  m.Line({ -E, 0, FLOOR }, { E, 0, FLOOR }, { color = m.GREY_B, stroke_width = 2 }),
  m.Line({ 0, -E, FLOOR }, { 0, E, FLOOR }, { color = m.GREY_B, stroke_width = 2 }),
  m.Line({ 0, 0, FLOOR }, { 0, 0, 0.9 }, { color = m.GREY_B, stroke_width = 2 })
)
local labels = m.VGroup(
  m.Tex('x', { font_size = 32, color = X_COLOR }):move_to({ E + 0.25, 0, FLOOR }),
  m.Tex('y', { font_size = 32, color = Y_COLOR }):move_to({ 0, E + 0.25, FLOOR }),
  m.Tex('z', { font_size = 32 }):move_to({ 0, 0, 1.1 })
)
local formula = m.Tex('f(x, y) = x^2 y', { font_size = 30 })
formula:move_to({ 0, 3.45, 0 })
formula:fix_in_frame()

local function polar(rho, th)
  local x, y = rho * cos(th), rho * sin(th)
  return { x, y, f(x, y) }
end
local surface = m.Surface(polar, {
  u_range = { 0, R }, v_range = { 0, TAU }, resolution = { 16, 64 }, color = m.BLUE_E, opacity = 0.75,
})
local mesh = m.VGroup()
for k = 1, 5 do
  local rho, ring = R * k / 5, {}
  for s = 0, 72 do ring[#ring + 1] = polar(rho, TAU * s / 72) end
  mesh:add(m.VMobject(ring, { color = m.BLUE_B, stroke_width = 1.2, stroke_opacity = 0.6 }))
end
for k = 0, 11 do
  local spoke = {}
  for s = 0, 12 do spoke[#spoke + 1] = polar(R * s / 12, TAU * k / 12) end
  mesh:add(m.VMobject(spoke, { color = m.BLUE_B, stroke_width = 1.2, stroke_opacity = 0.6 }))
end

scene:play(m.Create(axes), m.Write(labels), m.Write(formula), { run_time = 1.5 })
scene:play(m.Create(surface, { run_time = 2 }))
scene:play(m.Create(mesh, { lag_ratio = 0.03, run_time = 1 }))

-- The path in the plane and its lift onto the graph.
local circle_pts, lift_pts = {}, {}
for s = 0, 96 do
  local t = TAU * s / 96
  circle_pts[#circle_pts + 1] = { cos(t), sin(t), FLOOR + 0.01 }
  lift_pts[#lift_pts + 1] = { cos(t), sin(t), h(t) + 0.02 }
end
local circle = m.VMobject(circle_pts, { color = m.WHITE, stroke_width = 3.5 })
local lift = m.VMobject(lift_pts, { color = m.YELLOW, stroke_width = 5 })
local path_label = m.Tex('\\mathbf r(t) = (\\cos t, \\sin t)', { font_size = 28 })
path_label:move_to({ 0, 2.95, 0 })
path_label:fix_in_frame()
scene:play(m.Create(circle), m.Write(path_label), { run_time = 1.5 })
scene:play(m.TransformFromCopy(circle, lift, { run_time = 1.5 }))
scene:wait(0.5)

-- The panel: h(t) = f(r(t)) against t, fixed below the scene.
local PX0, PY0, PW, PH = -2.5, -2.85, 4.8, 1.4 -- left end of the t axis, height of h = 0, sizes
local function panel(t, v) return { PX0 + PW * t / TAU, PY0 + PH * v / 0.9, 0 } end
local h_pts = {}
for s = 0, 120 do
  local t = TAU * s / 120
  h_pts[#h_pts + 1] = panel(t, h(t))
end
local ticks = m.VGroup()
for k = 1, 4 do
  ticks:add(m.Line(panel(k * PI / 2, -0.05), panel(k * PI / 2, 0.05), { color = m.GREY_B, stroke_width = 2 }))
end
local panel_group = m.VGroup(
  m.Rectangle({ width = PW + 0.6, height = 2 * PH * 0.5 / 0.9 + 0.4, color = m.GREY_D, stroke_width = 1.5 }):move_to({ PX0 + PW / 2, PY0, 0 }),
  m.Line(panel(0, 0), panel(TAU + 0.25, 0), { color = m.GREY_B, stroke_width = 2 }),
  m.Line(panel(0, -0.5), panel(0, 0.5), { color = m.GREY_B, stroke_width = 2 }),
  ticks,
  m.VMobject(h_pts, { color = m.YELLOW, stroke_width = 3 }),
  m.Tex('t', { font_size = 24 }):move_to(panel(TAU + 0.45, 0)),
  m.Tex('\\tfrac{\\pi}{4}', { font_size = 20 }):move_to(panel(PI / 4, -0.2)),
  m.Tex('h(t) = f(\\mathbf r(t))', { font_size = 24, color = m.YELLOW }):move_to(panel(4.6, 0.33))
)
panel_group:fix_in_frame()

local time = m.ValueTracker(0)
local mover = m.always_redraw(function()
  local t = time:get_value()
  local x, y = cos(t), sin(t)
  local z = h(t)
  local tp = t % TAU
  return m.VGroup(
    m.Dot({ x, y, FLOOR + 0.02 }, { color = m.WHITE, radius = 0.06 }),
    m.DashedLine({ x, y, FLOOR }, { x, y, z }, { color = m.YELLOW, stroke_width = 2 }),
    m.Dot({ x, y, z + 0.03 }, { color = m.YELLOW, radius = 0.08 }),
    m.Dot(panel(tp, h(tp)), { color = m.YELLOW, radius = 0.06 }):fix_in_frame()
  )
end)
scene:play(m.FadeIn(panel_group), m.FadeIn(mover), { run_time = 1.5 })
scene:play(m.ChangeValue(time, TAU, { run_time = 7, rate_func = m.linear }))
scene:wait(0.5)
scene:move_camera({
  phi = 38 * DEG, theta = -80 * DEG, zoom = 1.25, focus = { 0.2, 0, -1.5 }, run_time = 2,
  added_anims = { m.ChangeValue(time, TAU + T0), surface:animate():set_opacity(0.35), mesh:animate():set_opacity(0.3) },
})

-- At t = pi/4: the velocity and its components.
local base = { X0, Y0, FLOOR + 0.02 }
local vel = m.Arrow(base, { X0 + VX, Y0 + VY, FLOOR + 0.02 }, { buff = 0, color = m.WHITE, stroke_width = 4, tip_length = 0.16 })
local vx = m.Arrow(base, { X0 + VX, Y0, FLOOR + 0.02 }, { buff = 0, color = X_COLOR, stroke_width = 4, tip_length = 0.14 })
local vy = m.Arrow({ X0 + VX, Y0, FLOOR + 0.02 }, { X0 + VX, Y0 + VY, FLOOR + 0.02 },
  { buff = 0, color = Y_COLOR, stroke_width = 4, tip_length = 0.14 })
local vel_text = m.Tex("\\mathbf r'(\\tfrac{\\pi}{4}) = (\\textcolor{#83C167}{-0.71},\\ \\textcolor{#FC6255}{0.71})",
  { font_size = 28 })
vel_text:move_to({ 0, 2.95, 0 })
vel_text:fix_in_frame()
scene:play(m.GrowArrow(vel), m.FadeOut(path_label), m.Write(vel_text), { run_time = 1.5 })
scene:play(m.GrowArrow(vx), m.GrowArrow(vy))
scene:wait(1)

-- The gradient there.
local grad = m.Arrow(base, { X0 + FX, Y0 + FY, FLOOR + 0.02 }, { buff = 0, color = m.YELLOW, stroke_width = 5, tip_length = 0.18 })
local grad_text = m.Tex('\\nabla f(\\mathbf r(\\tfrac{\\pi}{4})) = (1,\\ 0.5)', { font_size = 28, color = m.YELLOW })
grad_text:move_to({ 0, 2.95, 0 })
grad_text:fix_in_frame()
scene:play(m.GrowArrow(grad), m.FadeOut(vel_text), m.Write(grad_text), { run_time = 1.5 })
scene:wait(1)

-- The chain rule, the tangent to the lifted path and the slope of h.
local rule = m.VGroup(
  m.Tex("h'(\\tfrac{\\pi}{4}) = \\nabla f \\cdot \\mathbf r' \\approx -0.35", { font_size = 26 }):move_to({ 0, 2.95, 0 }),
  m.Tex('(1)(-0.71) + (0.5)(0.71)', { font_size = 24 }):move_to({ 0, 2.5, 0 })
)
rule:fix_in_frame()
local d = m.vec(VX, VY, SLOPE)
local p0 = m.vec(X0, Y0, Z0 + 0.03)
local tangent3d = m.Arrow(p0, p0 + d, { buff = 0, color = m.YELLOW, stroke_width = 5, tip_length = 0.18 })
local back3d = m.DashedLine(p0 - d * 0.8, p0, { color = m.YELLOW, stroke_width = 3 })
local tangent_panel = m.Line(panel(T0 - 0.6, h(T0) - 0.6 * SLOPE), panel(T0 + 0.9, h(T0) + 0.9 * SLOPE),
  { color = m.WHITE, stroke_width = 3 })
tangent_panel:fix_in_frame()
scene:play(m.FadeOut(grad_text), m.Write(rule), { run_time = 1.5 })
scene:move_camera({
  phi = 64 * DEG, theta = -55 * DEG, zoom = 1.15, focus = { 0, 0, -0.85 }, run_time = 1.5,
  added_anims = { m.GrowArrow(tangent3d), m.Create(back3d), m.Create(tangent_panel),
    surface:animate():set_opacity(0.75), mesh:animate():set_opacity(0.6) },
})
scene:wait(2)

scene:move_camera({ phi = 70 * DEG, theta = 20 * DEG, run_time = 3 })
scene:begin_ambient_camera_rotation(0.15)
scene:wait(5)
scene:stop_ambient_camera_rotation()

scene:install()
