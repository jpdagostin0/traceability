-- The video's 3D shots (ThreeDDotVectorWithKHat, InputParallelepiped*,
-- ParallelepipedFor*Coordinate, TransformParallelepiped*: empty
-- ExternallyAnimatedScene classes in the source, rendered elsewhere).
-- Drawn in the 2D scene by projecting a 3D camera view by hand: the grid
-- of the xy plane, the axes, i-hat, j-hat, k-hat, the mystery input vector
-- and the parallelepipeds it spans with two basis vectors, all moved by a
-- 3x3 matrix while the view turns.
--
-- Adapted from 3Blue1Brown's "Cramer's rule, explained geometrically"
-- (_2018/cramer.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local cos, sin = math.cos, math.sin
local View = {}
View.__index = View

local IDENTITY = { { 1, 0, 0 }, { 0, 1, 0 }, { 0, 0, 1 } }
--- The mystery input vector (x, y, z) of the 3D shots.
View.V = { 1.2, 1.6, 2 }

local function apply(mat, p)
  return {
    mat[1][1] * p[1] + mat[1][2] * p[2] + mat[1][3] * p[3],
    mat[2][1] * p[1] + mat[2][2] * p[2] + mat[2][3] * p[3],
    mat[3][1] * p[1] + mat[3][2] * p[2] + mat[3][3] * p[3],
  }
end

--- A 3D view in the scene. Trackers (ValueTrackers, so the picture follows
--- the timeline): `theta` (turn about z; -90 degrees looks along +y),
--- `phi` (from the z axis), `entries` (the 3x3 matrix applied to space),
--- and opacities `grid`, `axes`, `basis`, `vector`, `proj` (v's drop onto
--- the z axis), `pp[k]` (the parallelepiped of v and the basis vectors
--- other than the k-th). `opts.center`, `opts.scale` place it on screen.
function View.new(scene, opts)
  opts = opts or {}
  local entries = {}
  for i = 1, 3 do
    entries[i] = {}
    for j = 1, 3 do entries[i][j] = m.ValueTracker(IDENTITY[i][j]) end
  end
  local self = setmetatable({
    scene = scene, entries = entries,
    theta = m.ValueTracker(opts.theta or -60 * m.DEGREES),
    phi = m.ValueTracker(opts.phi or 70 * m.DEGREES),
    grid = m.ValueTracker(opts.grid or 0),
    axes = m.ValueTracker(opts.axes or 1),
    basis = m.ValueTracker(opts.basis or 1),
    vector = m.ValueTracker(opts.vector or 1),
    proj = m.ValueTracker(0),
    pp = { m.ValueTracker(0), m.ValueTracker(0), m.ValueTracker(0) },
    center = m.vec(unpack(opts.center or { 0, -0.6, 0 })),
    scale = opts.scale or 1.3,
  }, View)
  self.mob = m.always_redraw(function() return self:build() end)
  scene:add(self.mob)
  return self
end

--- A screen point for `p` and its nearness to the viewer.
function View:project(p, theta, phi)
  local ct, st = cos(theta + math.pi / 2), sin(theta + math.pi / 2)
  local x1 = p[1] * ct + p[2] * st
  local y1 = -p[1] * st + p[2] * ct
  local sy = y1 * cos(phi) + p[3] * sin(phi)
  local near = -y1 * sin(phi) + p[3] * cos(phi)
  return m.vec(self.center[1] + x1 * self.scale, self.center[2] + sy * self.scale, 0), near
end

local function parallelepiped_faces(a, b, c)
  local o = { 0, 0, 0 }
  local function add(...)
    local s = { 0, 0, 0 }
    for _, v in ipairs({ ... }) do for d = 1, 3 do s[d] = s[d] + v[d] end end
    return s
  end
  return {
    { o, a, add(a, b), b }, { c, add(a, c), add(a, b, c), add(b, c) },
    { o, a, add(a, c), c }, { b, add(a, b), add(a, b, c), add(b, c) },
    { o, b, add(b, c), c }, { a, add(a, b), add(a, b, c), add(a, c) },
  }
end

-- The video's renders: a translucent grey parallelepiped, yellow axes.
local PP_COLORS = { m.GREY_B, m.GREY_B, m.GREY_B }

function View:build()
  local mat = {}
  for i = 1, 3 do
    mat[i] = {}
    for j = 1, 3 do mat[i][j] = self.entries[i][j]:get_value() end
  end
  local theta, phi = self.theta:get_value(), self.phi:get_value()
  local function P(p) return (self:project(apply(mat, p), theta, phi)) end
  local g = m.VGroup()
  local grid = self.grid:get_value()
  if grid > 0.01 then
    for k = -4, 4 do
      g:add(m.Line(P({ k, -4, 0 }), P({ k, 4, 0 }), { color = m.BLUE_D, stroke_width = 1.5, stroke_opacity = grid }))
      g:add(m.Line(P({ -4, k, 0 }), P({ 4, k, 0 }), { color = m.BLUE_D, stroke_width = 1.5, stroke_opacity = grid }))
    end
  end
  local axes = self.axes:get_value()
  if axes > 0.01 then
    for d = 1, 3 do
      local a, b = { 0, 0, 0 }, { 0, 0, 0 }
      a[d], b[d] = -3, 3
      -- Axes stay put (the frame of reference), only space moves.
      g:add(m.Line((self:project(a, theta, phi)), (self:project(b, theta, phi)),
        { color = m.YELLOW, stroke_width = 2, stroke_opacity = axes }))
      for t = -3, 3 do
        if t ~= 0 then
          local c, e = { 0, 0, 0 }, { 0, 0, 0 }
          c[d] = t
          e[d % 3 + 1] = 0.08
          g:add(m.Line((self:project({ c[1] - e[1], c[2] - e[2], c[3] - e[3] }, theta, phi)),
            (self:project({ c[1] + e[1], c[2] + e[2], c[3] + e[3] }, theta, phi)),
            { color = m.YELLOW, stroke_width = 2, stroke_opacity = axes }))
        end
      end
    end
  end
  local basis = { { 1, 0, 0 }, { 0, 1, 0 }, { 0, 0, 1 } }
  local V = View.V
  local faces = {}
  for k = 1, 3 do
    local shown = self.pp[k]:get_value()
    if shown > 0.01 then
      local edges = { basis[1], basis[2], basis[3] }
      edges[k] = V
      for _, face in ipairs(parallelepiped_faces(edges[1], edges[2], edges[3])) do
        local pts, near = {}, 0
        for _, v in ipairs(face) do
          local s, n = self:project(apply(mat, v), theta, phi)
          pts[#pts + 1] = s
          near = near + n
        end
        faces[#faces + 1] = { pts = pts, near = near, color = PP_COLORS[k], shown = shown }
      end
    end
  end
  table.sort(faces, function(a, b) return a.near < b.near end)
  for _, f in ipairs(faces) do
    g:add(m.Polygon(f.pts[1], f.pts[2], f.pts[3], f.pts[4], {
      color = f.color, stroke_width = 1.5, stroke_opacity = f.shown,
      fill_color = f.color, fill_opacity = 0.35 * f.shown,
    }))
  end
  local colors = { C.X_COLOR, C.Y_COLOR, C.Z_COLOR }
  local labels = { '\\hat{\\imath}', '\\hat{\\jmath}', '\\hat{k}' }
  local b = self.basis:get_value()
  local origin = P({ 0, 0, 0 })
  local function arrow(tip, color, opacity)
    local to = P(tip)
    local d = to - origin
    if d[1] * d[1] + d[2] * d[2] > 1e-4 then
      g:add(m.Arrow(origin, to, { buff = 0, color = color, stroke_width = 5, tip_length = 0.22, opacity = opacity }))
    end
  end
  if b > 0.01 then
    for i = 1, 3 do
      arrow(basis[i], colors[i], b)
      local tip = apply(mat, basis[i])
      local at = self:project({ tip[1] * 1.25, tip[2] * 1.25, tip[3] * 1.25 + 0.05 }, theta, phi)
      local label = m.Tex(labels[i], { color = colors[i], font_size = 40 }):move_to(at)
      label:set_opacity(b)
      g:add(label)
    end
  end
  local proj = self.proj:get_value()
  if proj > 0.01 then
    g:add(m.DashedLine(P(V), P({ 0, 0, V[3] }), { color = m.WHITE, stroke_width = 2, stroke_opacity = proj }))
    g:add(m.Line(origin, P({ 0, 0, V[3] }), { color = C.Z_COLOR, stroke_width = 7, stroke_opacity = proj }))
  end
  local vo = self.vector:get_value()
  if vo > 0.01 then
    arrow(V, C.INPUT_COLOR, vo)
    local tip = apply(mat, V)
    local label = m.Tex('(x, y, z)', { color = C.INPUT_COLOR, font_size = 36 })
    label:move_to(self:project({ tip[1], tip[2], tip[3] + 0.4 }, theta, phi))
    label:set_opacity(vo)
    g:add(label)
  end
  return g
end

--- Turns the view by `rate` radians per second for `run_time` seconds
--- (manim's ambient rotation), with `...` animations alongside.
function View:turn(run_time, ...)
  self.scene:play(m.ChangeValue(self.theta, self.theta:get_value() + 0.1 * run_time,
    { run_time = run_time, rate_func = m.linear }), ...)
end

--- `ChangeValue` of one of the view's trackers.
function View:set(tracker, value, opts)
  return m.ChangeValue(tracker, value, opts)
end

--- Animations applying `matrix` (3x3, rows first) on top of what is
--- applied now, over `run_time`.
function View:transform_anims(matrix, run_time)
  local now = {}
  for i = 1, 3 do
    now[i] = {}
    for j = 1, 3 do now[i][j] = self.entries[i][j]:get_value() end
  end
  local anims = {}
  for i = 1, 3 do
    for j = 1, 3 do
      local goal = 0
      for k = 1, 3 do goal = goal + matrix[i][k] * now[k][j] end
      if math.abs(goal - now[i][j]) > 1e-12 then
        anims[#anims + 1] = m.ChangeValue(self.entries[i][j], goal, { run_time = run_time or 3 })
        self.entries[i][j]:set_value(now[i][j])
      end
    end
  end
  return anims
end

return View
