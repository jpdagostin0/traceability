-- The physics of Euler's formula
--
-- Adapted from 3Blue1Brown's "The Physics of Euler's Formula | Laplace
-- Transform Prelude" (scenes in _2025/laplace/exponentials.py, shm.py and
-- prequel_equations.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
--
-- 1. x' = s x in the complex plane: for s = 1 the velocity equals the
--    position and the point runs off along the real axis; for s = i the
--    velocity is the position turned a quarter turn and the point circles
--    at unit speed, so after time t it sits at cos t + i sin t.
-- 2. Time out of the plane: e^{it} is a helix whose side view is cos t; with
--    s = -0.2 + i it becomes a shrinking helix, a decaying cosine.
-- 3. A spring m x'' + mu x' + k x = 0 (m = 1, k = 4): the roots of
--    s^2 + mu s + 4 sit at +-2i, slide around the circle |s| = 2 as mu grows,
--    meet at -2 when mu = 4 and split along the real axis. Each release of
--    the mass from x = 1 is graphed beside the roots.

local m = require 'manim'
local PI = math.pi

-- A 10 x 8 frame keeps the content large in the reader's portrait pane.
local FW, FH = 10, 8
local scene = m.ThreeDScene({ title = "The physics of Euler's formula", fit = 'contain', frame_width = FW })

