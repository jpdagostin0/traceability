-- Differential equations, a tourist's guide
--
-- Adapted from 3Blue1Brown's "Differential equations, a tourist's guide |
-- DE1" (scenes in _2019/diffyq/part1/pendulum.py, phase_space.py,
-- staging.py and wordy_scenes.py, github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- Four acts in a square 10 x 10 frame:
--  1. the slope field of dx/dt = k x and its solutions x0 e^{kt};
--  2. three undamped pendulums (g/L = 4) released from 20, 90 and 160
--     degrees, with theta(t) drawn below, and the small-angle formula drifting
--     away from the 160 degree swing;
--  3. the same three motions as closed loops in the (theta, omega) phase
--     plane, the vector field, then friction (mu = 0.6) bending the arrows
--     inward so that the loops become spirals;
--  4. Euler's method from (2, 0): a polygon of steps of size dt, which
--     spirals outward for dt = 0.3 and converges to the true path as dt
--     shrinks to 0.01.
-- Every path is integrated once at load and looked up by time when drawn.

local m = require 'manim'
local PI = math.pi

local G = 4        -- g / L, so small swings have angular frequency 2
local MU = 0.6     -- the friction coefficient of acts 3 and 4

local scene = m.Scene({ title = "Differential equations, a tourist's guide", frame_width = 10, frame_height = 10 })

local function fmt(v, places) return m.format_number(v, places or 2) end

-- Integration --------------------------------------------------------------

local function field(th, om, mu) return om, -mu * om - G * math.sin(th) end
local function rk4(th, om, dt, mu)
  local k1t, k1o = field(th, om, mu)
  local k2t, k2o = field(th + dt / 2 * k1t, om + dt / 2 * k1o, mu)
  local k3t, k3o = field(th + dt / 2 * k2t, om + dt / 2 * k2o, mu)
  local k4t, k4o = field(th + dt * k3t, om + dt * k3o, mu)
  return th + dt / 6 * (k1t + 2 * k2t + 2 * k3t + k4t), om + dt / 6 * (k1o + 2 * k2o + 2 * k3o + k4o)
end

local DT = 1 / 60
--- Samples of (theta, omega) every DT for `seconds`, from (th, om).
local function integrate(th, om, seconds, mu)
  local path = {}
  for k = 0, math.ceil(seconds / DT) + 1 do
    path[k + 1] = { th, om }
    th, om = rk4(th, om, DT, mu)
  end
  return path
end
local function state(path, tau)
  local x = math.max(0, tau) / DT
  local k = math.floor(x)
  if k + 2 > #path then return path[#path][1], path[#path][2] end
  local a, b, f = path[k + 1], path[k + 2], x - k
  return a[1] + (b[1] - a[1]) * f, a[2] + (b[2] - a[2]) * f
end

local SWINGS = {
  { deg = 20, color = m.BLUE_C },
  { deg = 90, color = m.GREEN_C },
  { deg = 160, color = m.RED_C },
}
local SWING_SECONDS = 12
for _, s in ipairs(SWINGS) do
  s.th0 = s.deg * PI / 180
  s.free = integrate(s.th0, 0, SWING_SECONDS, 0)
  s.damped = integrate(s.th0, 0, SWING_SECONDS, MU)
  -- Released at rest, the bob is back at rest (at -theta0) after half a period.
  for k = 3, #s.free do
    if s.free[k][2] >= 0 then
      local a, b = s.free[k - 1][2], s.free[k][2]
      s.period = 2 * DT * (k - 2 + a / (a - b))
      break
    end
  end
end

-- Act 1: a slope field -----------------------------------------------------

local K = 0.5
local slope_axes = m.Axes({ x_range = { 0, 6, 1 }, y_range = { -4, 4, 1 }, x_length = 8.4, y_length = 7.2 })
slope_axes:move_to({ 0.2, -0.75, 0 })
slope_axes.x_axis:add_numbers({ 2, 4, 6 }, { font_size = 24 })
slope_axes.y_axis:add_numbers({ -4, -2, 2, 4 }, { font_size = 24, direction = m.LEFT })
local slope_t = m.Tex('t', { font_size = 34 }):next_to(slope_axes:c2p(6, 0), m.UR, 0.12)
local slope_x = m.Tex('x', { font_size = 34 }):next_to(slope_axes:c2p(0, 4), m.RIGHT, 0.3)
local slope_eq = m.Tex('\\frac{dx}{dt} = k\\,x', { font_size = 40 }):move_to({ -2.2, 4.25, 0 })
local slope_k = m.Tex('k = 0.5', { font_size = 30, color = m.GREY_A }):move_to({ 2.6, 4.25, 0 })

