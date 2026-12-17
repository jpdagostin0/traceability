-- Parametric curves and surfaces
--
-- Adapted from 3Blue1Brown's (Grant Sanderson's) multivariable calculus
-- videos for Khan Academy, "Parametric surfaces" and the parametric curve
-- playground (scenes in _2015/ka_playgrounds/parametric_curves.py and
-- _2020/surface_play.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- A position vector sweeps out a spiral with its velocity riding along, the
-- spiral lifts into a helix, then the square of parameters (t, s) rolls into
-- a tube and bends into the torus
--   r(t, s) = ((R + r cos s) cos t, (R + r cos s) sin t, r sin s),
-- and the two tangent vectors and their cross product appear at one point.
local m = require 'manim'

local sin, cos, sqrt, PI, TAU = math.sin, math.cos, math.sqrt, math.pi, 2 * math.pi
local R, r = 2, 1
local SURFACE = m.interpolate_color(m.BLUE_E, m.BLACK, 0.35)
local T0, S0 = PI / 4, PI / 3 -- the point where the tangent vectors are drawn

local scene = m.ThreeDScene({ title = 'Parametric curves and surfaces' })
scene:set_camera_orientation({ phi = 0, theta = -90 * m.DEGREES, zoom = 0.6, focus = { 0, 0.9, 0 } })

-- Curves: u in [0, 1] runs along both, so the spiral can morph into the helix.
local function spiral(u)
  local t = 10 * u
  return 0.5 * t * cos(t), 0.5 * t * sin(t), 0
end
local function helix(u)
  local t = 4 * PI * u
  return 2 * cos(t), 2 * sin(t), 0.3 * t
end
local function curve_point(u, k)
  local ax, ay, az = spiral(u)
  if k <= 0 then return ax, ay, az end
  local bx, by, bz = helix(u)
  return ax + (bx - ax) * k, ay + (by - ay) * k, az + (bz - az) * k
end

-- The square of parameters, rolled by `alpha` (around s) and bent by `beta`
-- (around t); at alpha = beta = 1 it is the torus above.
local function sheet(t, s, alpha, beta)
  local a = r * (s - PI / 2)
  local yl, zl
  if alpha < 1e-4 then
    yl, zl = -a, 0
  else
    local rho = r / alpha
    yl, zl = -rho * sin(a / rho), -rho * (1 - cos(a / rho)) + alpha * r
  end
  local b = R * (t - PI)
  local qx, qy, th
  if beta < 1e-4 then
    qx, qy, th = 0, -b, 0
  else
    local rho = R / beta
    th = b / rho
    qx, qy = rho * (1 - cos(th)) - beta * R, -rho * sin(th)
  end
  local nx, ny = -cos(th), -sin(th)
  return { qx + yl * nx, qy + yl * ny, zl }
end

local function torus(t, s)
  local w = R + r * cos(s)
  return { w * cos(t), w * sin(t), r * sin(s) }
end

local axes = m.ThreeDAxes({
  x_range = { -5, 5, 1 }, y_range = { -5, 5, 1 }, z_range = { -2, 4, 1 },
  axis_config = { color = m.GREY_B },
})
local labels = m.VGroup(
  m.Tex('x', { font_size = 36 }):move_to({ 5.4, 0, 0 }),
  m.Tex('y', { font_size = 36 }):move_to({ 0, 5.4, 0 }),
  m.Tex('z', { font_size = 36 }):move_to({ 0, 0, 4.4 })
)

local title = m.Tex('\\vec r(t) = \\tfrac12\\,(t\\cos t,\\ t\\sin t)', { font_size = 36, color = m.YELLOW })
title:to_edge(m.UP)

-- Section 1: the position vector draws the spiral, the velocity rides along.
local u = m.ValueTracker(0) -- how much of the curve is drawn
local p = m.ValueTracker(0) -- where the moving point is
local k = m.ValueTracker(0) -- spiral (0) to helix (1)
local function curve_points(upto, kk)
  local pts, n = {}, math.max(2, math.floor(160 * upto))
  for i = 0, n do
    local x, y, z = curve_point(upto * i / n, kk)
    pts[#pts + 1] = { x, y, z }
  end
  return pts
end
local curve = m.always_redraw(function()
  local upto = u:get_value()
  if upto < 0.005 then return m.VGroup() end
  return m.VMobject(curve_points(upto, k:get_value()), { color = m.YELLOW, stroke_width = 5 })
end)
local vectors = m.always_redraw(function()
  local uu, kk = p:get_value(), k:get_value()
  local x, y, z = curve_point(uu, kk)
  local h = 1e-3
  local x1, y1, z1 = curve_point(uu + h, kk)
  local x0, y0, z0 = curve_point(uu - h, kk)
  -- d/dt with t = 10u on the spiral and 4 pi u on the helix.
  local dudt = 1 / (10 + (4 * PI - 10) * kk)
  local s = dudt / (2 * h) * 0.6
  local group = m.VGroup(
    m.Arrow3D({ 0, 0, 0 }, { x, y, z }, { color = m.GREEN, stroke_width = 6, tip_length = 0.3 }),
    m.Arrow3D({ x, y, z }, { x + (x1 - x0) * s, y + (y1 - y0) * s, z + (z1 - z0) * s },
      { color = m.RED, stroke_width = 6, tip_length = 0.3 }),
    m.Dot({ x, y, z }, { color = m.WHITE, radius = 0.07 })
  )
  return group
end)
local vel_label = m.VGroup(
  m.Tex('\\vec r(t)', { font_size = 32, color = m.GREEN }),
  m.Tex("\\vec r\\,'(t)", { font_size = 32, color = m.RED })
):arrange(m.RIGHT, 0.6)
vel_label:next_to(title, m.RIGHT, m.LARGE_BUFF)
local helix_label = m.Tex('\\vec r(t) = (2\\cos t,\\ 2\\sin t,\\ 0.3t)', { font_size = 36, color = m.YELLOW })
helix_label:to_edge(m.UP)

scene:add_fixed_in_frame_mobjects(title, vel_label)
scene:remove(title, vel_label)
scene:play(m.Create(axes, { run_time = 1.5 }), m.FadeIn(labels))
scene:play(m.Write(title), m.FadeIn(vel_label))
scene:add(curve, vectors)
scene:play(m.ChangeValue(u, 1), m.ChangeValue(p, 1), { run_time = 6, rate_func = m.linear })
scene:wait(0.5)

-- Section 2: tilt the camera and lift the spiral into a helix.
helix_label:fix_in_frame()
scene:move_camera({ phi = 62 * m.DEGREES, theta = -40 * m.DEGREES, zoom = 0.72, focus = { 0, 0, 1.2 },
  run_time = 2.5 })
scene:play(m.ChangeValue(k, 1, { run_time = 2.5 }), m.FadeOut(title), m.FadeIn(helix_label))
scene:play(m.ChangeValue(p, 0.62, { run_time = 2.5 }))
scene:wait(0.5)
scene:play(m.FadeOut(helix_label), m.FadeOut(vel_label), { run_time = 0.5 })
scene:remove(curve, vectors)

-- Section 3: the parameter square rolls into a tube, then bends into a torus.
local alpha = m.ValueTracker(0)
local beta = m.ValueTracker(0)
local NT, NS = 48, 24
local function mesh(a, b, opacity)
  local surface = m.Surface(function(tt, ss) return sheet(tt, ss, a, b) end, {
    u_range = { 0, TAU }, v_range = { -PI / 2, 3 * PI / 2 }, resolution = { NT, NS },
    color = SURFACE, opacity = opacity,
  })
  local lines = m.VGroup()
  for i = 0, 12 do
    local tt = TAU * i / 12
    local pts = {}
    for j = 0, 32 do pts[#pts + 1] = sheet(tt, -PI / 2 + TAU * j / 32, a, b) end
    lines:add(m.VMobject(pts, { color = m.RED_B, stroke_width = 2.5 }))
  end
  for j = 0, 8 do
    local ss = -PI / 2 + TAU * j / 8
    local pts = {}
    for i = 0, 48 do pts[#pts + 1] = sheet(TAU * i / 48, ss, a, b) end
    lines:add(m.VMobject(pts, { color = m.GREEN_B, stroke_width = 2.5 }))
  end
  return m.VGroup(surface, lines)
end
local shape = m.always_redraw(function() return mesh(alpha:get_value(), beta:get_value(), 0.9) end)
local square_label = m.Tex('0 \\le t \\le 2\\pi,\\quad -\\tfrac{\\pi}{2} \\le s \\le \\tfrac{3\\pi}{2}', { font_size = 32 })
square_label:to_edge(m.UP):fix_in_frame()
local torus_label = m.VGroup(
  m.Tex('\\vec r(t,s) = \\big((2+\\cos s)\\cos t,', { font_size = 30 }),
  m.Tex('(2+\\cos s)\\sin t,\\ \\sin s\\big)', { font_size = 30 })
):arrange(m.DOWN, 0.12)
torus_label:get(2):shift(m.RIGHT * 0.6)
torus_label:to_edge(m.UP, 0.3):fix_in_frame()

scene:move_camera({ phi = 55 * m.DEGREES, theta = -10 * m.DEGREES, zoom = 0.52, focus = { 0, 0, 0 }, run_time = 1.5,
  added_anims = { m.FadeOut(labels), m.FadeOut(axes) } })
scene:add(shape)
scene:play(m.FadeIn(square_label))
scene:wait(1)
scene:play(m.ChangeValue(alpha, 1, { run_time = 3.5 }))
scene:move_camera({ phi = 60 * m.DEGREES, theta = -35 * m.DEGREES, zoom = 0.72, run_time = 4,
  added_anims = { m.ChangeValue(beta, 1, { run_time = 4 }), m.FadeOut(square_label), m.FadeIn(torus_label) } })
scene:wait(0.5)

-- Section 4: a t-curve, an s-curve, and the tangent vectors at (T0, S0).
local t_curve, s_curve = {}, {}
for i = 0, 64 do t_curve[#t_curve + 1] = torus(TAU * i / 64, S0) end
for i = 0, 40 do s_curve[#s_curve + 1] = torus(T0, TAU * i / 40) end
local t_line = m.VMobject(t_curve, { color = m.GREEN, stroke_width = 5 })
local s_line = m.VMobject(s_curve, { color = m.RED, stroke_width = 5 })
local P = torus(T0, S0)
local w = R + r * cos(S0)
local rt = { -w * sin(T0), w * cos(T0), 0 }
local rs = { -r * sin(S0) * cos(T0), -r * sin(S0) * sin(T0), r * cos(S0) }
local n = m.cross(rt, rs)
local function tip(v, scale) return { P[1] + v[1] * scale, P[2] + v[2] * scale, P[3] + v[3] * scale } end
local arrows = m.VGroup(
  m.Arrow3D(P, tip(rt, 0.6), { color = m.GREEN, stroke_width = 5, tip_length = 0.25 }),
  m.Arrow3D(P, tip(rs, 1.5), { color = m.RED, stroke_width = 5, tip_length = 0.25 }),
  m.Arrow3D(P, tip(n, 0.6), { color = m.YELLOW, stroke_width = 5, tip_length = 0.25 })
)
local dot = m.Dot(P, { color = m.WHITE, radius = 0.09 })
local arrow_labels = m.VGroup(
  m.Tex('\\vec r_t', { color = m.GREEN, font_size = 40 }):move_to(tip(rt, 0.78)),
  m.Tex('\\vec r_s', { color = m.RED, font_size = 40 }):move_to(m.vec(0.35, -0.35, 0) + tip(rs, 1.6)),
  m.Tex('\\vec r_t \\times \\vec r_s', { color = m.YELLOW, font_size = 32 }):move_to(m.vec(-0.75, 0.75, 0) + tip(n, 0.7))
)

scene:play(m.Create(t_line), m.Create(s_line), { run_time = 1.5 })
scene:play(m.FadeIn(dot), m.GrowArrow(arrows:get(1)), m.GrowArrow(arrows:get(2)))
scene:play(m.GrowArrow(arrows:get(3)), m.FadeIn(arrow_labels))
scene:move_camera({ phi = 60 * m.DEGREES, theta = 20 * m.DEGREES, zoom = 1.15, focus = { 1.1, 1.1, 0.6 }, run_time = 4 })
scene:wait(1)

scene:install()
