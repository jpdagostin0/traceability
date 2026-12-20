-- SrpingMassSystem and SpringInTheWind (shm.py): a block on a spring, its
-- motion integrated ahead of time (the source steps the ODE in an updater),
-- and the "wind" pushing it, a grid of arrows following F_0 cos(omega t).
--
-- Adapted from 3Blue1Brown's Laplace series (_2025/laplace/shm.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

local S = {}

--- x'' = -k x - mu x' + F_0 cos(omega t), m = 1, integrated with RK4 at
--- `dt` up to `t_max`; returns x(t) (linear between samples).
function S.solve(cfg)
  local k, mu, F_0, omega = cfg.k or 3, cfg.mu or 0.1, cfg.F_0 or 1, cfg.omega or 2
  local dt, t_max = cfg.dt or 1 / 120, cfg.t_max or 40
  local function force(t, x, v) return -k * x - mu * v + F_0 * math.cos(omega * t) end
  local xs = { cfg.x0 or 0 }
  local x, v = cfg.x0 or 0, cfg.v0 or 0
  local n = math.ceil(t_max / dt)
  for i = 1, n do
    local t = (i - 1) * dt
    local k1x, k1v = v, force(t, x, v)
    local k2x, k2v = v + dt / 2 * k1v, force(t + dt / 2, x + dt / 2 * k1x, v + dt / 2 * k1v)
    local k3x, k3v = v + dt / 2 * k2v, force(t + dt / 2, x + dt / 2 * k2x, v + dt / 2 * k2v)
    local k4x, k4v = v + dt * k3v, force(t + dt, x + dt * k3x, v + dt * k3v)
    x = x + dt / 6 * (k1x + 2 * k2x + 2 * k3x + k4x)
    v = v + dt / 6 * (k1v + 2 * k2v + 2 * k3v + k4v)
    xs[i + 1] = x
  end
  return function(t)
    local f = math.max(0, math.min(t, t_max)) / dt
    local i = math.floor(f)
    local a, b = xs[i + 1] or x, xs[i + 2] or x
    return a + (b - a) * (f - i)
  end
end

--- The spring and mass with the mass `x` right of `equilibrium` (ORIGIN).
function S.spring_mass(x, opts)
  opts = opts or {}
  local eq = opts.equilibrium or { 0, 0, 0 }
  local length, mass_width = opts.equilibrium_length or 7, opts.mass_width or 1
  local fixed_x = eq[1] - (length - 0.5 * mass_width)
  local mass_center = eq[1] + x
  local spring_end = mass_center - mass_width / 2 + 0.1
  local radius, curls = opts.spring_radius or 0.25, opts.n_spring_curls or 8
  local pts = {}
  local n = curls * 16
  for i = 0, n do
    local u = i / n
    pts[#pts + 1] = { fixed_x + (spring_end - fixed_x) * u, eq[2] - radius * math.sin(2 * math.pi * curls * u), 0 }
  end
  local spring = m.VMobject(pts, { color = m.GREY_B, stroke_width = 2 })
  local mass = m.Square({ side_length = mass_width, fill_color = opts.mass_color or m.BLUE_E, fill_opacity = 1,
    stroke_color = m.WHITE, stroke_width = 1 }):move_to({ mass_center, eq[2], 0 })
  local label = m.Tex(opts.mass_label or 'm', { font_size = 36 }):move_to(mass:get_center())
  return m.VGroup(spring, mass, label)
end

--- The wind: arrows on a grid, all `force * RIGHT` (TimeVaryingVectorField).
function S.wind(force, opts)
  opts = opts or {}
  local g = m.VGroup()
  local scale = opts.scale or 1
  if math.abs(force) < 0.02 then return g end
  for x = -6, 6, 2 do
    for y = opts.y_min or -3, opts.y_max or 3, 1.5 do
      local cx = x + ((y * 2) % 2)
      g:add(m.Arrow({ cx - 0.5 * force * scale, y, 0 }, { cx + 0.5 * force * scale, y, 0 },
        { buff = 0, color = m.WHITE, stroke_width = 4, opacity = 0.35, tip_length = 0.18,
          max_tip_length_to_length_ratio = 0.4 }))
    end
  end
  return g
end

-- ShowSpringInWindGraph's set, shared by the opening and the return to it.
local W = {}
S.W = W

-- ShowSpringInWindGraph's CONFIG.
W.cfg = { mu = 0.25, k = 3, omega = 2.5, F_0 = 1, t_max = 70 }
W.T_MAX = 40
W.x_of = S.solve(W.cfg)

--- The shared set: frame raised by 1, a black block with the axes on top.
function W.build()
  local cfg = W.cfg
  local frame_top = 1 + 4
  local block = m.Rectangle({ width = 16, height = 2.5, fill_color = m.BLACK, fill_opacity = 1, stroke_width = 0 })
  block:move_to({ 0, frame_top - 1.25, 0 })
  local axes = m.Axes({ x_range = { 0, W.T_MAX, 5 }, y_range = { -0.5, 0.5, 0.25 }, x_length = 13.2, y_length = 2,
    axis_config = { include_tip = false, stroke_width = 2, tick_size = 0.05 } })
  axes:move_to(block:get_center())
  local time_label = m.Text('Time', { font_size = 24 }):next_to(axes:c2p(W.T_MAX, 0), m.DOWN, 0.2)
  local set = { block = block, axes = axes, time_label = time_label }
  set.clock = m.ValueTracker(0)
  set.trace = m.always_redraw(function()
    local t1 = math.min(set.clock:get_value(), W.T_MAX)
    if t1 < 0.05 then return m.VGroup() end
    return axes:plot(W.x_of, { x_range = { 0, t1 }, samples = math.max(8, math.floor(t1 * 12)),
      color = m.BLUE, stroke_width = 3 })
  end)
  set.spring = m.always_redraw(function()
    return S.spring_mass(W.x_of(set.clock:get_value()))
  end)
  set.wind = m.always_redraw(function()
    return S.wind(cfg.F_0 * math.cos(cfg.omega * set.clock:get_value()), { y_min = -3, y_max = 2.5 })
  end)
  return set
end

function W.frame(scene)
  scene:set_camera_orientation({ phi = 0, theta = -90 * m.DEGREES, zoom = 1, focus = { 0, 1, 0 } })
end

return S
