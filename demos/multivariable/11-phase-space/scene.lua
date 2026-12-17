-- Differential equations and phase space
--
-- Adapted from 3Blue1Brown's "Differential equations, a tourist's guide |
-- DE1" (scenes in _2019/diffyq/part1/pendulum.py and phase_space.py,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- A damped pendulum, theta'' = -mu theta' - sin theta (g/L = 1, mu = 0.3),
-- is pushed hard enough to swing over the top. Its state (theta, omega)
-- traces a path in the phase plane, the plane fills with the vector field
-- (omega, -mu omega - sin theta), particles flow along it, and the camera
-- tilts up so the energy E = omega^2/2 + 1 - cos theta stands as a surface
-- that the trajectory slides down. Paths are integrated once at load.

local m = require 'manim'
local PI = math.pi

local MU = 0.3
local function field(th, om) return om, -MU * om - math.sin(th) end
local function energy(th, om) return om * om / 2 + 1 - math.cos(th) end
local TH0, OM0 = -1.5, 2.8
local RATE = 1.8        -- physical seconds per scene second
local E_SCALE = 0.42    -- height of the energy surface per unit of energy

local scene = m.ThreeDScene({ title = 'Differential equations and phase space' })

-- The phase plane: theta from -pi to 3pi across, omega from -3 to 3 up.
local S = 0.75
local plane = m.NumberPlane({
  x_range = { -PI, 3 * PI, PI / 2 }, y_range = { -3, 3, 1 },
  x_length = 4 * PI * S, y_length = 6 * S,
  background_line_style = { stroke_color = m.BLUE_D, stroke_width = 1.5, stroke_opacity = 0.6 },
})
local origin = plane:c2p(0, 0)
local function at(th, om, z) return { origin[1] + S * th, origin[2] + S * om, z or 0 } end

local tick_labels = m.VGroup()
for k, tex in pairs({ [-1] = '-\\pi', [1] = '\\pi', [2] = '2\\pi' }) do
  tick_labels:add(m.Tex(tex, { font_size = 26 }):next_to(m.vec(unpack(at(k * PI, 0))), m.DR, 0.08):shift(m.vec(k < 0 and 0.1 or 0, 0, 0)))
end
for _, w in ipairs({ -2, 2 }) do
  tick_labels:add(m.Tex(tostring(w), { font_size = 26 }):next_to(m.vec(unpack(at(0, w))), m.LEFT, 0.1))
end
local theta_label = m.Tex('\\theta', { font_size = 40, color = m.RED }):next_to(m.vec(unpack(at(3 * PI, 0))), m.RIGHT, 0.2)
local omega_label = m.Tex('\\omega = \\dot\\theta', { font_size = 36, color = m.YELLOW })
omega_label:next_to(m.vec(unpack(at(0, 3))), m.UP, 0.12)

local ode = m.Tex('\\ddot\\theta = -\\mu\\,\\dot\\theta - \\tfrac{g}{L}\\sin\\theta', { font_size = 38 })
ode:to_edge(m.UP, 0.3)
local system = m.Tex('\\begin{bmatrix} \\dot\\theta \\\\ \\dot\\omega \\end{bmatrix} = ' ..
  '\\begin{bmatrix} \\omega \\\\ -\\mu\\,\\omega - \\sin\\theta \\end{bmatrix}', { font_size = 34 })
system:to_edge(m.UP, 0.25)
local energy_tex = m.Tex('E(\\theta, \\omega) = \\tfrac12 \\omega^2 + 1 - \\cos\\theta', { font_size = 34, color = m.TEAL_B })
energy_tex:to_edge(m.UP, 0.25)

