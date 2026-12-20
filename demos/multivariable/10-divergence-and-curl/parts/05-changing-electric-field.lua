-- ChangingElectricField: nine charged particles pushing and pulling one
-- another; the electric field they make changes as they move.
--
-- Adapted from 3Blue1Brown's "Divergence and curl" (_2018/div_curl.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local D = require 'parts.div_curl'

local DT = 1 / 30

-- A seeded normal sample (Box-Muller on an LCG).
local function normal_source(seed)
  local s = seed
  local function uniform()
    s = (s * 16807) % 2147483647
    return (s - 1) / 2147483646
  end
  return function(sigma)
    local u1, u2 = math.max(uniform(), 1e-9), uniform()
    return sigma * math.sqrt(-2 * math.log(u1)) * math.cos(2 * math.pi * u2)
  end
end

return function(scene)
  scene:section('A changing electric field', { source = 62 })
  scene:clear()
  local normal = normal_source(11)
  -- get_particles
  local particles = m.VGroup()
  for n = 0, 8 do
    local p
    if n % 2 == 0 then
      p = D.get_proton(0.2)
      p.charge = 1
    else
      p = D.get_electron(0.2)
      p.charge = -1
    end
    p.velocity = m.vec(normal(0.1), normal(0.1), 0)
    particles:add(p)
  end
  particles:arrange_in_grid({ buff = m.LARGE_BUFF })
  for _, p in ipairs(particles.submobjects) do p:shift(m.vec(normal(0.2), normal(0.2), 0)) end

  -- update_particles, integrated ahead: the field of every particle pushes
  -- each one (as in the original, whatever its own charge).
  local duration = 12
  local steps = math.ceil(duration / DT)
  local positions, velocities, charges = {}, {}, {}
  for i, p in ipairs(particles.submobjects) do
    positions[i] = { p:get_center() }
    velocities[i] = p.velocity
    charges[i] = p.charge
  end
  for k = 1, steps do
    local now = {}
    for i = 1, #positions do now[i] = { positions[i][k], charges[i] } end
    local func = D.get_force_field_func(now)
    for i = 1, #positions do
      local c = positions[i][k]
      local force = func(c)
      velocities[i] = velocities[i] + force * DT
      positions[i][k + 1] = c + velocities[i] * DT
    end
  end
  local time = m.ValueTracker(0)
  local function centers()
    local t = time:get_value() / DT
    local k = math.min(math.floor(t), steps - 1)
    local f = t - k
    local out = {}
    for i = 1, #positions do
      local a, b = positions[i][k + 1], positions[i][k + 2]
      out[i] = a + (b - a) * f
    end
    return out
  end
  local field = m.always_redraw(function()
    local cs = centers()
    local pairs_ = {}
    for i, c in ipairs(cs) do pairs_[i] = { c, charges[i] } end
    return m.VectorField(D.get_force_field_func(pairs_))
  end)
  local moving = m.always_redraw(function()
    local cs = centers()
    local g = m.VGroup()
    for i, p in ipairs(particles.submobjects) do g:add(p:copy():move_to(cs[i])) end
    return g
  end)
  scene:add(field, moving)
  scene:play(m.ChangeValue(time, 11, { run_time = 11, rate_func = m.linear }))
end