local slopes = m.VGroup()
local ux = slope_axes:c2p(1, 0)[1] - slope_axes:c2p(0, 0)[1]
local uy = slope_axes:c2p(0, 1)[2] - slope_axes:c2p(0, 0)[2]
for t = 0.25, 5.8, 0.5 do
  for x = -3.75, 3.8, 0.5 do
    local dx, dy = ux, K * x * uy
    local n = math.sqrt(dx * dx + dy * dy)
    local c = slope_axes:c2p(t, x)
    local h = 0.17
    slopes:add(m.Line({ c[1] - h * dx / n, c[2] - h * dy / n, 0 }, { c[1] + h * dx / n, c[2] + h * dy / n, 0 },
      { color = m.GREY_B, stroke_width = 2.5 }))
  end
end
local solutions = m.VGroup()
for _, x0 in ipairs({ -3, -1.5, -0.6, -0.2, 0.2, 0.6, 1.5, 3 }) do
  solutions:add(slope_axes:plot(function(t) return x0 * math.exp(K * t) end,
    { color = m.BLUE_C, stroke_width = 3, clip = true }))
end
local hero = slope_axes:plot(function(t) return math.exp(K * t) end, { color = m.YELLOW, stroke_width = 5, clip = true })
local hero_label = m.Tex('x(t) = x_0\\,e^{kt}', { font_size = 36, color = m.YELLOW })
hero_label:move_to(slope_axes:c2p(4.5, 3.1)):add_background_rectangle()
local act1 = m.VGroup(slope_axes, slope_t, slope_x, slope_eq, slope_k, slopes, solutions, hero, hero_label)

scene:play(m.Create(slope_axes), m.FadeIn(slope_t), m.FadeIn(slope_x), m.Write(slope_eq), m.FadeIn(slope_k),
  { run_time = 1.5 })
scene:play(m.Create(slopes, { lag_ratio = 0.01 }), { run_time = 2 })
scene:play(m.Create(solutions, { lag_ratio = 0.15 }), { run_time = 2.5 })
scene:play(m.Create(hero), m.FadeIn(hero_label), { run_time = 1.5 })
scene:wait(1.5)
scene:play(m.FadeOut(act1), { run_time = 1 })

-- Act 2: three pendulums ---------------------------------------------------

local PIVOT, LENGTH = { 0, 2.55, 0 }, 2.05
local swing_axes = m.Axes({ x_range = { 0, SWING_SECONDS, 1 }, y_range = { -PI, PI, PI / 2 }, x_length = 8.6, y_length = 3.7 })
swing_axes:move_to({ 0.3, -2.2, 0 })
swing_axes.x_axis:add_numbers({ 2, 4, 6, 8, 10, 12 }, { font_size = 22 })
local swing_ticks = m.VGroup()
for _, item in ipairs({ { PI, '\\pi' }, { PI / 2, '\\tfrac{\\pi}{2}' }, { -PI / 2, '-\\tfrac{\\pi}{2}' }, { -PI, '-\\pi' } }) do
  swing_ticks:add(m.Tex(item[2], { font_size = 24 }):next_to(swing_axes:c2p(0, item[1]), m.LEFT, 0.15))
end
local swing_t = m.Tex('t', { font_size = 32 }):next_to(swing_axes:c2p(SWING_SECONDS, 0), m.UR, 0.1)
local swing_th = m.Tex('\\theta', { font_size = 34 }):next_to(swing_axes:c2p(0, PI), m.RIGHT, 0.3)
local pend_eq = m.Tex('\\ddot\\theta = -\\tfrac{g}{L}\\sin\\theta', { font_size = 36 }):move_to({ -3.15, 4.35, 0 })
local legend = m.VGroup()
for i, s in ipairs(SWINGS) do
  legend:add(m.Tex('\\theta_0 = ' .. s.deg .. '^\\circ', { font_size = 28, color = s.color }):move_to({ 3.4, 4.55 - 0.5 * i, 0 }))
