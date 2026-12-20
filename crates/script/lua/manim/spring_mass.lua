-- A mass on a spring (3Blue1Brown's SrpingMassSystem from the 2025 Laplace
-- videos): a coiled spring from a fixed point to a labelled square mass, and
-- the motion of m x'' + mu x' + k x = F(t) for drawing it at any time.

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local sin, cos, floor, max, min, TAU = math.sin, math.cos, math.floor, math.max, math.min, 2 * math.pi
local tovec, vec, norm, normalize = I.tovec, I.vec, I.norm, I.normalize

local SpringMass = I.class('SpringMassSystem', M.Mobject)
I.SpringMassSystem = SpringMass

--- A spring and mass along `direction` (RIGHT): `x0` (0, the mass's offset
--- from `equilibrium_position`, ORIGIN), `equilibrium_length` (7, from the
--- fixed end to the mass's centre at rest), `spring_stroke_color` (GREY_B),
--- `spring_stroke_width` (2), `spring_radius` (0.25), `n_spring_curls` (8),
--- `mass_width` (1), `mass_color` (BLUE_E), `mass_label` ('m'), plus `k`
--- (3), `mu` (0.1) and `v0` (0) kept for `spring_motion`. Fields `spring`,
--- `mass` (with `mass.label`); `set_x(x)` moves the mass and stretches the
--- spring, `get_x()` reads the offset.
function M.SpringMassSystem(opts)
  opts = opts or {}
  local self = setmetatable(I.new_mobject('group'), SpringMass)
  self.direction = normalize(tovec(opts.direction or M.RIGHT))
  self.equilibrium_position = tovec(opts.equilibrium_position or M.ORIGIN)
  self.mass_width = opts.mass_width or 1
  self.fixed_spring_point = self.equilibrium_position
    - self.direction * ((opts.equilibrium_length or 7) - 0.5 * self.mass_width)
  self.spring_radius = opts.spring_radius or 0.25
  self.n_curls = opts.n_spring_curls or 8
  self.k, self.mu, self.v0 = opts.k or 3, opts.mu or 0.1, opts.v0 or 0
  local mass = M.Square({ side_length = self.mass_width, color = M.WHITE, stroke_width = 1,
    fill_color = opts.mass_color or M.BLUE_E, fill_opacity = 1 })
  if opts.mass_label ~= false then
    local label = M.Tex(opts.mass_label or 'm')
    label:set_height(min(0.5 * self.mass_width, label:get_height()))
    if label:get_width() > 0.5 * self.mass_width then label:set_width(0.5 * self.mass_width) end
    mass:add(label)
    mass.label = label
  end
  local spring = M.VMobject({ M.ORIGIN, M.RIGHT }, {
    color = opts.spring_stroke_color or M.GREY_B, stroke_width = opts.spring_stroke_width or 2 })
  self.spring, self.mass = spring, mass
  self:add(spring, mass)
  self.x = 0
  self:set_x(opts.x0 or 0)
  return self
end

--- Moves the mass to offset `x` and stretches the spring to reach it.
function SpringMass:set_x(x)
  local d = self.direction
  local perp = vec(-d[2], d[1], 0)
  self.mass:move_to(self.equilibrium_position + d * x)
  local a = self.fixed_spring_point
  local b = self.equilibrium_position + d * (x - 0.5 * self.mass_width + M.SMALL_BUFF)
  local length = max(0.05, I.dot(b - a, d))
  local n = floor(self.n_curls * 24)
  local pts = {}
  for i = 0, n do
    local t = self.n_curls * i / n
    local p = a + d * (length * t / self.n_curls) - perp * (self.spring_radius * sin(TAU * t))
    pts[#pts + 1], pts[#pts + 2], pts[#pts + 3] = p[1], p[2], p[3]
  end
  self.spring.points = pts
  I.touch(self.spring)
  self.x = x
  return self
end

function SpringMass:get_x() return self.x end

--- The motion of a mass on a spring, m x'' + mu x' + k x = force(t), from
--- `x0` and `v0` at t = 0: returns `f(t) -> x, v` (RK4 steps of `dt`, 1/120 s,
--- computed as far as asked and kept). Options `x0` (0), `v0` (0), `k` (3),
--- `mu` (0.1), `m` (1), `force` (none).
function M.spring_motion(opts)
  opts = opts or {}
  local k, mu, mass, force = opts.k or 3, opts.mu or 0.1, opts.m or 1, opts.force
  local dt = opts.dt or 1 / 120
  local xs, vs = { opts.x0 or 0 }, { opts.v0 or 0 }
  local function accel(t, x, v)
    local f = -k * x - mu * v
    if force then f = f + force(t) end
    return f / mass
  end
  local function extend(n)
    for i = #xs, n do
      local t, x, v = (i - 1) * dt, xs[i], vs[i]
      local k1x, k1v = v, accel(t, x, v)
      local k2x, k2v = v + k1v * dt / 2, accel(t + dt / 2, x + k1x * dt / 2, v + k1v * dt / 2)
      local k3x, k3v = v + k2v * dt / 2, accel(t + dt / 2, x + k2x * dt / 2, v + k2v * dt / 2)
      local k4x, k4v = v + k3v * dt, accel(t + dt, x + k3x * dt, v + k3v * dt)
      xs[i + 1] = x + (k1x + 2 * k2x + 2 * k3x + k4x) * dt / 6
      vs[i + 1] = v + (k1v + 2 * k2v + 2 * k3v + k4v) * dt / 6
    end
  end
  return function(t)
    t = max(0, t)
    local i = floor(t / dt) + 1
    if i + 1 > #xs then extend(i + 1) end
    local a = t / dt - (i - 1)
    return xs[i] + (xs[i + 1] - xs[i]) * a, vs[i] + (vs[i + 1] - vs[i]) * a
  end
end
