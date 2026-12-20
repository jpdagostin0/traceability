-- SrpingMassSystem and SpringInTheWind (shm.py): a block on a spring, its
-- motion integrated ahead of time (the source steps the ODE in an updater),
-- and the "wind" pushing it, a grid of arrows following F_0 cos(omega t).
--
-- Adapted from 3Blue1Brown's Laplace series (_2025/laplace/shm.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

local S = {}

--- x'' = -k x - mu x' + F_0 cos(omega t) (`m.spring_motion`, m = 1) from
--- `x0`, `v0`, held at its value at `t_max`; returns x(t).
function S.solve(cfg)
  local F_0, omega, t_max = cfg.F_0 or 1, cfg.omega or 2, cfg.t_max or 40
  local motion = m.spring_motion({ k = cfg.k or 3, mu = cfg.mu or 0.1, x0 = cfg.x0, v0 = cfg.v0, dt = cfg.dt,
    force = function(t) return F_0 * math.cos(omega * t) end })
  return function(t)
    return (motion(math.min(t, t_max)))
  end
end

--- The spring and mass (`m.SpringMassSystem`) with the mass `x` right of
--- `equilibrium` (ORIGIN).
function S.spring_mass(x, opts)
  opts = opts or {}
  return m.SpringMassSystem({ x0 = x, equilibrium_position = opts.equilibrium,
    equilibrium_length = opts.equilibrium_length, mass_width = opts.mass_width, spring_radius = opts.spring_radius,
    n_spring_curls = opts.n_spring_curls, mass_color = opts.mass_color, mass_label = opts.mass_label })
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
