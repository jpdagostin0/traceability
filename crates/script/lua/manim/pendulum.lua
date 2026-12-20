-- The 2019 differential equations series' pendulum (manim's Pendulum,
-- GravityVector and ThetaVsTAxes from _2019/diffyq/part1/pendulum.py).
--
-- manim swings a pendulum with a dt updater. A scene here is a timeline
-- drawn at any time, so `start_swinging(scene)` / `end_swinging(scene)` mark
-- spans of scene time instead: the motion theta'' = -damping theta' -
-- (g / L) sin(theta) is integrated once (RK4) and looked up by time. While
-- it swings the scene draws a redrawn copy (`pendulum.live`); outside the
-- spans the pendulum is an ordinary group that animations can move.

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local sin, cos, floor, max, min, sqrt, PI = math.sin, math.cos, math.floor, math.max, math.min, math.sqrt, math.pi
local vec, tovec = I.vec, I.tovec

local DEFAULTS = {
  length = 3, gravity = 9.8, weight_diameter = 0.5, initial_theta = 0.3, omega = 0, damping = 0.1,
  top_point = nil, theta_label_height = 0.25, set_theta_label_height_cap = false,
  include_theta_label = true, include_velocity_vector = false, velocity_vector_multiple = 0.5,
  max_velocity_vector_length_to_length_ratio = 0.5, angle_arc_radius = 1,
  rod_color = M.GREY_B, rod_width = 3, weight_color = M.GREY_BROWN, velocity_color = M.RED,
  dashed_line_color = M.WHITE, dashed_line_width = 2, num_dashes = 25,
}

local STEP = 1 / 240 -- integration step (physical seconds)
local SAMPLE = 1 / 60 -- stored samples

local Pendulum = {}

-- Physics: one RK4 step of (theta, omega).
local function rk4(p, th, om, h)
  local k = p.gravity / p.length
  local function f(a, w) return w, -p.damping * w - k * sin(a) end
  local a1, w1 = f(th, om)
  local a2, w2 = f(th + a1 * h / 2, om + w1 * h / 2)
  local a3, w3 = f(th + a2 * h / 2, om + w2 * h / 2)
  local a4, w4 = f(th + a3 * h, om + w3 * h)
  return th + h / 6 * (a1 + 2 * a2 + 2 * a3 + a4), om + h / 6 * (w1 + 2 * w2 + 2 * w3 + w4)
end