-- The vector field.
local COLORS = { m.BLUE_E, m.GREEN, m.YELLOW, m.RED }
local function magnitude_color(r)
  r = math.max(0, math.min(0.999, r)) * (#COLORS - 1)
  local i = math.floor(r)
  return m.interpolate_color(COLORS[i + 1], COLORS[i + 2], r - i)
end
local arrows = m.VGroup()
for th = -PI, 3 * PI + 1e-9, PI / 4 do
  for om = -3, 3 + 1e-9, 0.5 do
    local u, v = field(th, om)
    local n = math.sqrt(u * u + v * v)
    if n > 1e-6 then
      local len = 0.36 * math.min(1, 0.35 + n / 3)
      local a = at(th, om)
      arrows:add(m.Arrow(a, { a[1] + len * u / n, a[2] + len * v / n, 0 }, {
        buff = 0, color = magnitude_color(n / 3.6), stroke_width = 3, tip_length = 0.11,
        max_tip_length_to_length_ratio = 0.4,
      }))
    end
  end
end

-- The energy surface over the plane, with a few level curves drawn on it.
local surface = m.Surface(function(u, v)
  return at(u, v, E_SCALE * energy(u, v))
end, { u_range = { -PI, 3 * PI }, v_range = { -3, 3 }, resolution = { 64, 24 }, color = m.TEAL_E, opacity = 0.55 })
local levels = m.VGroup()
for _, e in ipairs({ 0.5, 1.2, 2, 3 }) do
  for _, sign in ipairs({ 1, -1 }) do
    levels:add(m.ParametricCurve(function(th)
      local om = sign * math.sqrt(math.max(0, 2 * (e - 1 + math.cos(th))))
      return at(th, om, E_SCALE * e + 0.01)
    end, { t_range = { -PI, 3 * PI }, samples = 160, color = m.TEAL_A, stroke_width = 1.5 }))
  end
end

-- Timeline trackers for what pipeline.draw adds.
local pendulum, clock, trace, flow, lift = m.ValueTracker(1), m.ValueTracker(0), m.ValueTracker(0),
  m.ValueTracker(0), m.ValueTracker(0)

local function adopt(group)
  -- LaggedStartMap adds each submobject on its own; hand them back to the group.
  scene:remove(unpack(group.submobjects))
  scene:add(group)
end
local function fixed(...)
  scene:add_fixed_in_frame_mobjects(...)
  scene:remove(...)
end

local CLOCK_SECONDS = 12
scene:set_camera_orientation({ phi = 0, theta = -90 * m.DEGREES, zoom = 1.15, focus = { 0, 4.4, 0 } })
fixed(ode)
scene:play(m.Write(ode), { run_time = 1.5 })
scene:wait(1)
-- Back off to show the phase plane under the pendulum.
scene:move_camera({ zoom = 0.58, focus = { 0, 1.7, 0 }, run_time = 2.5,
  added_anims = { m.Create(plane, { lag_ratio = 0.02 }), m.FadeIn(tick_labels), m.Write(theta_label),
    m.Write(omega_label), m.ChangeValue(trace, 1) } })
local clock_start = scene:duration()
scene:play(m.ChangeValue(clock, 1, { rate_func = m.linear }), { run_time = CLOCK_SECONDS })
-- The field everywhere.
scene:play(m.ChangeValue(pendulum, 0), m.ChangeValue(trace, 0.25), m.FadeOut(ode), { run_time = 1 })
fixed(system)
scene:move_camera({ zoom = 0.72, focus = { 0, -0.2, 0 }, run_time = 2,
  added_anims = { m.Write(system), m.LaggedStartMap(m.GrowArrow, arrows, { lag_ratio = 0.005 }) } })
adopt(arrows)
scene:play(arrows:animate():set_opacity(0.35), m.ChangeValue(trace, 0), m.ChangeValue(flow, 1), { run_time = 1 })
local flow_start = scene:duration()
scene:wait(8)
-- Up into the energy landscape.
scene:play(m.ChangeValue(flow, 0), m.FadeOut(arrows), m.FadeOut(system), { run_time = 1 })
fixed(energy_tex)
scene:move_camera({ phi = 62 * m.DEGREES, theta = -72 * m.DEGREES, zoom = 0.56, focus = { 0, 0, 0.9 }, run_time = 2.5,
  added_anims = { m.Create(surface), m.Create(levels, { lag_ratio = 0.05 }), m.Write(energy_tex),
    m.FadeOut(tick_labels), m.FadeOut(omega_label) } })
scene:begin_ambient_camera_rotation(0.06)
scene:play(m.ChangeValue(lift, 1, { rate_func = m.linear }), { run_time = 10 })
scene:wait(1.5)
scene:stop_ambient_camera_rotation()

scene:install()

-- The pendulum's path through phase space, sampled every DT.
local DT = 1 / 60
local function rk4(th, om, dt)
  local k1t, k1o = field(th, om)
  local k2t, k2o = field(th + dt / 2 * k1t, om + dt / 2 * k1o)
  local k3t, k3o = field(th + dt / 2 * k2t, om + dt / 2 * k2o)
  local k4t, k4o = field(th + dt * k3t, om + dt * k3o)
  return th + dt / 6 * (k1t + 2 * k2t + 2 * k3t + k4t), om + dt / 6 * (k1o + 2 * k2o + 2 * k3o + k4o)
end
local PHYSICAL = CLOCK_SECONDS * RATE
local path = {}
do
  local th, om = TH0, OM0
  for k = 0, math.ceil(PHYSICAL / DT) + 1 do
    path[k + 1] = { th, om }
    th, om = rk4(th, om, DT)
  end
end
local function state(tau)
  local x = math.max(0, math.min(PHYSICAL, tau)) / DT
  local k = math.floor(x)
  local a, b = path[k + 1], path[math.min(#path, k + 2)]
  local f = x - k
  return a[1] + (b[1] - a[1]) * f, a[2] + (b[2] - a[2]) * f
end

local PIVOT, LENGTH = { 0, 5.4, 0 }, 2
local function draw_pendulum(pl, th, opacity)
  local bx, by = PIVOT[1] + LENGTH * math.sin(th), PIVOT[2] - LENGTH * math.cos(th)
  pl:line(PIVOT[1] - 0.6, PIVOT[2], 0, PIVOT[1] + 0.6, PIVOT[2], 0, { color = m.GREY_B, width = 0.05, opacity = opacity, style = 'flat' })
  pl:line(PIVOT[1], PIVOT[2], 0, PIVOT[1], PIVOT[2] - LENGTH - 0.3, 0,
    { color = m.GREY_D, width = 0.02, opacity = 0.6 * opacity, style = 'flat' })
  pl:line(PIVOT[1], PIVOT[2], 0, bx, by, 0, { color = m.GREY_A, width = 0.05, opacity = opacity, style = 'flat' })
  -- The angle, as an arc from straight down.
  local arc = {}
  local wrapped = math.atan2(math.sin(th), math.cos(th))
  for i = 0, 24 do
    local a = wrapped * i / 24
    arc[#arc + 1] = { PIVOT[1] + 0.6 * math.sin(a), PIVOT[2] - 0.6 * math.cos(a), 0 }
  end
  pl:polyline(arc, { color = m.RED, width = 0.04, opacity = opacity, style = 'flat' })
  pl:dot(PIVOT[1], PIVOT[2], 0, { radius = 0.07, color = m.GREY_B, opacity = opacity })
  pl:dot(bx, by, 0, { radius = 0.22, color = m.BLUE_C, opacity = opacity })
end

local function draw_trace(pl, tau, opacity, lifted)
  local pts = {}
  local n = math.floor(math.max(0, math.min(PHYSICAL, tau)) / DT)
  for k = 0, n, 3 do
    local s = path[k + 1]
    pts[#pts + 1] = at(s[1], s[2], lifted and E_SCALE * energy(s[1], s[2]) + 0.03 or 0.01)
  end
  local th, om = state(tau)
  pts[#pts + 1] = at(th, om, lifted and E_SCALE * energy(th, om) + 0.03 or 0.01)
  if #pts >= 2 then pl:polyline(pts, { color = m.YELLOW, width = 0.045, opacity = opacity, style = 'flat' }) end
  local p = pts[#pts]
  pl:dot(p[1], p[2], p[3], { radius = 0.1, color = m.YELLOW, opacity = opacity })
end

-- Particles: many starting states, each flowing for a few seconds.
local seed = 777
local function random()
  seed = (seed * 1103515245 + 12345) % 2147483648
  return seed / 2147483648
end
local LIFE, FLOW_RATE, STEP = 3, 1.2, 1 / 30
local particle_paths = {}
for i = 1, 360 do
  local th, om = -PI + 4 * PI * random(), -3 + 6 * random()
  local p = {}
  for _ = 0, math.floor(LIFE / STEP) do
    if th < -PI - 0.1 or th > 3 * PI + 0.1 or math.abs(om) > 3.1 then break end
    p[#p + 1] = { th, om }
    th, om = rk4(th, om, STEP * FLOW_RATE)
  end
  particle_paths[i] = p
end
local phases = {}
for i = 1, 170 do phases[i] = random() end
local TAIL = 12
local function draw_particles(pl, t, opacity)
  for j, phase in ipairs(phases) do
    local c = t / LIFE + phase
    local cycle = math.floor(c)
    local age = (c - cycle) * LIFE
    local p = particle_paths[(j * 7 + cycle * 53) % #particle_paths + 1]
    local k = math.floor(age / STEP) + 1
    if k <= #p then
      local fade = opacity * math.min(1, 4 * math.sin(PI * age / LIFE))
      local u, v = field(p[k][1], p[k][2])
      local color = magnitude_color(math.sqrt(u * u + v * v) / 3.6)
      local pts = {}
      for i = math.max(1, k - TAIL), k do pts[#pts + 1] = at(p[i][1], p[i][2], 0.02) end
      if #pts >= 2 then pl:polyline(pts, { color = color, width = 0.035, opacity = 0.7 * fade, style = 'flat' }) end
      local h = pts[#pts]
      pl:dot(h[1], h[2], h[3], { radius = 0.05, color = color, opacity = fade })
    end
  end
end

local scene_draw = pipeline.draw
function pipeline.draw(pl)
  scene_draw(pl)
  local t = pipeline.timeline.getTime()
  local pend, c, tr, fl, li = scene:evaluate(t, function()
    return pendulum:get_value(), clock:get_value(), trace:get_value(), flow:get_value(), lift:get_value()
  end)
  pl:push()
  pl:transform({ { 1, 0, 0 }, { 0, 0, 1 }, { 0, -1, 0 } })
  local tau = c * PHYSICAL
  if pend > 0.01 then draw_pendulum(pl, (state(tau)), pend) end
  if tr > 0.01 then draw_trace(pl, tau, tr, false) end
  if fl > 0.01 then draw_particles(pl, t - flow_start, fl) end
  if li > 0 then
    draw_trace(pl, li * PHYSICAL, 1, true)
    draw_trace(pl, li * PHYSICAL, 0.35, false)
  end
  pl:pop()
end
