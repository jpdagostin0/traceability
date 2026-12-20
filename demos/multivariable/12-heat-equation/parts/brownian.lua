-- BrownianMotion's particles (_2019/diffyq/part2/staging.py): little
-- particles bouncing in a box with elastic collisions against each other, the
-- walls and one big yellow particle, whose path is traced.
--
-- Adapted from 3Blue1Brown's "But what is a partial differential
-- equation? | DE2" (github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
--
-- manim steps the particles in an updater; here the whole run is simulated
-- once when the part is built (fixed steps, seeded), so any frame can be
-- drawn from the stored positions.
local m = require 'manim'

local B = {}

-- A small seeded generator, so every load simulates the same run.
local function rng(seed)
  local s = seed
  return function()
    s = (s * 16807) % 2147483647
    return s / 2147483647
  end
end

--- Simulates `duration` seconds; returns frames[k] = { {x, y}, ... } every
--- `dt`, the big particle first.
function B.simulate(cfg)
  local L, n, dt = cfg.L or 3, cfg.n_particles or 100, cfg.dt or 1 / 30
  local rand = rng(cfg.random_seed or 2)
  local ps = { { x = 0, y = 0, vx = 0, vy = 0, m = cfg.m2 or 100, r = cfg.r2 or 0.5 } }
  local r1, max_v = cfg.r1 or 0.05, cfg.max_v or 5
  for _ = 1, n do
    local x, y = (rand() * 2 - 1) * (L - r1), (rand() * 2 - 1) * (L - r1)
    local speed, angle = rand() * max_v, rand() * 2 * math.pi
    if math.sqrt(x * x + y * y) > ps[1].r + r1 then
      ps[#ps + 1] = { x = x, y = y, vx = speed * math.cos(angle), vy = speed * math.sin(angle), m = cfg.m1 or 1, r = r1 }
    end
  end
  local frames = {}
  local steps = math.ceil(cfg.duration / dt)
  local sub = 2
  for k = 0, steps do
    local f = {}
    for i, p in ipairs(ps) do f[i] = { p.x, p.y } end
    frames[k] = f
    for _ = 1, sub do
      local h = dt / sub
      for _, p in ipairs(ps) do p.x, p.y = p.x + p.vx * h, p.y + p.vy * h end
      -- Collisions with the big particle and between little ones nearby.
      for i = 1, #ps do
        local p1 = ps[i]
        for j = i + 1, #ps do
          local p2 = ps[j]
          local vx, vy = p2.x - p1.x, p2.y - p1.y
          local rs = p1.r + p2.r
          if math.abs(vx) < rs and math.abs(vy) < rs then
            local dist = math.sqrt(vx * vx + vy * vy)
            if dist < rs and dist > 1e-9 then
              local ux, uy = vx / dist, vy / dist
              local push = (dist - rs - 0.01) / 2
              p1.x, p1.y = p1.x + push * ux, p1.y + push * uy
              p2.x, p2.y = p2.x - push * ux, p2.y - push * uy
              local m1, m2 = p1.m, p2.m
              local u1x, u1y, u2x, u2y = p1.vx, p1.vy, p2.vx, p2.vy
              p1.vx = (m2 * (u2x - u1x) + m1 * u1x + m2 * u2x) / (m1 + m2)
              p1.vy = (m2 * (u2y - u1y) + m1 * u1y + m2 * u2y) / (m1 + m2)
              p2.vx = (m1 * (u1x - u2x) + m1 * u1x + m2 * u2x) / (m1 + m2)
              p2.vy = (m1 * (u1y - u2y) + m1 * u1y + m2 * u2y) / (m1 + m2)
            end
          end
        end
        if math.abs(p1.x) + p1.r > L then
          p1.x = (p1.x > 0 and 1 or -1) * (L - p1.r)
          p1.vx = -p1.vx
        end
        if math.abs(p1.y) + p1.r > L then
          p1.y = (p1.y > 0 and 1 or -1) * (L - p1.r)
          p1.vy = -p1.vy
        end
      end
    end
  end
  frames.dt, frames.radii = dt, {}
  for i, p in ipairs(ps) do frames.radii[i] = p.r end
  return frames
end

--- The frame index at tracker time `t`.
function B.index(frames, t)
  return math.max(0, math.min(#frames, math.floor(t / frames.dt + 0.5)))
end

--- Particles drawn at time `t` (seconds), centred at `center`.
function B.particles(frames, t, center)
  local f = frames[B.index(frames, t)]
  local g = m.VGroup()
  for i, p in ipairs(f) do
    local pos = center + m.vec(p[1], p[2], 0)
    if i == 1 then
      g:add(m.Dot(pos, { radius = frames.radii[1], color = m.YELLOW, fill_opacity = 1 }))
    else
      g:add(m.Dot(pos, { radius = frames.radii[i], color = m.WHITE, fill_opacity = 0.7 }))
    end
  end
  return g
end

--- The big particle's path up to time `t`.
function B.path(frames, t, center)
  local pts = {}
  for k = 0, B.index(frames, t) do
    local p = frames[k][1]
    pts[#pts + 1] = center + m.vec(p[1], p[2], 0)
  end
  if #pts < 2 then pts[2] = pts[1] end
  return m.VMobject(pts, { color = m.BLUE, stroke_width = 3 })
end

return B
