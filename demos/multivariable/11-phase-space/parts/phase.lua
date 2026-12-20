-- VisualizeStates' machinery (phase_space.py), shared by the phase-space
-- scenes: the theta / theta-dot plane, the pendulum picture in the corner
-- whose state is a dot on the plane, the field of the damped pendulum, and
-- a state "driver" that is either held by two trackers or flowing under
-- the pendulum's physics (manim ties pendulum and dot with updaters; here
-- both read the driver at the drawn time).
--
-- Adapted from 3Blue1Brown's "Differential equations, a tourist's guide"
-- (_2019/diffyq/part1/phase_space.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local P = {}
local PI = math.pi

P.LITTLE = { length = 1, gravity = 4.9, weight_diameter = 0.3, include_theta_label = false,
  include_velocity_vector = true, angle_arc_radius = 0.2, velocity_vector_multiple = 0.25,
  max_velocity_vector_length_to_length_ratio = 0.8 }
P.BIG = { length = 1.6, gravity = 4.9, damping = 0.2, weight_diameter = 0.3, include_velocity_vector = true,
  angle_arc_radius = 0.5, initial_theta = 80 * PI / 180, omega = -1, set_theta_label_height_cap = true }

--- The phase plane (unit 1 in both directions, vertical lines every pi/2),
--- with theta / theta-dot labels and pi/2 multiples on the theta axis.
--- `opts`: x_max (2 pi), y_max (4), x_unit (1), y_unit (1).
function P.plane(opts)
  opts = opts or {}
  local x_max, y_max = opts.x_max or 2 * PI, opts.y_max or 4
  local xu, yu = opts.x_unit or 1, opts.y_unit or 1
  local plane = m.NumberPlane({ x_range = { -x_max, x_max, PI / 2 }, y_range = { -y_max, y_max, 1 },
    x_length = 2 * x_max * xu, y_length = 2 * y_max * yu, faded_line_ratio = 4,
    background_line_style = { stroke_width = 1, stroke_color = m.BLUE_D } })
  local x_label = m.Tex('\\theta'):next_to(plane:c2p(x_max, 0), m.UL, m.SMALL_BUFF)
  local y_label = m.Tex('\\dot\\theta'):set_color(m.YELLOW):next_to(plane:c2p(0, y_max), m.DR, m.SMALL_BUFF)
  x_label:add_background_rectangle()
  y_label:add_background_rectangle()
  plane.axis_labels = m.VGroup(x_label, y_label)
  local numbers = m.VGroup()
  for y = -y_max + 1, y_max - 1 do
    if y ~= 0 then numbers:add(m.Tex(tostring(y)):scale(0.5):next_to(plane:c2p(0, y), m.DL, m.SMALL_BUFF)) end
  end
  plane.y_numbers = numbers
  local coords = m.VGroup()
  local texs = { '\\pi \\over 2', '\\pi', '3\\pi \\over 2', '\\tau' }
  for i, tex in ipairs(texs) do
    for _, u in ipairs({ -1, 1 }) do
      local v = u * i * PI / 2
      if math.abs(v) <= x_max + 1e-6 then
        local label = m.Tex((u < 0 and '-' or '') .. '{' .. tex .. '}'):scale(0.5)
        if label:get_height() > 0.4 then label:set_height(0.4) end
        coords:add(label:next_to(plane:c2p(v, 0), m.DR, m.SMALL_BUFF))
      end
    end
  end
  plane.x_coords = coords
  plane:add(plane.axis_labels, numbers, coords)
  return plane
end

--- The damped pendulum's field as drawn (pendulum_vector_field_func with
--- the big pendulum's mu, g, L), in plane coordinates mapped to points.
function P.field_func(plane, cfg)
  cfg = cfg or P.BIG
  return function(p)
    local x, y = plane:p2c(p)
    local v = m.pendulum_vector_field_func(m.vec(x, y, 0), cfg.damping or 0.1, cfg.gravity, cfg.length)
    return plane:c2p(x + v[1], y + v[2]) - plane:c2p(x, y)
  end
end

--- The same field in plain coordinates scaled by the plane's units
--- (cheaper: for stream lines and flows that run many steps).
function P.fast_field_func(cfg, mu, xu, yu)
  cfg = cfg or P.BIG
  xu, yu = xu or 1, yu or 1
  local k = math.sqrt(cfg.gravity / cfg.length)
  mu = mu or cfg.damping or 0.1
  return function(p)
    local x, y = p[1] / xu, p[2] / yu
    return m.vec(y * xu, (-k * math.sin(x) - mu * y) * yu, 0)
  end
end

--- A driver of the state (theta, omega): `track()` holds it at the two
--- trackers; `flow(cfg, T)` lets the pendulum's physics carry it from the
--- current state. `get(t)` reads it at scene time t (the drawn time).
function P.driver(scene, theta_tracker, omega_tracker, cfg)
  cfg = cfg or P.BIG
  local d = { segs = {} }
  function d:get(t)
    t = t or C.now(scene)
    local seg
    for _, s in ipairs(self.segs) do
      if s.t0 <= t + 1e-9 then seg = s end
    end
    if not seg or seg.kind == 'track' then return theta_tracker:get_value(), omega_tracker:get_value() end
    local path, rate = seg.path, 30
    local x = math.max(0, (t - seg.t0) * rate)
    local n = #path / 3 - 1
    if x >= n then return path[3 * n + 1], path[3 * n + 2] end
    local k = math.floor(x)
    local f = x - k
    return path[3 * k + 1] + (path[3 * k + 4] - path[3 * k + 1]) * f,
      path[3 * k + 2] + (path[3 * k + 5] - path[3 * k + 2]) * f
  end
  function d:track()
    local th, om = self:get(scene.time)
    theta_tracker:set_value(th)
    omega_tracker:set_value(om)
    self.segs[#self.segs + 1] = { t0 = scene.time, kind = 'track' }
  end
  function d:flow(T)
    local th, om = self:get(scene.time)
    T = T or 60
    local k, mu = cfg.gravity / cfg.length, cfg.damping or 0.1
    local path = m.flow_trajectory(function(p) return m.vec(p[2], -k * math.sin(p[1]) - mu * p[2], 0) end,
      m.vec(th, om, 0), T, math.floor(T * 30), { escape = 1e9, max_step = 0.02 })
    self.segs[#self.segs + 1] = { t0 = scene.time, kind = 'flow', path = path }
    return self.segs[#self.segs]
  end
  d.theta = { get_value = function() return (d:get()) end }
  d.omega = { get_value = function() return select(2, d:get()) end }
  return d
end

--- The flexible state picture: a dark square in the upper left with the
--- big pendulum following the driver.
function P.state_picture(scene, driver, cfg)
  local buff = m.MED_SMALL_BUFF
  local height = m.FRAME_HEIGHT / 2 - buff
  local rect = m.Square({ side_length = height, stroke_color = m.WHITE, stroke_width = 2, fill_color = '#111111',
    fill_opacity = 1 })
  rect:to_corner(m.UL, buff / 2)
  local opts = {}
  for k, v in pairs(cfg or P.BIG) do opts[k] = v end
  opts.top_point = rect:get_center()
  local pendulum = m.Pendulum(opts)
  local state = m.VGroup(rect, pendulum)
  state.rect, state.pendulum = rect, pendulum
  return state
end

--- Shows the state picture with its pendulum following the driver.
function P.show_state(scene, state, driver)
  scene:add(state)
  state.pendulum:follow(scene, driver.theta, driver.omega)
end

--- The trajectory traced by a flow segment from its start to now.
function P.trajectory(scene, plane, seg, opts)
  opts = opts or {}
  return m.always_redraw(function()
    local t = C.now(scene) - seg.t0
    local path = seg.path
    local n = math.min(#path / 3 - 1, math.floor(t * 30))
    if n < 1 then return m.VGroup() end
    local pts = {}
    for i = 0, n do pts[#pts + 1] = plane:c2p(path[3 * i + 1], path[3 * i + 2]) end
    return m.VMobject(pts, { color = opts.color or m.RED, stroke_width = opts.stroke_width or 1 })
  end)
end

--- The dot at the driver's state.
function P.state_dot(plane, driver, color)
  return m.always_redraw(function()
    return m.Dot(plane:c2p(driver:get()), { color = color or m.PINK })
  end)
end

return P
