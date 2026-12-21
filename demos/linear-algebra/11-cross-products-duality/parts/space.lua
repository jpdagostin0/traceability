-- The 3D renders of the video (ThreeDTripleCrossProduct,
-- ThreeDMovingVariableVector, ThreeDDotProductProjection, ... are empty
-- classes in the source: the video shows footage rendered elsewhere). Drawn
-- here in the 2D scene by projecting a slowly turning 3D camera view by
-- hand: yellow axes, the fixed vectors v and w with their
-- parallelogram, a variable vector u = (x, y, z) with the parallelepiped
-- on u, v, w, and the dual vector p = v x w with the projection of u onto
-- its line.
--
-- Adapted from 3Blue1Brown's "Cross products in the light of linear
-- transformations" (_2016/eola/chapter8p2.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local cos, sin, sqrt = math.cos, math.sin, math.sqrt
local Space = {}
Space.__index = Space

local PHI = 68 * m.DEGREES
local V = { 1.6, -0.6, 0.3 }
local W = { 0.5, 1.5, 0.4 }

local function dot(a, b) return a[1] * b[1] + a[2] * b[2] + a[3] * b[3] end
local function add(a, b) return { a[1] + b[1], a[2] + b[2], a[3] + b[3] } end
local function sub(a, b) return { a[1] - b[1], a[2] - b[2], a[3] - b[3] } end
local function mul(a, k) return { a[1] * k, a[2] * k, a[3] * k } end
local function cross(a, b)
  return { a[2] * b[3] - a[3] * b[2], a[3] * b[1] - a[1] * b[3], a[1] * b[2] - a[2] * b[1] }
end

Space.V, Space.W, Space.P = V, W, cross(V, W)
Space.dot, Space.cross = dot, cross