end
local approx = swing_axes:plot(function(t) return SWINGS[3].th0 * math.cos(math.sqrt(G) * t) end,
  { color = m.RED_A, stroke_width = 2.5, stroke_opacity = 0.8 })
local approx_label = m.Tex('\\theta_0\\cos\\!\\big(\\sqrt{g/L}\\;t\\big)', { font_size = 28, color = m.RED_A })
approx_label:move_to({ -3.15, 3.65, 0 })
local act2 = m.VGroup(swing_axes, swing_ticks, swing_t, swing_th, legend)

local pendulums, clock = m.ValueTracker(0), m.ValueTracker(0)
scene:play(m.Create(swing_axes), m.FadeIn(swing_ticks), m.FadeIn(swing_t), m.FadeIn(swing_th), m.Write(pend_eq),
  m.FadeIn(legend), m.ChangeValue(pendulums, 1), { run_time = 1.5 })
scene:play(m.ChangeValue(clock, 1, { rate_func = m.linear }), { run_time = 10 })
scene:play(m.Create(approx), m.FadeIn(approx_label), { run_time = 1.5 })
scene:wait(1.5)
scene:play(m.FadeOut(act2), m.FadeOut(approx), m.FadeOut(approx_label), m.FadeOut(pend_eq),
  m.ChangeValue(pendulums, 0), { run_time = 1 })

-- Act 3: phase space -------------------------------------------------------

local SX, SY = 1.25, 0.8
local plane = m.NumberPlane({
  x_range = { -3.6, 3.6, PI / 2 }, y_range = { -4.4, 4.4, 1 },
  x_length = 7.2 * SX, y_length = 8.8 * SY,
  background_line_style = { stroke_color = m.BLUE_D, stroke_width = 1.5, stroke_opacity = 0.5 },
})
plane:move_to({ 0, -0.95, 0 })
local O = plane:c2p(0, 0)
local function at(th, om, z) return { O[1] + SX * th, O[2] + SY * om, z or 0 } end
local plane_labels = m.VGroup(
  m.Tex('\\theta', { font_size = 36, color = m.RED_B }):next_to(m.vec(unpack(at(3.6, 0))), m.UP, 0.12),
  m.Tex('\\omega', { font_size = 36, color = m.YELLOW }):next_to(m.vec(unpack(at(0, 4.4))), m.RIGHT, 0.12)
)
for _, item in ipairs({ { -PI, '-\\pi' }, { PI, '\\pi' } }) do
  plane_labels:add(m.Tex(item[2], { font_size = 26 }):next_to(m.vec(unpack(at(item[1], 0))), m.DR, 0.08))
end
for _, w in ipairs({ -4, -2, 2, 4 }) do
  plane_labels:add(m.Tex(tostring(w), { font_size = 24 }):next_to(m.vec(unpack(at(0, w))), m.LEFT, 0.1))
end
local free_eq = m.Tex('\\begin{bmatrix} \\dot\\theta \\\\ \\dot\\omega \\end{bmatrix} = ' ..
  '\\begin{bmatrix} \\omega \\\\ -\\tfrac{g}{L}\\sin\\theta \\end{bmatrix}', { font_size = 34 })
free_eq:move_to({ 0, 3.85, 0 })
local damped_eq = m.Tex('\\begin{bmatrix} \\dot\\theta \\\\ \\dot\\omega \\end{bmatrix} = ' ..
  '\\begin{bmatrix} \\omega \\\\ -\\mu\\,\\omega - \\tfrac{g}{L}\\sin\\theta \\end{bmatrix}', { font_size = 34 })
damped_eq:move_to({ 0, 3.85, 0 })

local orbits, orbit_run = m.ValueTracker(0), m.ValueTracker(0)
local arrows, mu, spirals = m.ValueTracker(0), m.ValueTracker(0), m.ValueTracker(0)
scene:play(m.Create(plane, { lag_ratio = 0.02 }), m.FadeIn(plane_labels), m.Write(free_eq), m.ChangeValue(orbits, 1),
  { run_time = 1.5 })
