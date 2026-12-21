-- The 3D transformations of the video (Transforming3DCube,
-- Degenerate3DTransformation, OrientationReversing3DTransformation are empty
-- classes in the source: the video shows footage rendered elsewhere). Drawn
-- here in the 2D scene by projecting manim's 3D camera view by hand: the
-- grid of the xy plane, the unit cube on i-hat, j-hat and k-hat, and the
-- three basis vectors, all moved by a 3x3 matrix while the view turns.
--
-- Adapted from 3Blue1Brown's "The determinant" (_2016/eola/chapter5.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local cos, sin = math.cos, math.sin
local Cube = {}
Cube.__index = Cube

local PHI = 70 * m.DEGREES
local SCALE, CENTER = 1.35, m.vec(0, -0.9, 0)
local IDENTITY = { { 1, 0, 0 }, { 0, 1, 0 }, { 0, 0, 1 } }

--- A screen point for manim point `p` seen from angles `theta` (about z;
--- -90 degrees looks along +y) and PHI (from the z axis), with its nearness
--- to the viewer.
local function project(p, theta)
  local ct, st = cos(theta + math.pi / 2), sin(theta + math.pi / 2)
  local x1 = p[1] * ct + p[2] * st
  local y1 = -p[1] * st + p[2] * ct
  local sy = y1 * cos(PHI) + p[3] * sin(PHI)
  local near = -y1 * sin(PHI) + p[3] * cos(PHI)
  return m.vec(CENTER[1] + x1 * SCALE, CENTER[2] + sy * SCALE, 0), near
end

local function apply(mat, p)
  return {
    mat[1][1] * p[1] + mat[1][2] * p[2] + mat[1][3] * p[3],
    mat[2][1] * p[1] + mat[2][2] * p[2] + mat[2][3] * p[3],
    mat[3][1] * p[1] + mat[3][2] * p[2] + mat[3][3] * p[3],
  }
end

local FACES = {
  { { 0, 0, 0 }, { 1, 0, 0 }, { 1, 1, 0 }, { 0, 1, 0 } },
  { { 0, 0, 1 }, { 1, 0, 1 }, { 1, 1, 1 }, { 0, 1, 1 } },
  { { 0, 0, 0 }, { 1, 0, 0 }, { 1, 0, 1 }, { 0, 0, 1 } },
  { { 0, 1, 0 }, { 1, 1, 0 }, { 1, 1, 1 }, { 0, 1, 1 } },
  { { 0, 0, 0 }, { 0, 1, 0 }, { 0, 1, 1 }, { 0, 0, 1 } },
  { { 1, 0, 0 }, { 1, 1, 0 }, { 1, 1, 1 }, { 1, 0, 1 } },
}

