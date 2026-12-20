-- ThreeBodiesInSpace helpers (staging.py): gravitating bodies in 3D
-- seen by manim's 3D camera (phi 70, theta -110 degrees, turning slowly),
-- projected onto the 2D scene. The motion is integrated once at build time
-- and looked up by time.
--
-- Adapted from 3Blue1Brown's "Differential equations, a tourist's guide"
-- (_2019/diffyq/part1/ of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local B = {}
local sqrt, sin, cos, floor, rad = math.sqrt, math.sin, math.cos, math.floor, math.rad

local RATE = 30 -- samples per second

--- Simulates bodies { {pos = {x,y,z}, vel = {x,y,z}, mass, color} } under
--- G for `duration` s; returns a sampler `at(i, t)` -> x, y, z.
function B.simulate(bodies, G, duration)
  local n = #bodies
  local P, V = {}, {}
  for i, b in ipairs(bodies) do
    P[i] = { b.pos[1], b.pos[2], b.pos[3] }
    V[i] = { b.vel[1], b.vel[2], b.vel[3] }
  end
  local samples = {}
  for i = 1, n do samples[i] = { P[i][1], P[i][2], P[i][3] } end
  local steps = 200
  local dt = 1 / RATE / steps
  for _ = 1, floor(duration * RATE) do
    for _ = 1, steps do
      for i = 1, n do
        local ax, ay, az = 0, 0, 0
        for j = 1, n do
          if j ~= i then
            local dx, dy, dz = P[j][1] - P[i][1], P[j][2] - P[i][2], P[j][3] - P[i][3]
            local r = sqrt(dx * dx + dy * dy + dz * dz) + 1e-3
            local k = G * bodies[j].mass / (r * r * r)
            ax, ay, az = ax + k * dx, ay + k * dy, az + k * dz
          end
        end
        for d = 1, 3 do P[i][d] = P[i][d] + V[i][d] * dt end
        V[i][1], V[i][2], V[i][3] = V[i][1] + ax * dt, V[i][2] + ay * dt, V[i][3] + az * dt
      end
    end
    for i = 1, n do
      local s = samples[i]
      s[#s + 1], s[#s + 2], s[#s + 3] = P[i][1], P[i][2], P[i][3]
    end
  end
  local last = floor(duration * RATE)
  return function(i, t)
    local x = math.max(0, math.min(last, t * RATE))
    local k = math.min(floor(x), last - 1)
    local f = x - k
    local s = samples[i]
    local a = 3 * k
    return s[a + 1] + (s[a + 4] - s[a + 1]) * f, s[a + 2] + (s[a + 5] - s[a + 2]) * f,
      s[a + 3] + (s[a + 6] - s[a + 3]) * f
  end, samples
end

--- Projects (x, y, z) for camera angles phi, theta (manim's convention:
--- phi from the z axis, theta -90 degrees looks along +y).
function B.project(x, y, z, phi, theta)
  local a = -theta - math.pi / 2
  local x1, y1 = x * cos(a) - y * sin(a), x * sin(a) + y * cos(a)
  local b = -phi
  local y2, z2 = y1 * cos(b) - z * sin(b), y1 * sin(b) + z * cos(b)
  return x1, y2, z2
end

--- A redrawn picture of the bodies from scene time `t0`: axes, trails,
--- bodies (circles of radius 0.08 sqrt(mass)) and optional velocity and
--- force arrows. `opts`: phi, theta (degrees), rate (rad/s ambient turn),
--- shift, scale, vectors (bool).
function B.view(scene, bodies, at, t0, opts)
  opts = opts or {}
  local phi, theta0, rate = rad(opts.phi or 70), rad(opts.theta or -110), opts.rate or 0.02
  local k = opts.scale or 1
  local shift = opts.shift or m.ORIGIN
  local G = opts.G or 0.5
  local function proj(x, y, z, theta)
    local px, py, pz = B.project(x, y, z, phi, theta)
    return m.vec(px * k, py * k, 0) + shift, pz
  end
  return m.always_redraw(function()
    local t = math.max(0, C.now(scene) - t0)
    local theta = theta0 + rate * t
    local g = m.VGroup()
    -- Axes (stroke 0.5).
    for _, d in ipairs({ { 1, 0, 0 }, { 0, 1, 0 }, { 0, 0, 1 } }) do
      local L = d[3] == 1 and 3.5 or 6
      g:add(m.Line(proj(-L * d[1], -L * d[2], -L * d[3], theta), proj(L * d[1], L * d[2], L * d[3], theta),
        { stroke_width = 0.5, color = m.GREY_B }))
    end
    local items = {}
    for i, b in ipairs(bodies) do
      local pts = {}
      local n = floor(t * 10)
      for j = 0, n do
        local x, y, z = at(i, t * j / math.max(n, 1))
        pts[#pts + 1] = (proj(x, y, z, theta))
      end
      if #pts >= 2 then g:add(m.VMobject(pts, { color = b.color, stroke_width = 1, stroke_opacity = 0.75 })) end
      local x, y, z = at(i, t)
      local p, depth = proj(x, y, z, theta)
      local r = 0.08 * sqrt(b.mass) * k
      local body = m.Circle({ radius = r, fill_color = b.color, fill_opacity = 0.85, stroke_width = 0.5,
        stroke_color = m.WHITE }):move_to(p)
      local grp = m.VGroup(body)
      if opts.vectors then
        local dt = 1 / 60
        local x2, y2, z2 = at(i, t + dt)
        local v = m.vec(x2 - x, y2 - y, z2 - z) / dt
        local tip = proj(x + v[1], y + v[2], z + v[3], theta)
        grp:add(m.Arrow(p, tip, { buff = 0, color = m.RED, stroke_width = 3 }))
        for j, b2 in ipairs(bodies) do
          if j ~= i then
            local ox, oy, oz = at(j, t)
            local dx, dy, dz = ox - x, oy - y, oz - z
            local rr = sqrt(dx * dx + dy * dy + dz * dz)
            local f = 4 / (rr * rr * rr)
            local ftip = proj(x + f * dx, y + f * dy, z + f * dz, theta)
            grp:add(m.Arrow(p, ftip, { buff = 0, color = m.YELLOW, stroke_width = 3 }))
          end
        end
      end
      items[#items + 1] = { depth, grp }
    end
    table.sort(items, function(a, b) return a[1] < b[1] end)
    for _, it in ipairs(items) do g:add(it[2]) end
    return g
  end)
end

return B
