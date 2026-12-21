-- The video's 3D transformations (ThreeDTransformXToV, ThreeDOntoPlane,
-- ThreeDNullSpaceIsLine, ...: empty Scene classes in the source, rendered
-- separately) drawn into the chapter's 2D scene: a lattice of lines with
-- i-hat, j-hat and k-hat, seen from a slowly turning oblique camera, and a
-- 3x3 matrix that moves it. The matrix entries are value trackers, so the
-- drawing follows the timeline.
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (_2016/eola/chapter6.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local I = require('manim.shared').I
local C = require 'parts.common'

local space = {}
local Space = {}
Space.__index = Space

local sin, cos = math.sin, math.cos

-- The chapter's 3x3 matrices (rows): an invertible one (det 1), and ones
-- squishing space onto a plane (NameColumnSpace's columns (1, 1, 0),
-- (0, 1, 1), (-1, -2, -1)), a line (columns (1, 2, 3)/2 twice and 0) and a
-- point.
space.A = { { 2, 0, -1 }, { 1, 1, 0 }, { 0, 1, 1 } }
space.PLANE = { { 1, 0, -1 }, { 1, 1, -2 }, { 0, 1, -1 } }
space.LINE = { { 0.5, 0.5, 0 }, { 1, 1, 0 }, { 1.5, 1.5, 0 } }
space.POINT = { { 0, 0, 0 }, { 0, 0, 0 }, { 0, 0, 0 } }

--- A space view: `opts.phi` (70 degrees), `opts.theta` (-20 degrees, then
--- turning at `opts.rate` rad/s), `opts.scale` (1), `opts.center`,
--- `opts.n` (lattice half size, 2).
function space.new(scene, opts)
  opts = opts or {}
  local s = setmetatable({ scene = scene, vectors = {} }, Space)
  s.phi = opts.phi or 70 * m.DEGREES
  s.theta0 = opts.theta or -10 * m.DEGREES
  s.rate = opts.rate or 0.04
  s.t0 = scene.time
  s.scale = opts.scale or 1.35
  s.center = m.vec(unpack(opts.center or { 0, -0.6, 0 }))
  s.n = opts.n or 2
  s.box = opts.box ~= false
  s.entries = {}
  for i = 1, 9 do s.entries[i] = m.ValueTracker((i == 1 or i == 5 or i == 9) and 1 or 0) end
  s.lattice_opacity = m.ValueTracker(opts.lattice_opacity or 0.45)
  s.mob = m.always_redraw(function() return s:build() end)
  return s
end

--- The current matrix (rows), read at the drawing time.
function Space:matrix(now)
  local e = {}
  for i = 1, 9 do e[i] = now and self.entries[i]:get_value() or self.entries[i].value end
  return { { e[1], e[2], e[3] }, { e[4], e[5], e[6] }, { e[7], e[8], e[9] } }
end

local function apply(a, p)
  return { a[1][1] * p[1] + a[1][2] * p[2] + a[1][3] * p[3],
    a[2][1] * p[1] + a[2][2] * p[2] + a[2][3] * p[3],
    a[3][1] * p[1] + a[3][2] * p[2] + a[3][3] * p[3] }
end

local function mul(a, b)
  local out = {}
  for i = 1, 3 do
    out[i] = {}
    for j = 1, 3 do out[i][j] = a[i][1] * b[1][j] + a[i][2] * b[2][j] + a[i][3] * b[3][j] end
  end
  return out
end
space.mul = mul
space.apply = apply

--- 3D point to the screen for the camera at time `t`.
function Space:project(p, t)
  local theta = self.theta0 + self.rate * (t - self.t0)
  local ux, uy = cos(theta), sin(theta)
  local x = p[1] * ux + p[2] * uy
  local depth = -p[1] * uy + p[2] * ux
  local y = depth * cos(self.phi) + p[3] * sin(self.phi)
  return self.center + m.vec(x, y, 0) * self.scale
end

function Space:build()
  local t = I.drawing and I.drawing.time or self.scene.time
  local a = self:matrix(true)
  local g = m.VGroup()
  local n = self.n
  local op = self.lattice_opacity:get_value()
  local function P(p) return self:project(apply(a, p), t) end
  -- The video's 3D tool: a fixed grey wireframe box, yellow axes with
  -- tips, and grid lines through space coloured by where they sit.
  if self.box then
    local function Q(p) return self:project(p, t) end
    local R, H = n + 0.9, n + 0.4
    local box = { color = m.GREY_B, stroke_width = 1, stroke_opacity = 0.6 }
    for _, sx in ipairs({ -R, R }) do
      for _, sy in ipairs({ -1, 1 }) do
        g:add(m.Line(Q({ sx, sy * R, -H }), Q({ sx, sy * R, H }), box))
        g:add(m.Line(Q({ sx, -R, sy * H }), Q({ sx, R, sy * H }), box))
        g:add(m.Line(Q({ -R, sx, sy * H }), Q({ R, sx, sy * H }), box))
      end
    end
  end
  local function color_at(x, z)
    local u, w = (x + n) / (2 * n), (z + n) / (2 * n)
    return m.interpolate_color(m.interpolate_color(m.YELLOW, m.PINK, u), m.interpolate_color(m.GREEN, m.BLUE, u), w)
  end
  if op > 0.01 then
    for u = -n, n do
      for w = -n, n do
        local function st(x, z) return { color = color_at(x, z), stroke_width = 1.5, stroke_opacity = op } end
        if not (u == 0 and w == 0) then
          g:add(m.Line(P({ -n, u, w }), P({ n, u, w }), st(0, w)))
          g:add(m.Line(P({ u, -n, w }), P({ u, n, w }), st(u, w)))
          g:add(m.Line(P({ u, w, -n }), P({ u, w, n }), st(u, 0)))
        end
      end
    end
  end
  local reach = n + 0.6
  for k = 1, 3 do
    local e = { 0, 0, 0 }
    e[k] = reach
    local ne = { -e[1], -e[2], -e[3] }
    g:add(m.Line(P(ne), P(e), { color = m.YELLOW, stroke_width = 2, stroke_opacity = math.min(1, op * 2) }))
    local d = P(e) - P({ 0, 0, 0 })
    if d[1] * d[1] + d[2] * d[2] > 1e-4 then
      g:add(m.Arrow(P({ e[1] * 0.9, e[2] * 0.9, e[3] * 0.9 }), P(e), { buff = 0, color = m.YELLOW,
        stroke_width = 2, tip_length = 0.18 }))
    end
  end
  for _, shape in ipairs(self.shapes or {}) do
    local pts = {}
    for k, q in ipairs(shape.pts) do pts[k] = P(q) end
    if #pts == 2 then
      g:add(m.Line(pts[1], pts[2], { color = shape.color, stroke_width = shape.stroke_width or 4 }))
    else
      pts[#pts + 1] = { color = shape.color, stroke_width = 1, fill_color = shape.color,
        fill_opacity = shape.opacity or 0.7 }
      g:add(m.Polygon(unpack(pts)))
    end
  end
  local o = self:project({ 0, 0, 0 }, t)
  for _, v in ipairs(self.vectors) do
    local alpha = v.opacity:get_value()
    if alpha > 0.01 then
      local tip = v.fixed and self:project(v.coords, t) or P(v.coords)
      local arrow = m.Arrow(o, tip, { buff = 0, color = v.color, stroke_width = v.stroke_width or 5 })
      arrow:set_opacity(alpha)
      g:add(arrow)
    end
  end
  return g
end

--- Adds a segment (two points) or a filled polygon (more), in input
--- coordinates, moved with space: the video's pink null-space line/plane.
function Space:add_shape(pts, opts)
  opts = opts or {}
  self.shapes = self.shapes or {}
  self.shapes[#self.shapes + 1] = { pts = pts, color = opts.color or m.PINK, opacity = opts.opacity,
    stroke_width = opts.stroke_width }
end

--- Adds a vector (in input coordinates; `fixed` ones do not move) and
--- returns its record; `opacity` 0 keeps it hidden until `show`.
function Space:add_vector(coords, opts)
  opts = opts or {}
  local v = { coords = coords, color = opts.color or m.YELLOW, fixed = opts.fixed,
    opacity = m.ValueTracker(opts.opacity or 1), stroke_width = opts.stroke_width }
  self.vectors[#self.vectors + 1] = v
  return v
end

--- i-hat, j-hat and k-hat.
function Space:add_basis()
  self.i_hat = self:add_vector({ 1, 0, 0 }, { color = C.X })
  self.j_hat = self:add_vector({ 0, 1, 0 }, { color = C.Y })
  self.k_hat = self:add_vector({ 0, 0, 1 }, { color = C.Z })
  return self
end

--- An animation fading vector record `v` to `opacity`.
function Space:fade_to(v, opacity, opts)
  return m.ChangeValue(v.opacity, opacity, opts)
end

--- Animations moving the matrix to `target` (rows).
function Space:to_matrix_anims(target, opts)
  local anims = {}
  for i = 1, 3 do
    for j = 1, 3 do
      anims[#anims + 1] = m.ChangeValue(self.entries[(i - 1) * 3 + j], target[i][j], opts)
    end
  end
  return anims
end

--- Plays `matrix` applied after the current one (3 s), with `added_anims`.
function Space:apply_matrix(matrix, opts)
  opts = opts or {}
  local anims = self:to_matrix_anims(mul(matrix, self:matrix()))
  for _, a in ipairs(opts.added_anims or {}) do anims[#anims + 1] = a end
  anims[#anims + 1] = { run_time = opts.run_time or 3 }
  self.scene:play(unpack(anims))
  return self
end

--- Plays the matrix back to the identity.
function Space:reset(opts)
  opts = opts or {}
  local anims = self:to_matrix_anims({ { 1, 0, 0 }, { 0, 1, 0 }, { 0, 0, 1 } })
  for _, a in ipairs(opts.added_anims or {}) do anims[#anims + 1] = a end
  anims[#anims + 1] = { run_time = opts.run_time or 3 }
  self.scene:play(unpack(anims))
  return self
end

--- 3x3 inverse.
function space.inverse(a)
  local det = a[1][1] * (a[2][2] * a[3][3] - a[2][3] * a[3][2])
    - a[1][2] * (a[2][1] * a[3][3] - a[2][3] * a[3][1])
    + a[1][3] * (a[2][1] * a[3][2] - a[2][2] * a[3][1])
  local function c(i, j)
    local r, s = {}, {}
    for k = 1, 3 do if k ~= i then r[#r + 1] = k end end
    for k = 1, 3 do if k ~= j then s[#s + 1] = k end end
    local minor = a[r[1]][s[1]] * a[r[2]][s[2]] - a[r[1]][s[2]] * a[r[2]][s[1]]
    return ((i + j) % 2 == 0 and 1 or -1) * minor
  end
  local inv = {}
  for i = 1, 3 do
    inv[i] = {}
    for j = 1, 3 do inv[i][j] = c(j, i) / det end
  end
  return inv
end

--- A titled HUD card on a backing in the top left (the video's overlays on
--- its 3D footage).
function space.caption(...)
  -- The video shows these 3D shots without captions ("Onto a plane", ...
  -- are not in chapter6.py), so the card is empty.
  local _ = { ... }
  return m.VGroup()
end

local RANK_COLORS = { [0] = m.GREY, m.GREEN, m.RED, m.BLUE }

--- RankNumber: "Rank n" in the top left, the number in its colour.
function space.rank_card(n)
  local words = m.TexText('Rank', tostring(n), { arg_separator = ' ' })
  words[2]:set_color(RANK_COLORS[n])
  -- RankNumber composited large over the 3D footage (measured on the video).
  words:scale(1.75)
  words:to_corner(m.UL)
  words:add_background_rectangle()
  return words
end

--- A 3D shot with a "Rank n" card: the lattice under `matrix`, then a hold.
function space.rank_shot(scene, matrix, n, hold)
  scene:clear()
  local view = space.new(scene)
  view:add_basis()
  scene:add(view.mob, space.rank_card(n))
  view:apply_matrix(matrix, { run_time = 2 })
  scene:wait(hold or 4)
end

return space
