-- Multiple integrals and change of variables
--
-- Adapted from 3Blue1Brown's (Grant Sanderson's) "Why pi is in the normal
-- distribution (beyond integral tricks)" (scenes in _2023/gauss_int/integral.py
-- of github.com/3b1b/videos: GaussianIntegral, CartesianSlices, CylinderSlices).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- The volume under z = e^{-(x^2 + y^2)} is computed twice: by slicing it
-- parallel to the xz-plane (every slice is a scaled copy of the bell curve,
-- so the volume is I^2 with I = integral of e^{-x^2}), and by polar
-- coordinates, where the area element r dr dtheta turns the volume into a
-- sum of thin cylindrical shells that adds up to pi.
local m = require 'manim'

local exp, sin, cos, sqrt, PI, TAU = math.exp, math.sin, math.cos, math.sqrt, math.pi, 2 * math.pi
local ZS = 2.5 -- the z axis is drawn 2.5 times longer than x and y
local RMAX = 2.6
local SQRT_PI = sqrt(PI)

local function g(r2) return exp(-r2) end
local function P(x, y, z) return { x, y, ZS * z } end

local scene = m.ThreeDScene({ title = 'Multiple integrals and change of variables' })
local VIEW = { phi = 66 * m.DEGREES, theta = -62 * m.DEGREES, zoom = 1.15, focus = { 0, 0, 1.25 } }
scene:set_camera_orientation(VIEW)

local function label(...)
  local grp = m.VGroup()
  for _, tex in ipairs({ ... }) do grp:add(m.Tex(tex, { font_size = 28 })) end
  grp:arrange(m.DOWN, 0.15)
  grp:to_edge(m.UP, 0.3):fix_in_frame()
  return grp
end

local axes = m.ThreeDAxes({
  x_range = { -3, 3, 1 }, y_range = { -3, 3, 1 }, z_range = { 0, 1.1, 0.5 }, z_length = 1.1 * ZS,
  axis_config = { color = m.GREY_B },
})
local axis_labels = m.VGroup(
  m.Tex('x', { font_size = 36 }):move_to({ 3.4, 0, 0 }),
  m.Tex('y', { font_size = 36 }):move_to({ 0, 3.4, 0 }),
  m.Tex('z', { font_size = 36 }):move_to({ 0.35, 0, 1.1 * ZS })
)

local SURFACE = m.interpolate_color(m.BLUE_E, m.BLACK, 0.25)
local function bell(opacity)
  return m.Surface(function(r, th)
    return P(r * cos(th), r * sin(th), g(r * r))
  end, { u_range = { 0, RMAX }, v_range = { 0, TAU }, resolution = { 30, 56 }, color = SURFACE, opacity = opacity })
end
local surface = bell(0.85)
local ghost = bell(0.25)