-- The state `dt` scene seconds into swing `seg` (samples extended lazily).
local function seg_state(p, seg, dt)
  dt = max(0, dt) * (seg.speed or 1)
  local s = seg.samples
  local want = floor(dt / SAMPLE) + 2
  while #s / 2 < want do
    local th, om = s[#s - 1], s[#s]
    for _ = 1, floor(SAMPLE / STEP + 0.5) do th, om = rk4(p, th, om, STEP) end
    s[#s + 1], s[#s + 2] = th, om
  end
  local x = dt / SAMPLE
  local k = floor(x)
  local f = x - k
  local th0, om0, th1, om1 = s[2 * k + 1], s[2 * k + 2], s[2 * k + 3], s[2 * k + 4]
  return th0 + (th1 - th0) * f, om0 + (om1 - om0) * f
end

-- The scene time "now": the drawn frame's while drawing, else the
-- swinging scene's.
local function now(p)
  if I.drawing then return I.drawing.time end
  return p.swing_scene and p.swing_scene.time or 0
end

--- The angle and angular velocity at scene time `t` (now by default).
function Pendulum:state_at(t)
  if self.tracker then return self.tracker:get_value(), self.omega_tracker and self.omega_tracker:get_value() or 0 end
  t = t or now(self)
  local th, om = self.theta0, self.omega0
  for _, seg in ipairs(self.swings) do
    if t < seg.t0 then break end
    if seg.t1 and t >= seg.t1 then
      th, om = seg.th1, seg.om1
    else
      return seg_state(self, seg, t - seg.t0)
    end
  end
  return th, om
end

function Pendulum:get_theta(t) return (self:state_at(t)) end
function Pendulum:get_omega(t) return select(2, self:state_at(t)) end
function Pendulum:get_fixed_point() return self.fixed_point_tracker:get_center() end

local function abs_nonzero(a)
  if math.abs(a) < 1e-4 then return a < 0 and -1e-4 or 1e-4 end
  return a
end

-- Moves the rotating parts of group `g` (this pendulum or a copy) to
-- `theta` (and the velocity vector to `omega`).
local function pose(p, g, theta, omega)
  local top = g.fixed_point_tracker:get_center()
  local L = p.length
  local tip = top + vec(L * sin(theta), -L * cos(theta), 0)
  g.rod:put_start_and_end_on(top, tip)
  g.weight:move_to(tip)
  g.dashed_line:put_start_and_end_on(top, top + vec(0, -L, 0))
  local arc_angle = p.get_arc_angle_theta and p.get_arc_angle_theta(theta) or theta
  local r = p.angle_arc_radius
  local arc = M.Arc({ arc_center = top, start_angle = -PI / 2, angle = abs_nonzero(arc_angle), radius = r })
  g.angle_arc:become(arc)
  if g.theta_label then
    local h = p.theta_label_height
    if p.set_theta_label_height_cap then h = min(h, max(0.01, g.angle_arc:get_width())) end
    local mid = -PI / 2 + arc_angle / 2
    local d = r + h
    g.theta_label:set_height(h)
    g.theta_label:move_to(top + vec(d * cos(mid), d * sin(mid), 0))
  end
  if g.velocity_vector then
    local max_len = p.max_velocity_vector_length_to_length_ratio * L
    local m = max(-max_len, min(max_len, p.velocity_vector_multiple * (omega or 0)))
    local dir = vec(cos(theta), sin(theta), 0)
    if math.abs(m) < 1e-3 then m = 1e-3 end
    g.velocity_vector:put_start_and_end_on(tip, tip + dir * m)
  end
  return g
end

--- Sets the angle (and keeps omega) while the pendulum is still.
function Pendulum:set_theta(theta)
  self.theta0 = theta
  if #self.swings > 0 then
    local last = self.swings[#self.swings]
    if last.t1 then last.th1 = theta end
  end
  pose(self, self, theta, self:get_omega())
  return self
end

function Pendulum:set_omega(omega)
  self.omega0 = omega
  local last = self.swings[#self.swings]
  if last and last.t1 then last.om1 = omega end
  return self
end

--- Starts swinging at the scene's current time; `opts.speed` runs the
--- physics faster than the scene (1).
function Pendulum:start_swinging(scene, opts)
  if self.swinging then return self end
  local th, om = self:state_at(scene.time)
  self.swing_scene = scene
  local seg = { t0 = scene.time, samples = { th, om }, speed = opts and opts.speed }
  self.swings[#self.swings + 1] = seg
  local template = self:copy()
  local p = self
  self.live = M.always_redraw(function()
    local t = now(p)
    local a, w = p:state_at(t)
    return pose(p, template:copy(), a, w)
  end)
  self.swinging = true
  scene:remove(self)
  scene:add(self.live)
  return self
end

--- Stops at the scene's current time; the pendulum keeps that angle.
function Pendulum:end_swinging(scene)
  if not self.swinging then return self end
  local seg = self.swings[#self.swings]
  local th, om = seg_state(self, seg, scene.time - seg.t0)
  seg.t1, seg.th1, seg.om1 = scene.time, th, om
  self.swinging = false
  scene:remove(self.live)
  pose(self, self, th, om)
  scene:add(self)
  return self
end

--- A pendulum hanging from `top_point` (2 UP): fields `rod`, `weight`,
--- `dashed_line`, `angle_arc`, `theta_label`, `velocity_vector` (with
--- `include_velocity_vector`), `rotating_group`; manim's CONFIG names.
function M.Pendulum(opts)
  local p = M.VGroup()
  for k, v in pairs(DEFAULTS) do p[k] = v end
  for k, v in pairs(opts or {}) do p[k] = v end
  for k, v in pairs(Pendulum) do p[k] = v end
  local top = tovec(p.top_point or M.UP * 2)
  p.fixed_point_tracker = M.VectorizedPoint(top)
  p.dashed_line = M.DashedLine(top, top + vec(0, -p.length, 0), {
    color = p.dashed_line_color, stroke_width = p.dashed_line_width,
    dash_length = p.length / p.num_dashes / 2,
  })
  p.rod = M.Line(top, top + vec(0, -p.length, 0), { color = p.rod_color, stroke_width = p.rod_width })
  p.weight = M.Circle({ radius = p.weight_diameter / 2, fill_color = p.weight_color, fill_opacity = 1,
    stroke_color = M.BLACK, stroke_width = 1, stroke_opacity = 0.5 })
  p.angle_arc = M.Arc({ arc_center = top, start_angle = -PI / 2, angle = 0.1, radius = p.angle_arc_radius,
    color = M.WHITE, stroke_width = 2 })
  p:add(p.fixed_point_tracker, p.dashed_line, p.rod, p.weight, p.angle_arc)
  if p.include_theta_label then
    p.theta_label = M.Tex('\\theta')
    p:add(p.theta_label)
  end
  if p.include_velocity_vector then
    p.velocity_vector = M.Arrow(M.ORIGIN, M.RIGHT, { buff = 0, color = p.velocity_color })
    p:add(p.velocity_vector)
  end
  p.rotating_group = M.VGroup(p.rod, p.weight)
  p.swings = {}
  p.theta0, p.omega0 = p.initial_theta, p.omega
  pose(p, p, p.theta0, p.omega0)
  return p
end

--- Drives the angle by a ValueTracker instead of physics (manim's
--- `pendulum.add_updater(lambda p: p.set_theta(tracker.get_value()))`):
--- the scene shows a copy redrawn at the tracker's angle until `unfollow`.
--- `omega_tracker` drives the velocity vector. Anything with a
--- `get_value` method works as a tracker (a function of scene time too).
--- `opts.offset()` (a vector) shifts the drawn pendulum, e.g. to keep it
--- in a corner of a moving camera (manim's MaintainPositionRelativeTo).
function Pendulum:follow(scene, tracker, omega_tracker, opts)
  self.tracker, self.omega_tracker = tracker, omega_tracker
  local template = self:copy()
  local p = self
  local offset = opts and opts.offset
  self.live = M.always_redraw(function()
    local g = template:copy()
    if offset then g:shift(offset()) end
    return pose(p, g, p:state_at())
  end)
  self.swinging = true
  scene:remove(self)
  scene:add(self.live)
  return self
end

--- Ends `follow`, keeping the tracker's current angle.
function Pendulum:unfollow(scene)
  local th, om = self:state_at()
  self.tracker, self.omega_tracker = nil, nil
  self.omega0 = om
  self.swinging = false
  scene:remove(self.live)
  self:set_theta(th)
  scene:add(self)
  return self
end

--- The tip of the rod at scene time `t` (now), following the swing.
function Pendulum:get_weight_center(t)
  if not self.swinging and not I.drawing then return self.weight:get_center() end
  local top = self:get_fixed_point()
  local th = self:get_theta(t)
  return top + vec(self.length * sin(th), -self.length * cos(th), 0)
end

--- manim's GravityVector: a yellow arrow of `gravity * length_multiple`
--- (1/9.8) hanging from the weight, redrawn so it follows the swing.
--- `with_components` adds the dashed component lines along and across the
--- rod (manim's `add_component_lines`).
function M.GravityVector(pendulum, opts)
  opts = opts or {}
  local len = (opts.length_multiple or 1 / 9.8) * pendulum.gravity
  local color = opts.color or M.YELLOW
  local function build()
    local base = pendulum:get_weight_center()
    local g = M.VGroup(M.Arrow(base, base + vec(0, -len, 0), { buff = 0, color = color }))
    if opts.with_components then
      local th = pendulum:get_theta()
      local x_new = vec(cos(th), sin(th), 0)
      local tip = base + vec(0, -len, 0)
      local d = -len * sin(th)
      local corner = base + x_new * d
      g:add(M.DashedLine(base, corner, { dash_length = 0.025, stroke_width = 2 }),
        M.DashedLine(corner, tip, { dash_length = 0.025, stroke_width = 2 }))
    end
    return g
  end
  return M.always_redraw(build)
end

local ThetaVsTAxes = {}

--- manim's ThetaVsTAxes: t from 0 to 8, theta from -pi/2 to pi/2 (1.5 per
--- unit, ticks every pi/8), labels `t` and `theta(t)`, numbers on t and
--- pi/4 multiples on theta. Options: x_max, y_max, x_unit, y_unit.
function M.ThetaVsTAxes(opts)
  opts = opts or {}
  local x_max = opts.x_max or 8
  local y_max = opts.y_max or PI / 2
  local y_min = opts.y_min or -y_max
  local x_unit, y_unit = opts.x_unit or 1, opts.y_unit or 1.5
  local axes = M.Axes({
    x_range = { 0, x_max, opts.x_step or 1 }, y_range = { y_min, y_max, PI / 8 },
    x_length = x_max * x_unit, y_length = (y_max - y_min) * y_unit,
    axis_config = { color = 0xEEEEEE, stroke_width = 2, include_tip = false },
  })
  for k, v in pairs(ThetaVsTAxes) do axes[k] = v end
  axes.x_max = x_max
  local x_axis, y_axis = axes.x_axis, axes.y_axis
  axes.t_label = M.Tex('t'):next_to(x_axis:get_right(), M.UP, M.MED_SMALL_BUFF)
  axes.theta_label = M.Tex('\\theta(t)'):next_to(y_axis:get_top(), M.UP, M.SMALL_BUFF)
  axes.x_axis_label, axes.y_axis_label = axes.t_label, axes.theta_label
  local numbers = M.VGroup()
  for x = 1, x_max, opts.number_step or 1 do
    numbers:add(M.Tex(tostring(x), { font_size = 28 }):next_to(axes:c2p(x, 0), M.DOWN, M.SMALL_BUFF))
  end
  local coords = M.VGroup()
  local texs = { '\\pi / 4', '\\pi / 2', '3 \\pi / 4', '\\pi' }
  for i, tex in ipairs(texs) do
    for _, sgn in ipairs({ 1, -1 }) do
      local v = sgn * i * PI / 4
      if v <= y_max + 1e-9 and v >= y_min - 1e-9 then
        coords:add(M.Tex((sgn < 0 and '-' or '') .. tex):scale(0.5):next_to(axes:c2p(0, v), M.LEFT, M.MED_SMALL_BUFF))
      end
    end
  end
  axes.x_numbers, axes.y_coordinates = numbers, coords
  axes:add(axes.t_label, axes.theta_label, numbers, coords)
  return axes
end

--- The graph of the pendulum's angle drawn live from scene time `t0`
--- (manim's get_live_drawn_graph; `t_max` defaults to the axis length):
--- theta(t0 + s) at t = s, growing as the scene plays.
function ThetaVsTAxes:get_live_drawn_graph(pendulum, t0, opts)
  opts = opts or {}
  local t_max = opts.t_max or self.x_max
  local color = opts.color or M.GREEN
  local width = opts.stroke_width or 3
  local axes = self
  local step = 1 / 30
  local cache = {} -- points at s = i * step, computed once
  return M.always_redraw(function()
    local t = I.drawing and I.drawing.time or t0
    local span = min(t_max, t - t0)
    if span <= 0 then return M.VGroup() end
    local n = floor(span / step)
    for i = #cache, n do cache[i + 1] = axes:c2p(i * step, pendulum:get_theta(t0 + i * step)) end
    local pts = {}
    for i = 1, n + 1 do pts[i] = cache[i] end
    pts[#pts + 1] = axes:c2p(span, pendulum:get_theta(t0 + span))
    return M.VMobject(pts, { color = color, stroke_width = width })
  end)
end

M.pendulum_vector_field_func = function(point, mu, g, L)
  mu, g, L = mu or 0.1, g or 9.8, L or 3
  local p = tovec(point)
  return vec(p[2], -sqrt(g / L) * sin(p[1]) - mu * p[2], 0)
end