local ORBIT_SECONDS = 5
scene:play(m.ChangeValue(orbit_run, 1, { rate_func = m.linear }), { run_time = ORBIT_SECONDS })
scene:play(m.ChangeValue(arrows, 1), { run_time = 1.2 })
scene:wait(0.8)
scene:play(m.ChangeValue(mu, MU), m.ChangeValue(orbits, 0.3), m.FadeTransform(free_eq, damped_eq), { run_time = 1.8 })
local SPIRAL_SECONDS = 6
scene:play(m.ChangeValue(spirals, 1, { rate_func = m.linear }), { run_time = SPIRAL_SECONDS })
scene:wait(1)

-- Act 4: Euler's method ----------------------------------------------------

local euler_eq = m.Tex('\\mathbf{s}_{k+1} = \\mathbf{s}_k + \\Delta t\\,\\vec F(\\mathbf{s}_k)', { font_size = 36 })
euler_eq:move_to({ -1.6, 3.85, 0 })
local step = m.ValueTracker(0.3)
local reveal, euler, truth = m.ValueTracker(0), m.ValueTracker(0), m.ValueTracker(0)
local dt_label = m.always_redraw(function()
  return m.Tex('\\Delta t = ' .. fmt(step:get_value(), 2), { font_size = 34, color = m.YELLOW }):move_to({ 3.2, 3.85, 0 })
end)
scene:play(m.ChangeValue(spirals, 0), m.ChangeValue(orbits, 0), m.ChangeValue(arrows, 0.4), m.FadeOut(damped_eq),
  { run_time = 1 })
scene:play(m.Write(euler_eq), m.FadeIn(dt_label), m.ChangeValue(euler, 1), { run_time = 1 })
scene:play(m.ChangeValue(reveal, 1, { rate_func = m.linear }), { run_time = 4 })
scene:play(m.ChangeValue(truth, 1), { run_time = 1 })
scene:play(m.ChangeValue(step, 0.01, { rate_func = function(a) return 1 - (1 - a) ^ 2 end }), { run_time = 6 })
scene:wait(2)

scene:install()

-- Drawing ------------------------------------------------------------------

local function pivot_at(th) return PIVOT[1] + LENGTH * math.sin(th), PIVOT[2] - LENGTH * math.cos(th) end
local function draw_pendulums(pl, tau, opacity)
  pl:line(PIVOT[1] - 0.5, PIVOT[2], 0, PIVOT[1] + 0.5, PIVOT[2], 0, { color = m.GREY_B, width = 0.06, opacity = opacity })
  pl:line(PIVOT[1], PIVOT[2], 0, PIVOT[1], PIVOT[2] - LENGTH - 0.25, 0,
    { color = m.GREY_D, width = 0.02, opacity = 0.7 * opacity })
  for i = #SWINGS, 1, -1 do
    local s = SWINGS[i]
    local th = state(s.free, tau)
    local bx, by = pivot_at(th)
    pl:line(PIVOT[1], PIVOT[2], 0.01 * i, bx, by, 0.01 * i, { color = m.GREY_A, width = 0.035, opacity = 0.8 * opacity })
    pl:dot(bx, by, 0.01 * i + 0.005, { radius = 0.17, color = s.color, opacity = opacity })
  end
  pl:dot(PIVOT[1], PIVOT[2], 0.05, { radius = 0.06, color = m.GREY_B, opacity = opacity })
end