-- Section 1: slices parallel to the xz-plane.
local y0 = m.ValueTracker(-2.2)
local slice = m.always_redraw(function()
  local y = y0:get_value()
  local h = g(y * y)
  local face = m.Surface(function(x, v) return P(x, y, v * h * g(x * x)) end, {
    u_range = { -RMAX, RMAX }, v_range = { 0, 1 }, resolution = { 48, 1 }, color = m.TEAL, opacity = 0.75,
  })
  local pts = {}
  for i = 0, 64 do
    local x = -RMAX + 2 * RMAX * i / 64
    pts[#pts + 1] = P(x, y, h * g(x * x) + 0.004)
  end
  return m.VGroup(face, m.VMobject(pts, { color = m.YELLOW, stroke_width = 4 }))
end)
local slice_label = m.always_redraw(function()
  local y = y0:get_value()
  local t = m.Tex(string.format('A(%.2f) = e^{-y^2}\\sqrt{\\pi} \\approx %.3f', y, g(y * y) * SQRT_PI),
    { font_size = 28 })
  t:to_edge(m.DOWN, 0.35):fix_in_frame()
  return t
end)
local f_label = label('f(x, y) = e^{-(x^2 + y^2)}', '= e^{-x^2} e^{-y^2}')
local fubini_label = label('V = \\int A(y)\\,dy', '= \\Big(\\int e^{-x^2}dx\\Big)^2 = I^2')

-- Section 2: the polar grid and one patch.
local polar_grid = m.VGroup()
for k = 1, 5 do
  polar_grid:add(m.Circle({ radius = 0.5 * k, color = m.BLUE_B, stroke_width = 2 }))
end
for k = 0, 11 do
  local th = TAU * k / 12
  polar_grid:add(m.Line({ 0, 0, 0 }, { 2.5 * cos(th), 2.5 * sin(th), 0 }, { color = m.BLUE_B, stroke_width = 2 }))
end
local R1, R2, T1, T2 = 1.5, 2, PI / 6, PI / 3
local patch = m.Surface(function(r, th) return { r * cos(th), r * sin(th), 0.01 } end, {
  u_range = { R1, R2 }, v_range = { T1, T2 }, resolution = { 4, 12 }, color = m.YELLOW, opacity = 0.7,
})
local mid = (T1 + T2) / 2
local patch_labels = m.VGroup(
  m.Tex('dr', { font_size = 36, color = m.YELLOW }):move_to({ (R1 + R2) / 2 * cos(T1) + 0.25, (R1 + R2) / 2 * sin(T1) - 0.25, 0 }),
  m.Tex('r\\,d\\theta', { font_size = 36, color = m.YELLOW }):move_to({ (R2 + 0.45) * cos(mid), (R2 + 0.45) * sin(mid), 0 }),
  m.Line({ 0, 0, 0 }, { R1 * cos(mid), R1 * sin(mid), 0 }, { color = m.RED, stroke_width = 4 }),
  m.Tex('r', { font_size = 36, color = m.RED }):move_to({ 0.75 * R1 * cos(mid) - 0.25, 0.75 * R1 * sin(mid) + 0.15, 0 })
)
local polar_label = label('dA = r\\,dr\\,d\\theta')

-- Section 3: a cylindrical shell sweeping outwards.
local R = m.ValueTracker(0.05)
local shell = m.always_redraw(function()
  local r = R:get_value()
  local h = g(r * r)
  local wall = m.Surface(function(th, v) return P(r * cos(th), r * sin(th), v * h) end, {
    u_range = { 0, TAU }, v_range = { 0, 1 }, resolution = { 48, 1 }, color = m.YELLOW_D, opacity = 0.8,
  })
  local rim = {}
  for i = 0, 64 do rim[#rim + 1] = P(r * cos(TAU * i / 64), r * sin(TAU * i / 64), h) end
  return m.VGroup(wall, m.VMobject(rim, { color = m.YELLOW, stroke_width = 4 }))
end)
local shell_label = m.always_redraw(function()
  local r = R:get_value()
  local t = m.VGroup(
    m.Tex(string.format('\\int_0^{%.2f} 2\\pi r e^{-r^2}\\,dr', r), { font_size = 28 }),
    m.Tex(string.format('= \\pi(1 - e^{-%.2f^2}) \\approx %.3f', r, PI * (1 - g(r * r))), { font_size = 28 })
  ):arrange(m.DOWN, 0.12)
  t:to_edge(m.DOWN, 0.3):fix_in_frame()
  return t
end)
local shell_title = label('V = \\int_0^{2\\pi}\\!\\int_0^\\infty e^{-r^2}\\, r\\,dr\\,d\\theta', '= \\pi')

-- Section 4: nested shells, and the answer.
local shells = m.VGroup()
for k = 1, 8 do
  local r = 0.3 * k
  local h = g(r * r)
  shells:add(m.Surface(function(th, v) return P(r * cos(th), r * sin(th), v * h) end, {
    u_range = { 0, TAU }, v_range = { 0, 1 }, resolution = { 48, 1 },
    color = m.interpolate_color(m.YELLOW, m.TEAL, (k - 1) / 7), opacity = 0.55,
  }))
end
local answer = label('I^2 = \\pi', '\\int_{-\\infty}^{\\infty} e^{-x^2}\\,dx = \\sqrt{\\pi}')

scene:play(m.Create(axes, { run_time = 1.5 }), m.FadeIn(axis_labels))
scene:play(m.Create(surface, { run_time = 2 }), m.FadeIn(f_label))

scene:play(m.FadeIn(slice), m.FadeIn(slice_label), m.FadeOut(surface), m.FadeIn(ghost), { run_time = 0.8 })
scene:play(m.ChangeValue(y0, 2.2, { run_time = 5, rate_func = m.linear }))
scene:play(m.ChangeValue(y0, 0.5, { run_time = 1.5 }), m.FadeOut(f_label), m.FadeIn(fubini_label))
scene:wait(1.5)
scene:play(m.FadeOut(slice), m.FadeOut(slice_label), { run_time = 0.7 })

scene:move_camera({ phi = 0, theta = -90 * m.DEGREES, zoom = 1.3, focus = { 0, 0, 0 }, run_time = 2,
  added_anims = { m.FadeOut(ghost), m.FadeOut(fubini_label), m.Create(polar_grid), m.FadeOut(axis_labels) } })
scene:play(m.FadeIn(patch), m.FadeIn(patch_labels), m.FadeIn(polar_label))
scene:wait(2)

scene:move_camera({ phi = VIEW.phi, theta = VIEW.theta, zoom = VIEW.zoom, focus = VIEW.focus, run_time = 2,
  added_anims = { m.FadeOut(patch), m.FadeOut(patch_labels), m.FadeOut(polar_label), m.FadeOut(polar_grid),
    m.FadeIn(ghost), m.FadeIn(shell_title) } })
scene:play(m.FadeIn(shell), m.FadeIn(shell_label), { run_time = 0.5 })
scene:play(m.ChangeValue(R, 2.5, { run_time = 5, rate_func = m.linear }))
scene:play(m.ChangeValue(R, 1, { run_time = 1.5 }))
scene:wait(1)

scene:play(m.FadeOut(shell), m.FadeOut(shell_label), m.FadeIn(shells, { lag_ratio = 0.15 }),
  m.FadeOut(shell_title), m.FadeIn(answer), { run_time = 1.5 })
scene:begin_ambient_camera_rotation(0.15)
scene:wait(5)
scene:stop_ambient_camera_rotation()

scene:install()