--- A view in the scene (added on top): trackers `theta` (the camera's turn
--- about z), `u` (three trackers, the variable vector) and one opacity
--- tracker per layer in `self.show` (`grid`, `v`, `w`, `para`, `box`, `uvec`,
--- `p`, `perp` (u's height above the plane), `line` (the line through p),
--- `proj` (u projected onto that line)). `opts.show` sets layers' start
--- values, `opts.u` u's start, `opts.u_label` its TeX.
function Space.new(scene, opts)
  opts = opts or {}
  local self = setmetatable({
    scene = scene,
    theta = m.ValueTracker(opts.theta or -70 * m.DEGREES),
    spin = opts.spin or 0.06,
    scale = opts.scale or 1.15,
    center = opts.center or m.vec(0, -1.3, 0),
    u_label = opts.u_label or '\\vec{\\textbf{u}}',
    u_color = opts.u_color or m.WHITE,
    show = {},
  }, Space)
  local u = opts.u or { 0.4, -1.0, 1.7 }
  self.u = { m.ValueTracker(u[1]), m.ValueTracker(u[2]), m.ValueTracker(u[3]) }
  local start = { grid = 1, v = 1, w = 1, para = 0, box = 0, uvec = 0, p = 0, perp = 0, line = 0, proj = 0 }
  for k, v in pairs(opts.show or {}) do start[k] = v end
  for k, v in pairs(start) do self.show[k] = m.ValueTracker(v) end
  self.mob = m.always_redraw(function() return self:build() end)
  scene:add(self.mob)
  return self
end

function Space:project(p)
  local th = self.theta:get_value()
  local ct, st = cos(th + math.pi / 2), sin(th + math.pi / 2)
  local x1 = p[1] * ct + p[2] * st
  local y1 = -p[1] * st + p[2] * ct
  local sy = y1 * cos(PHI) + p[3] * sin(PHI)
  local near = -y1 * sin(PHI) + p[3] * cos(PHI)
  return m.vec(self.center[1] + x1 * self.scale, self.center[2] + sy * self.scale, 0), near
end

function Space:get_u()
  return { self.u[1]:get_value(), self.u[2]:get_value(), self.u[3]:get_value() }
end

local function arrow(self, from, to, color, opacity, width)
  local a, b = self:project(from), self:project(to)
  local d = b - a
  if d[1] * d[1] + d[2] * d[2] < 1e-4 then return nil end
  return m.Arrow(a, b, { buff = 0, color = color, stroke_width = width or 5, tip_length = 0.22, opacity = opacity })
end

local function label(self, tex, at, color, opacity)
  local t = m.Tex(tex, { color = color, font_size = 38 })
  t:move_to(self:project(at))
  t:set_opacity(opacity)
  return t
end

function Space:build()
  local g = m.VGroup()
  local s = {}
  for k, t in pairs(self.show) do s[k] = t:get_value() end
  local O = { 0, 0, 0 }
  local u = self:get_u()
  local P = Space.P
  local plen = sqrt(dot(P, P))
  local n = mul(P, 1 / plen)

  if s.grid > 0.01 then
    -- The video's renders: yellow axes with unit ticks, no floor grid.
    local axis_style = { color = m.YELLOW, stroke_width = 1.5, stroke_opacity = s.grid }
    for _, ax in ipairs({ { { -4, 0, 0 }, { 4, 0, 0 } }, { { 0, -4, 0 }, { 0, 4, 0 } }, { { 0, 0, -2.5 }, { 0, 0, 3.5 } } }) do
      g:add(m.Line(self:project(ax[1]), self:project(ax[2]), axis_style))
      local d = sub(ax[2], ax[1])
      local len = sqrt(dot(d, d))
      local dir = mul(d, 1 / len)
      local side = math.abs(dir[3]) > 0.5 and { 0.08, 0, 0 } or { 0, 0, 0.08 }
      for k = math.ceil(-len), math.floor(len) do
        local c = mul(dir, k)
        if k ~= 0 and dot(sub(c, ax[1]), dir) > 0 and dot(sub(ax[2], c), dir) > 0 then
          g:add(m.Line(self:project(sub(c, side)), self:project(add(c, side)), axis_style))
        end
      end
    end
  end
  if s.line > 0.01 then
    g:add(m.DashedLine(self:project(mul(n, -3)), self:project(mul(n, 4.2)), { color = m.WHITE, stroke_width = 2, stroke_opacity = s.line }))
  end
  if s.para > 0.01 then
    g:add(m.Polygon(self:project(O), self:project(V), self:project(add(V, W)), self:project(W), {
      color = m.BLUE, stroke_width = 2, stroke_opacity = s.para, fill_color = m.BLUE, fill_opacity = 0.45 * s.para,
    }))
  end
  if s.box > 0.01 then
    local det = dot(u, P)
    local color = det >= 0 and m.BLUE_C or m.RED_E
    local corners = {
      { O, V, add(V, W), W }, { u, add(u, V), add(add(u, V), W), add(u, W) },
      { O, V, add(u, V), u }, { W, add(V, W), add(add(u, V), W), add(u, W) },
      { O, W, add(u, W), u }, { V, add(V, W), add(add(u, V), W), add(u, V) },
    }
    local faces = {}
    for _, f in ipairs(corners) do
      local pts, near = {}, 0
      for i, c in ipairs(f) do
        local q, z = self:project(c)
        pts[i], near = q, near + z
      end
      faces[#faces + 1] = { pts = pts, near = near }
    end
    table.sort(faces, function(a, b) return a.near < b.near end)
    for _, f in ipairs(faces) do
      g:add(m.Polygon(f.pts[1], f.pts[2], f.pts[3], f.pts[4], {
        color = color, stroke_width = 1.5, stroke_opacity = s.box, fill_color = color, fill_opacity = 0.25 * s.box,
      }))
    end
  end
  local h = dot(u, n)
  local foot = sub(u, mul(n, h))
  if s.perp > 0.01 then
    g:add(m.DashedLine(self:project(foot), self:project(u), { color = m.GREEN, stroke_width = 3, stroke_opacity = s.perp }))
  end
  if s.proj > 0.01 then
    local q = mul(n, h)
    g:add(m.DashedLine(self:project(u), self:project(q), { color = m.WHITE, stroke_width = 2, stroke_opacity = s.proj }))
    g:add(m.Line(self:project(O), self:project(q), { color = m.GREEN, stroke_width = 7, stroke_opacity = s.proj }))
  end
  local vectors = {
    { 'v', V, C.V_COLOR, '\\vec{\\textbf{v}}' },
    { 'w', W, C.W_COLOR, '\\vec{\\textbf{w}}' },
    { 'p', P, C.P_COLOR, '\\vec{\\textbf{p}}' },
    { 'uvec', u, self.u_color, self.u_label },
  }
  for _, e in ipairs(vectors) do
    local a = s[e[1]]
    if a > 0.01 then
      local arr = arrow(self, O, e[2], e[3], a)
      if arr then g:add(arr) end
      local len = sqrt(dot(e[2], e[2]))
      if len > 0.2 then
        g:add(label(self, e[4], add(e[2], mul(e[2], 0.3 / len)), e[3], a))
      end
    end
  end
  return g
end

--- Animations moving trackers to `changes` (`u = { x, y, z }`, `theta`,
--- or layer = opacity) over `run_time`; the camera keeps turning.
function Space:anims(changes, run_time)
  local out = {}
  local rt = { run_time = run_time }
  for k, v in pairs(changes or {}) do
    if k == 'u' then
      for i = 1, 3 do out[#out + 1] = self.u[i]:animate(rt):set_value(v[i]) end
    elseif k ~= 'theta' then
      out[#out + 1] = self.show[k]:animate(rt):set_value(v)
    end
  end
  local th = changes and changes.theta or self.theta:get_value() + self.spin * run_time
  out[#out + 1] = self.theta:animate({ run_time = run_time, rate_func = m.linear }):set_value(th)
  return out
end

--- Plays `anims(changes, run_time)` (1 s) plus any `extra` animations.
function Space:play(changes, run_time, extra)
  local anims = self:anims(changes, run_time or 1)
  for _, a in ipairs(extra or {}) do anims[#anims + 1] = a end
  self.scene:play(unpack(anims))
end

--- Waits `t` seconds while the camera turns.
function Space:wait(t)
  self:play({}, t or 1)
end

return Space