--- `to_corner` for this frame (the library's places against 14.22 x 8).
local function corner(mob, dir, buff)
  buff = buff or 0.25
  return mob:move_to(m.vec(dir[1] * (FW / 2 - buff), dir[2] * (FH / 2 - buff), 0), dir)
end

---------------------------------------------------------------------------
-- Part 1 and 2: the complex plane.
local U = 1.4
local plane = m.NumberPlane({
  x_range = { -2, 4, 1 }, y_range = { -2, 2, 1 },
  x_length = 6 * U, y_length = 4 * U,
  background_line_style = { stroke_color = m.BLUE_D, stroke_width = 1.5, stroke_opacity = 0.7 },
  faded_line_ratio = 1,
})
plane:shift(m.vec(-1.6, -0.35, 0) - plane:c2p(0, 0))
local O = plane:c2p(0, 0)
local function P(x, y, z) return m.vec(O[1] + U * x, O[2] + U * y, z or 0) end

local plane_labels = m.VGroup(
  m.Tex('1', { font_size = 26 }):next_to(P(1, 0), m.DR, 0.06),
  m.Tex('i', { font_size = 26 }):next_to(P(0, 1), m.UL, 0.06),
  m.Tex('-1', { font_size = 26 }):next_to(P(-1, 0), m.DL, 0.06),
  m.Tex('2', { font_size = 26 }):next_to(P(2, 0), m.DR, 0.06)
)
local unit_circle = m.Circle({ radius = U, color = m.GREY_B, stroke_width = 1.5 }):move_to(O)

local hud_rule = m.Tex('\\frac{d}{dt}\\,e^{st} = s\\,e^{st}', { font_size = 34 })
  :add_background_rectangle({ buff = 0.12, fill_opacity = 0.85 }):fix_in_frame()
corner(hud_rule, m.UL)
local hud_s1 = m.Tex('s = 1:\\ x\' = x', { font_size = 32, color = m.YELLOW })
  :add_background_rectangle({ buff = 0.1, fill_opacity = 0.85 }):fix_in_frame()
corner(hud_s1, m.UR)
local hud_si = m.Tex('s = i:\\ x\' = i\\,x', { font_size = 32, color = m.YELLOW })
  :add_background_rectangle({ buff = 0.1, fill_opacity = 0.85 }):fix_in_frame()
corner(hud_si, m.UR)
local hud_euler = m.Tex('e^{it} = \\cos t + i\\sin t', { font_size = 32 })
  :add_background_rectangle({ buff = 0.1, fill_opacity = 0.85 }):fix_in_frame()
corner(hud_euler, m.DL)

-- s = 1: the point at e^t on the real axis, velocity = position.
local grow = m.ValueTracker(0)
local growth = m.always_redraw(function()
  local x = math.exp(grow:get_value())
  return m.VGroup(
    m.Arrow(O, P(x, 0), { buff = 0, color = m.WHITE, stroke_width = 5, tip_length = 0.2 }),
    m.Arrow(P(x, 0.18), P(2 * x, 0.18), { buff = 0, color = m.GREEN, stroke_width = 5, tip_length = 0.2 }),
    m.Dot(P(x, 0), { radius = 0.09, color = m.YELLOW })
  )
end)

-- s = i: the point at e^{it}, velocity = position turned a quarter turn.
local turn = m.ValueTracker(0)
local circling = m.always_redraw(function()
  local t = turn:get_value()
  local c, s = math.cos(t), math.sin(t)
  local arc = {}
  local n = math.max(2, math.floor(48 * t / PI))
  for k = 0, n do
    local u = t * k / n
    arc[#arc + 1] = P(math.cos(u), math.sin(u))
  end
  return m.VGroup(
    m.VMobject(arc, { color = m.YELLOW, stroke_width = 5 }),
    m.DashedLine(P(c, s), P(c, 0), { color = m.BLUE_B, stroke_width = 2 }),
    m.Line(O, P(c, 0), { color = m.BLUE, stroke_width = 6 }),
    m.DashedLine(P(c, s), P(0, s), { color = m.RED_B, stroke_width = 2 }),
    m.Line(O, P(0, s), { color = m.RED, stroke_width = 6 }),
    m.Arrow(O, P(c, s), { buff = 0, color = m.WHITE, stroke_width = 5, tip_length = 0.2 }),
    m.Arrow(P(c, s), P(c - s, s + c), { buff = 0, color = m.PINK, stroke_width = 5, tip_length = 0.2 }),
    m.Dot(P(c, s), { radius = 0.09, color = m.YELLOW })
  )
end)

-- Time out of the plane: the helix t -> (Re, Im, H t) of e^{st}.
local H = 0.42
local TMAX = 4 * PI
local function helix(a, b, color)
  return m.ParametricCurve(function(t)
    local r = math.exp(a * t)
    return P(r * math.cos(b * t), r * math.sin(b * t), H * t)
  end, { t_range = { 0, TMAX }, samples = 240, color = color, stroke_width = 5 })
end
local helix_i = helix(0, 1, m.YELLOW)
local helix_d = helix(-0.2, 1, m.GOLD)
local time_axis = m.Line3D(O, P(0, 0, H * TMAX + 0.4), { color = m.GREY_A, stroke_width = 3 })
local hud_helix = m.Tex('\\text{time } t \\text{ out of the plane}', { font_size = 30 })
  :add_background_rectangle({ buff = 0.1, fill_opacity = 0.85 }):fix_in_frame()
corner(hud_helix, m.UR)
local hud_side = m.Tex('\\text{side view: } \\operatorname{Re} e^{it} = \\cos t', { font_size = 30 })
  :add_background_rectangle({ buff = 0.1, fill_opacity = 0.85 }):fix_in_frame()
corner(hud_side, m.UR)
local hud_damped = m.Tex('s = -0.2 + i', { font_size = 32, color = m.GOLD })
  :add_background_rectangle({ buff = 0.1, fill_opacity = 0.85 }):fix_in_frame()
corner(hud_damped, m.UR)
local hud_damped_sol = m.Tex('e^{st} = e^{-0.2t}(\\cos t + i\\sin t)', { font_size = 30 })
  :add_background_rectangle({ buff = 0.1, fill_opacity = 0.85 }):fix_in_frame()
corner(hud_damped_sol, m.DL)

---------------------------------------------------------------------------
-- Part 3: the spring, its roots and its graph. m = 1, k = 4.
local K = 4
local mu = m.ValueTracker(0)
local clock = m.ValueTracker(0) -- seconds since the mass was let go

--- Roots of s^2 + mu s + K: re1, im1, re2, im2.
local function roots(b)
  local disc = b * b - 4 * K
  if disc < 0 then
    local w = math.sqrt(-disc) / 2
    return -b / 2, w, -b / 2, -w
  end
  local r = math.sqrt(disc) / 2
  return -b / 2 + r, 0, -b / 2 - r, 0
end
--- The motion released from x = 1 at rest.
local function motion(b, t)
  local disc = b * b - 4 * K
  local a = -b / 2
  if math.abs(disc) < 1e-9 then return (1 - a * t) * math.exp(a * t) end
  if disc < 0 then
    local w = math.sqrt(-disc) / 2
    return math.exp(a * t) * (math.cos(w * t) - a / w * math.sin(w * t))
  end
  local r = math.sqrt(disc) / 2
  local r1, r2 = a + r, a - r
  return (r2 * math.exp(r1 * t) - r1 * math.exp(r2 * t)) / (r2 - r1)
end

-- The spring row.
local WALL, X0, XS, ROW = -4.4, 0.6, 1.5, 1.55
local wall = m.VGroup(m.Line(m.vec(WALL, ROW - 0.7, 0), m.vec(WALL, ROW + 0.7, 0), { color = m.GREY_B, stroke_width = 5 }))
for k = 0, 6 do
  local y = ROW - 0.65 + k * 0.2
  wall:add(m.Line(m.vec(WALL, y, 0), m.vec(WALL - 0.2, y - 0.2, 0), { color = m.GREY_B, stroke_width = 2 }))
end
local rest_mark = m.DashedLine(m.vec(X0, ROW - 0.75, 0), m.vec(X0, ROW + 0.75, 0), { color = m.GREY_C, stroke_width = 2 })
local mass_label = m.Tex('m', { font_size = 34 })
local spring = m.always_redraw(function()
  local x = motion(mu:get_value(), clock:get_value())
  local cx = X0 + XS * x
  local left = cx - 0.4
  local pts = { m.vec(WALL, ROW, 0), m.vec(WALL + 0.25, ROW, 0) }
  local n = 24
  local x0, x1 = WALL + 0.25, left - 0.2
  for k = 1, n - 1 do
    pts[#pts + 1] = m.vec(x0 + (x1 - x0) * k / n, ROW + ((k % 2 == 1) and 0.22 or -0.22), 0)
  end
  pts[#pts + 1] = m.vec(x1, ROW, 0)
  pts[#pts + 1] = m.vec(left, ROW, 0)
  local block = m.Square({ side_length = 0.8, fill_color = m.BLUE_E, fill_opacity = 1, color = m.WHITE, stroke_width = 2 })
    :move_to(m.vec(cx, ROW, 0))
  return m.VGroup(m.VMobject(pts, { color = m.GREY_B, stroke_width = 3 }), block,
    mass_label:copy():move_to(m.vec(cx, ROW, 0)))
end)

-- The s-plane: Re from -4.5 to 1, Im from -2.5 to 2.5.
local SU = 0.62
local splane = m.NumberPlane({
  x_range = { -4.5, 1, 1 }, y_range = { -2.5, 2.5, 1 },
  x_length = 5.5 * SU, y_length = 5 * SU,
  background_line_style = { stroke_color = m.BLUE_D, stroke_width = 1.2, stroke_opacity = 0.6 },
})
splane:shift(m.vec(-1.75, -1.75, 0) - splane:c2p(0, 0))
local SO = splane:c2p(0, 0)
local function S(x, y) return m.vec(SO[1] + SU * x, SO[2] + SU * y, 0) end
local s_labels = m.VGroup(
  m.Tex('2i', { font_size = 22 }):next_to(S(0, 2), m.RIGHT, 0.18),
  m.Tex('-2i', { font_size = 22 }):next_to(S(0, -2), m.RIGHT, 0.18),
  m.Tex('-2', { font_size = 22 }):next_to(S(-2, 0), m.DR, 0.04),
  m.Tex('-4', { font_size = 22 }):next_to(S(-4, 0), m.DR, 0.04)
)
local s_title = m.Tex('s\\text{-plane}', { font_size = 28, color = m.YELLOW }):next_to(S(-4.5, 2.5), m.DR, 0.08)
local root_circle = m.Circle({ radius = 2 * SU, color = m.GREY_C, stroke_width = 1.5 }):move_to(SO)
local root_dots = m.always_redraw(function()
  local a1, b1, a2, b2 = roots(mu:get_value())
  return m.VGroup(
    m.Dot(S(a1, b1), { radius = 0.1, color = m.YELLOW }),
    m.Dot(S(a2, b2), { radius = 0.1, color = m.YELLOW })
  )
end)

-- The graph of x(t), t from 0 to 10.
local axes = m.Axes({
  x_range = { 0, 10, 1 }, y_range = { -1, 1, 0.5 }, x_length = 4.6, y_length = 3,
  axis_config = { include_tip = false, stroke_width = 2 },
})
axes:move_to(m.vec(2.45, -1.75, 0))
local axes_labels = m.VGroup(
  m.Tex('x(t)', { font_size = 26, color = m.TEAL }):next_to(axes:c2p(0, 1), m.UR, 0.06),
  m.Tex('t', { font_size = 26 }):next_to(axes:c2p(10, 0), m.DOWN, 0.1),
  m.Tex('1', { font_size = 22 }):next_to(axes:c2p(0, 1), m.LEFT, 0.08)
)
local graph = m.always_redraw(function()
  local b, tau = mu:get_value(), clock:get_value()
  local a1 = roots(b)
  local g = m.VGroup(axes:plot(function(t) return motion(b, t) end,
    { color = m.TEAL, stroke_width = 2, opacity = 0.3, samples = 160 }))
  if b > 0.05 and b < 4 then
    for _, sign in ipairs({ 1, -1 }) do
      g:add(axes:plot(function(t) return sign * math.exp(a1 * t) end,
        { color = m.GREY_B, stroke_width = 1.5, opacity = 0.6, samples = 60, clip = true }))
    end
  end
  if tau > 0.02 then
    g:add(axes:plot(function(t) return motion(b, t) end,
      { x_range = { 0, math.min(10, tau) }, color = m.TEAL, stroke_width = 4, samples = 160 }))
    g:add(m.Dot(axes:c2p(math.min(10, tau), motion(b, tau)), { radius = 0.07, color = m.TEAL }))
  end
  return g
end)

local hud_spring = m.Tex("m x'' + \\mu x' + k x = 0", { font_size = 32 })
  :add_background_rectangle({ buff = 0.1, fill_opacity = 0.85 }):fix_in_frame()
corner(hud_spring, m.UL)
local hud_char = m.Tex('m s^2 + \\mu s + k = 0', { font_size = 32, color = m.YELLOW })
  :add_background_rectangle({ buff = 0.1, fill_opacity = 0.85 }):fix_in_frame()
corner(hud_char, m.UL):shift(m.vec(0, -0.62, 0))
local function mu_label(text)
  local label = m.Tex(text, { font_size = 30 }):add_background_rectangle({ buff = 0.1, fill_opacity = 0.85 })
    :fix_in_frame()
  return corner(label, m.UR)
end
local mu0 = mu_label('m = 1,\\ k = 4,\\ \\mu = 0')
local mu1 = mu_label('m = 1,\\ k = 4,\\ \\mu = 1')
local mu4 = mu_label('m = 1,\\ k = 4,\\ \\mu = 4')
local mu5 = mu_label('m = 1,\\ k = 4,\\ \\mu = 5')

---------------------------------------------------------------------------
-- Timeline.
local TOP = { phi = 0, theta = -90 * m.DEGREES, zoom = 1, focus = { 0, 0, 0 } }
scene:set_camera_orientation(TOP)

-- 0-4.5: the rule and the plane; s = 1.
scene:play(m.Create(plane, { lag_ratio = 0.02 }), m.FadeIn(plane_labels), m.Write(hud_rule), { run_time = 1.2 })
scene:play(m.FadeIn(growth), m.FadeIn(hud_s1), { run_time = 0.6 })
scene:play(m.ChangeValue(grow, 0.75, { rate_func = m.linear }), { run_time = 2.7 })
-- 4.5-14: s = i, once around the circle.
scene:play(m.FadeOut(growth), m.FadeOut(hud_s1), m.FadeIn(unit_circle), m.FadeIn(hud_si), { run_time = 0.6 })
scene:play(m.FadeIn(circling), { run_time = 0.4 })
scene:play(m.ChangeValue(turn, 2 * PI, { rate_func = m.linear }), m.FadeIn(hud_euler, { run_time = 1 }), { run_time = 8 })
-- 14-21: time out of the plane.
scene:play(m.FadeOut(circling), m.FadeOut(hud_si), m.FadeOut(plane_labels), { run_time = 0.6 })
scene:move_camera({ phi = 66 * m.DEGREES, theta = -58 * m.DEGREES, zoom = 0.78, focus = P(0, 0, 2.4), run_time = 2.5,
  added_anims = { m.Create(time_axis), m.Create(helix_i, { run_time = 2.5 }), m.FadeIn(hud_helix) } })
scene:wait(0.6)
scene:move_camera({ phi = 90 * m.DEGREES, theta = -90 * m.DEGREES, zoom = 0.82, focus = P(0, 0, 2.6), run_time = 2,
  added_anims = { m.FadeOut(hud_helix), m.FadeIn(hud_side) } })
scene:wait(0.8)
-- 21-29: damping makes the helix shrink.
scene:play(m.Transform(helix_i, helix_d), m.FadeOut(hud_side), m.FadeIn(hud_damped),
  m.FadeOut(hud_euler), m.FadeIn(hud_damped_sol), { run_time = 2 })
scene:wait(0.8)
scene:move_camera({ phi = 66 * m.DEGREES, theta = -58 * m.DEGREES, zoom = 0.78, focus = P(0, 0, 2.4), run_time = 2 })
scene:move_camera({ phi = 0, theta = -90 * m.DEGREES, zoom = 1, focus = { 0, 0, 0 }, run_time = 2 })
scene:wait(0.6)
-- 29.5-31: to the spring.
scene:play(m.FadeOut(helix_i), m.FadeOut(time_axis), m.FadeOut(plane), m.FadeOut(unit_circle), m.FadeOut(hud_rule),
  m.FadeOut(hud_damped), m.FadeOut(hud_damped_sol), { run_time = 0.8 })
scene:play(m.FadeIn(wall), m.FadeIn(rest_mark), m.FadeIn(spring), m.Write(hud_spring), m.FadeIn(mu0), { run_time = 1 })
scene:play(m.Create(splane, { lag_ratio = 0.02 }), m.FadeIn(s_labels), m.FadeIn(s_title), m.FadeIn(root_circle),
  m.Create(axes), m.FadeIn(axes_labels), m.FadeIn(hud_char), m.FadeIn(root_dots), m.FadeIn(graph), { run_time = 1.2 })
-- No friction: roots at +-2i, a pure cosine.
scene:play(m.ChangeValue(clock, 10, { rate_func = m.linear }), { run_time = 5 })
scene:play(m.ChangeValue(clock, 0), { run_time = 0.6 })
-- Friction mu = 1: roots move left on the circle.
scene:play(m.ChangeValue(mu, 1), m.FadeOut(mu0), m.FadeIn(mu1), { run_time = 1.5 })
scene:play(m.ChangeValue(clock, 10, { rate_func = m.linear }), { run_time = 5 })
scene:play(m.ChangeValue(clock, 0), { run_time = 0.6 })
-- mu = 4: the roots meet at -2; mu = 5: they split on the real axis.
scene:play(m.ChangeValue(mu, 4), m.FadeOut(mu1), m.FadeIn(mu4), { run_time = 2 })
scene:wait(0.5)
scene:play(m.ChangeValue(mu, 5), m.FadeOut(mu4), m.FadeIn(mu5), { run_time = 1.2 })
scene:play(m.ChangeValue(clock, 10, { rate_func = m.linear }), { run_time = 4 })
scene:wait(1)

scene:describe('A point moves in the complex plane with velocity equal to its position, then turned a quarter turn, '
  .. 'tracing a circle; with time added it becomes a helix; then a spring oscillates while its two roots move in the s-plane.')
-- Only curves and text here, no surfaces: flat shading keeps every stroke in
-- its true colour.
function pipeline.conf(t) t.view.shading = 'flat' end
scene:install()