--- A 3D view in the scene (cleared first): trackers `entries` (the 3x3
--- matrix applied to space now), `theta` (the view's turn) and `shown` (the
--- cube's opacity). Returns the view; `transform`, `turn` and `show_cube`
--- play.
function Cube.new(scene, opts)
  opts = opts or {}
  scene:clear()
  local entries = {}
  for i = 1, 3 do
    entries[i] = {}
    for j = 1, 3 do entries[i][j] = m.ValueTracker(IDENTITY[i][j]) end
  end
  local self = setmetatable({
    scene = scene, entries = entries,
    theta = m.ValueTracker(opts.theta or -10 * m.DEGREES),
    shown = m.ValueTracker(opts.shown or 0),
  }, Cube)
  self.mob = m.always_redraw(function() return self:build() end)
  scene:add(self.mob)
  return self
end

function Cube:build()
  local mat = {}
  for i = 1, 3 do
    mat[i] = {}
    for j = 1, 3 do mat[i][j] = self.entries[i][j]:get_value() end
  end
  local theta = self.theta:get_value()
  local function P(p) return (project(apply(mat, p), theta)) end
  local g = m.VGroup()
  -- The video's 3D tool: a fixed grey wireframe box, yellow axes with
  -- tips, and a lattice of grid lines through space coloured by position.
  local function Q(p) return (project(p, theta)) end
  local R, H = 3.0, 2.2
  local box = { color = m.GREY_B, stroke_width = 1, stroke_opacity = 0.6 }
  for _, sx in ipairs({ -R, R }) do
    for _, sy in ipairs({ -1, 1 }) do
      g:add(m.Line(Q({ sx, sy * R, -H }), Q({ sx, sy * R, H }), box))
      g:add(m.Line(Q({ sx, -R, sy * H }), Q({ sx, R, sy * H }), box))
      g:add(m.Line(Q({ -R, sx, sy * H }), Q({ R, sx, sy * H }), box))
    end
  end
  local n = 2
  local function color_at(x, z)
    local u, w = (x + n) / (2 * n), (z + n) / (2 * n)
    return m.interpolate_color(m.interpolate_color(m.YELLOW, m.PINK, u), m.interpolate_color(m.GREEN, m.BLUE, u), w)
  end
  local lattice_opacity = self.lattice and self.lattice:get_value() or 0.45
  if lattice_opacity > 0.01 then
    for a = -n, n do
      for b = -n, n do
        local st = function(x, z) return { color = color_at(x, z), stroke_width = 1.2, stroke_opacity = lattice_opacity } end
        g:add(m.Line(P({ -n, a, b }), P({ n, a, b }), st(0, b)))
        g:add(m.Line(P({ a, -n, b }), P({ a, n, b }), st(a, b)))
        g:add(m.Line(P({ a, b, -n }), P({ a, b, n }), st(a, 0)))
      end
    end
  end
  for k = 1, 3 do
    local e = { 0, 0, 0 }
    e[k] = 2.8
    local ne = { -e[1], -e[2], -e[3] }
    g:add(m.Line(P(ne), P(e), { color = m.YELLOW, stroke_width = 2 }))
    local d = P(e) - P({ 0, 0, 0 })
    if d[1] * d[1] + d[2] * d[2] > 1e-4 then
      g:add(m.Arrow(P({ e[1] * 0.9, e[2] * 0.9, e[3] * 0.9 }), P(e), { buff = 0, color = m.YELLOW, stroke_width = 2, tip_length = 0.18 }))
    end
  end
  local shown = self.shown:get_value()
  if shown > 0.01 then
    local faces = {}
    for _, face in ipairs(FACES) do
      local pts, near = {}, 0
      for _, v in ipairs(face) do
        local q = apply(mat, v)
        local s, n = project(q, theta)
        pts[#pts + 1] = s
        near = near + n
      end
      faces[#faces + 1] = { pts = pts, near = near }
    end
    table.sort(faces, function(a, b) return a.near < b.near end)
    for _, f in ipairs(faces) do
      g:add(m.Polygon(f.pts[1], f.pts[2], f.pts[3], f.pts[4], {
        color = m.GREY_A, stroke_width = 1.5, stroke_opacity = shown,
        fill_color = m.GREY_B, fill_opacity = 0.55 * shown,
      }))
    end
  end
  local basis = { { 1, 0, 0 }, { 0, 1, 0 }, { 0, 0, 1 } }
  local colors = { m.X_COLOR, m.Y_COLOR, m.Z_COLOR }
  local labels = { '\\hat{\\imath}', '\\hat{\\jmath}', '\\hat{k}' }
  for i = 1, 3 do
    local tip = apply(mat, basis[i])
    local from, to = P({ 0, 0, 0 }), (project(tip, theta))
    local d = to - from
    if d[1] * d[1] + d[2] * d[2] > 1e-6 then
      g:add(m.Arrow(from, to, { buff = 0, color = colors[i], stroke_width = 5, tip_length = 0.22 }))
    end
    local at = project({ tip[1] * 1.25, tip[2] * 1.25, tip[3] * 1.25 + 0.05 }, theta)
    g:add(m.Tex(labels[i], { color = colors[i], font_size = 40 }):move_to(at))
  end
  return g
end

--- Turns the view on for `run_time` seconds (manim's ambient rotation).
function Cube:turn(run_time, ...)
  local rate = 0.08
  self.scene:play(m.ChangeValue(self.theta, self.theta:get_value() + rate * run_time,
    { run_time = run_time, rate_func = m.linear }), ...)
end

--- Fades the cube in while the view turns.
function Cube:show_cube(run_time)
  self:turn(run_time or 1.5, m.ChangeValue(self.shown, 1, { run_time = run_time or 1.5 }))
end

--- Applies `matrix` (3x3, rows first) to space over `run_time` (3) while the
--- view keeps turning: every point moves in a straight line.
function Cube:transform(matrix, run_time)
  run_time = run_time or 3
  local anims = {}
  self._snapshot = {}
  for i = 1, 3 do
    self._snapshot[i] = {}
    for j = 1, 3 do self._snapshot[i][j] = self.entries[i][j]:get_value() end
  end
  for i = 1, 3 do
    for j = 1, 3 do
      local tracker = self.entries[i][j]
      local now = self._snapshot[i][j]
      local goal = 0
      for k = 1, 3 do goal = goal + matrix[i][k] * self:_entry(k, j) end
      if math.abs(goal - now) > 1e-12 then
        anims[#anims + 1] = m.ChangeValue(tracker, goal, { run_time = run_time, rate_func = m.smooth })
      end
    end
  end
  self._snapshot = nil
  self:turn(run_time, unpack(anims))
end

--- Resets space to where it started (no animation).
function Cube:reset()
  for i = 1, 3 do
    for j = 1, 3 do self.entries[i][j]:set_value(IDENTITY[i][j]) end
  end
end

function Cube:_entry(i, j)
  if not self._snapshot then return self.entries[i][j]:get_value() end
  return self._snapshot[i][j]
end

return Cube