local function draw_graphs(pl, tau, opacity)
  for i, s in ipairs(SWINGS) do
    local pts = {}
    local n = math.floor(math.min(SWING_SECONDS, tau) / DT)
    for k = 0, n, 2 do
      local p = swing_axes:c2p(k * DT, s.free[k + 1][1])
      pts[#pts + 1] = { p[1], p[2], 0.01 * i }
    end
    local p = swing_axes:c2p(tau, (state(s.free, tau)))
    pts[#pts + 1] = { p[1], p[2], 0.01 * i }
    if #pts >= 2 then pl:polyline(pts, { color = s.color, width = 0.05, opacity = opacity }) end
    pl:dot(p[1], p[2], 0.05, { radius = 0.07, color = s.color, opacity = opacity })
  end
end

local function draw_phase_path(pl, path, tau, color, opacity, period)
  local pts = {}
  local n = math.floor(math.min(period, tau) / DT)
  for k = 0, n, 2 do pts[#pts + 1] = at(path[k + 1][1], path[k + 1][2], 0.02) end
  local th, om = state(path, math.min(period, tau))
  pts[#pts + 1] = at(th, om, 0.02)
  if #pts >= 2 then pl:polyline(pts, { color = color, width = 0.05, opacity = opacity }) end
  local h = pts[#pts]
  pl:dot(h[1], h[2], 0.04, { radius = 0.11, color = color, opacity = opacity })
end

local COLORS = { m.BLUE_E, m.GREEN, m.YELLOW, m.RED }
local function magnitude_color(r)
  r = math.max(0, math.min(0.999, r)) * (#COLORS - 1)
  local i = math.floor(r)
  return m.interpolate_color(COLORS[i + 1], COLORS[i + 2], r - i)
end
local function draw_field(pl, mu_now, opacity)
  for th = -3.4, 3.41, PI / 6 do
    for om = -4, 4.01, 0.8 do
      local u, v = field(th, om, mu_now)
      -- Screen components of the field vector.
      local su, sv = SX * u, SY * v
      local n = math.sqrt(su * su + sv * sv)
      if n > 1e-6 then
        local len = 0.4 * math.min(1, 0.4 + n / 6)
        local a = at(th, om, 0)
        pl:arrow(a[1], a[2], 0, a[1] + len * su / n, a[2] + len * sv / n, 0, {
          color = magnitude_color(n / 6), width = 0.035, opacity = opacity, tipLength = 0.12, maxTipRatio = 0.45,
        })
      end
    end
  end
end

local EULER_T, EULER_START = 6, { 2.0, 0 }
local truth_path = integrate(EULER_START[1], EULER_START[2], EULER_T, MU)
local function draw_euler(pl, dt, shown, opacity)
  local steps = math.floor(EULER_T / dt + 0.5)
  local last = math.floor(shown * steps + 1e-9)
  local th, om = EULER_START[1], EULER_START[2]
  local pts = { at(th, om, 0.03) }
  for _ = 1, last do
    local u, v = field(th, om, MU)
    th, om = th + dt * u, om + dt * v
    pts[#pts + 1] = at(th, om, 0.03)
  end
  if #pts >= 2 then pl:polyline(pts, { color = m.YELLOW, width = 0.045, opacity = opacity }) end
  if dt > 0.05 then
    for _, p in ipairs(pts) do pl:dot(p[1], p[2], 0.04, { radius = 0.07, color = m.YELLOW, opacity = opacity }) end
  else
    local p = pts[#pts]
    pl:dot(p[1], p[2], 0.04, { radius = 0.1, color = m.YELLOW, opacity = opacity })
  end
end

local scene_draw = pipeline.draw
function pipeline.draw(pl)
  scene_draw(pl)
  local t = pipeline.timeline.getTime()
  local pe, c, ob, orun, ar, mu_now, sp, rv, eu, tr, dt = scene:evaluate(t, function()
    return pendulums:get_value(), clock:get_value(), orbits:get_value(), orbit_run:get_value(), arrows:get_value(),
      mu:get_value(), spirals:get_value(), reveal:get_value(), euler:get_value(), truth:get_value(), step:get_value()
  end)
  if pe > 0.01 then
    local tau = c * SWING_SECONDS
    draw_pendulums(pl, tau, pe)
    draw_graphs(pl, tau, pe)
  end
  if ar > 0.01 then draw_field(pl, mu_now, ar) end
  if ob > 0.01 then
    -- Each loop runs once around in the act's ORBIT_SECONDS.
    for _, s in ipairs(SWINGS) do draw_phase_path(pl, s.free, orun * s.period, s.color, ob, s.period) end
  end
  if sp > 0.01 then
    for _, s in ipairs(SWINGS) do draw_phase_path(pl, s.damped, sp * SWING_SECONDS, s.color, 1, SWING_SECONDS) end
  end
  if eu > 0.01 then
    if tr > 0.01 then
      local pts = {}
      for k = 0, #truth_path - 1, 3 do pts[#pts + 1] = at(truth_path[k + 1][1], truth_path[k + 1][2], 0.025) end
      pl:polyline(pts, { color = m.WHITE, width = 0.04, opacity = 0.75 * tr })
    end
    draw_euler(pl, dt, rv, eu)
  end
end
