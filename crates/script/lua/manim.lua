-- manim-lite: a port of the manim animation library to Traceability.
--
-- MIT License. Modelled on manim by 3Blue1Brown (https://github.com/3b1b/manim,
-- MIT, Copyright (c) 2020-2024 3Blue1Brown LLC) and its community edition; the
-- names, colours, rate functions and defaults follow manimgl. This is a
-- reimplementation, not a copy: mobjects are polylines drawn with Pass
-- primitives, and a scene is a timeline evaluated at any time t.
--
-- A scene is described once (at chunk level) with add / play / wait. Every
-- play records the animation and snapshots what changed, so drawing at time t
-- looks up states instead of replaying anything: frames can be evaluated in
-- any order, as the playground requires.

local M = {}

local sqrt, sin, cos, atan2, floor, abs, min, max =
  math.sqrt, math.sin, math.cos, math.atan2, math.floor, math.abs, math.min, math.max
local PI, TAU = math.pi, 2 * math.pi
local unpack = unpack or table.unpack

-- Vectors -----------------------------------------------------------------

local Vec = {}
Vec.__index = Vec

--- A 3-vector supporting + - * / and unary minus.
local function vec(x, y, z)
  return setmetatable({ x or 0, y or 0, z or 0 }, Vec)
end
M.vec = vec

local function tovec(v)
  if type(v) == 'number' then return vec(v, v, v) end
  return vec(v[1], v[2], v[3])
end
M.tovec = tovec

Vec.__add = function(a, b) a, b = tovec(a), tovec(b) return vec(a[1] + b[1], a[2] + b[2], a[3] + b[3]) end
Vec.__sub = function(a, b) a, b = tovec(a), tovec(b) return vec(a[1] - b[1], a[2] - b[2], a[3] - b[3]) end
Vec.__mul = function(a, b)
  if type(a) == 'number' then a, b = b, a end
  if type(b) == 'number' then return vec(a[1] * b, a[2] * b, a[3] * b) end
  return vec(a[1] * b[1], a[2] * b[2], a[3] * b[3])
end
Vec.__div = function(a, s) return vec(a[1] / s, a[2] / s, a[3] / s) end
Vec.__unm = function(a) return vec(-a[1], -a[2], -a[3]) end
Vec.__eq = function(a, b) return a[1] == b[1] and a[2] == b[2] and a[3] == b[3] end
Vec.__tostring = function(a) return string.format('(%g, %g, %g)', a[1], a[2], a[3]) end

local function dot(a, b) return a[1] * b[1] + a[2] * b[2] + (a[3] or 0) * (b[3] or 0) end
local function cross(a, b)
  return vec(a[2] * b[3] - a[3] * b[2], a[3] * b[1] - a[1] * b[3], a[1] * b[2] - a[2] * b[1])
end
local function norm(a) return sqrt(dot(a, a)) end
local function normalize(a)
  local n = norm(a)
  if n == 0 then return vec(0, 0, 0) end
  return vec(a[1] / n, a[2] / n, (a[3] or 0) / n)
end
M.dot, M.cross, M.norm, M.normalize = dot, cross, norm, normalize

M.ORIGIN = vec(0, 0, 0)
M.UP, M.DOWN = vec(0, 1, 0), vec(0, -1, 0)
M.RIGHT, M.LEFT = vec(1, 0, 0), vec(-1, 0, 0)
M.OUT, M.IN = vec(0, 0, 1), vec(0, 0, -1)
M.UL, M.UR, M.DL, M.DR = M.UP + M.LEFT, M.UP + M.RIGHT, M.DOWN + M.LEFT, M.DOWN + M.RIGHT
M.X_AXIS, M.Y_AXIS, M.Z_AXIS = M.RIGHT, M.UP, M.OUT

M.FRAME_HEIGHT = 8
M.FRAME_WIDTH = 8 * 16 / 9
M.FRAME_X_RADIUS, M.FRAME_Y_RADIUS = M.FRAME_WIDTH / 2, M.FRAME_HEIGHT / 2
M.SMALL_BUFF, M.MED_SMALL_BUFF, M.MED_LARGE_BUFF, M.LARGE_BUFF = 0.1, 0.25, 0.5, 1
M.DEFAULT_MOBJECT_TO_EDGE_BUFF, M.DEFAULT_MOBJECT_TO_MOBJECT_BUFF = 0.5, 0.25
M.DEFAULT_STROKE_WIDTH = 4
M.DEGREES = PI / 180
M.PI, M.TAU = PI, TAU

--- World units per unit of manim's stroke width.
local STROKE_UNIT = 0.01
--- World units per em per point of font size: font size 48 is 2/3 of a unit.
local FONT_UNIT = 1 / 72

-- Colours -----------------------------------------------------------------

local colors = {
  BLUE_E = 0x1C758A, BLUE_D = 0x29ABCA, BLUE_C = 0x58C4DD, BLUE_B = 0x9CDCEB, BLUE_A = 0xC7E9F1,
  TEAL_E = 0x49A88F, TEAL_D = 0x55C1A7, TEAL_C = 0x5CD0B3, TEAL_B = 0x76DDC0, TEAL_A = 0xACEAD7,
  GREEN_E = 0x699C52, GREEN_D = 0x77B05D, GREEN_C = 0x83C167, GREEN_B = 0xA6CF8C, GREEN_A = 0xC9E2AE,
  YELLOW_E = 0xE8C11C, YELLOW_D = 0xF4D345, YELLOW_C = 0xFFFF00, YELLOW_B = 0xFFEA94, YELLOW_A = 0xFFF1B6,
  GOLD_E = 0xC78D46, GOLD_D = 0xE1A158, GOLD_C = 0xF0AC5F, GOLD_B = 0xF9B775, GOLD_A = 0xF7C797,
  RED_E = 0xCF5044, RED_D = 0xE65A4C, RED_C = 0xFC6255, RED_B = 0xFF8080, RED_A = 0xF7A1A3,
  MAROON_E = 0x94424F, MAROON_D = 0xA24D61, MAROON_C = 0xC55F73, MAROON_B = 0xEC92AB, MAROON_A = 0xECABC1,
  PURPLE_E = 0x644172, PURPLE_D = 0x715582, PURPLE_C = 0x9A72AC, PURPLE_B = 0xB189C6, PURPLE_A = 0xCAA3E8,
  GREY_E = 0x222222, GREY_D = 0x444444, GREY_C = 0x888888, GREY_B = 0xBBBBBB, GREY_A = 0xDDDDDD,
  WHITE = 0xFFFFFF, BLACK = 0x000000, GREY_BROWN = 0x736357, DARK_BROWN = 0x8B4513,
  LIGHT_BROWN = 0xCD853F, PINK = 0xD147BD, LIGHT_PINK = 0xDC75CD, GREEN_SCREEN = 0x00FF00,
  ORANGE = 0xFF862F, PURE_RED = 0xFF0000, PURE_GREEN = 0x00FF00, PURE_BLUE = 0x0000FF,
}
for _, hue in ipairs({ 'BLUE', 'TEAL', 'GREEN', 'YELLOW', 'GOLD', 'RED', 'MAROON', 'PURPLE', 'GREY' }) do
  colors[hue] = colors[hue .. '_C']
end
for name, value in pairs(colors) do
  M[name] = value
  if name:find('GREY') then M[name:gsub('GREY', 'GRAY')] = value end
end

--- `{ r, g, b }` in 0..1 from 0xRRGGBB, '#rrggbb' or an `{ r, g, b }` table.
local function rgb(c)
  if type(c) == 'table' then return { c[1], c[2], c[3] } end
  if type(c) == 'string' then c = tonumber(c:gsub('^#', ''), 16) or 0xFFFFFF end
  c = c or 0xFFFFFF
  return { floor(c / 65536) % 256 / 255, floor(c / 256) % 256 / 255, c % 256 / 255 }
end
M.rgb = rgb

local function to_hex(c)
  local function byte(v) return floor(max(0, min(1, v)) * 255 + 0.5) end
  return byte(c[1]) * 65536 + byte(c[2]) * 256 + byte(c[3])
end

--- The colour a fraction `alpha` of the way from `a` to `b`, as 0xRRGGBB.
function M.interpolate_color(a, b, alpha)
  a, b = rgb(a), rgb(b)
  return to_hex({ a[1] + (b[1] - a[1]) * alpha, a[2] + (b[2] - a[2]) * alpha, a[3] + (b[3] - a[3]) * alpha })
end

--- `n` colours evenly spread along the gradient through `list`.
function M.color_gradient(list, n)
  local out = {}
  if n == 1 then return { list[1] } end
  for i = 0, n - 1 do
    local s = i / (n - 1) * (#list - 1)
    local k = min(floor(s), #list - 2)
    out[#out + 1] = M.interpolate_color(list[k + 1], list[k + 2], s - k)
  end
  return out
end

local function lerp_rgb(a, b, t)
  return { a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t, a[3] + (b[3] - a[3]) * t }
end

-- Rate functions (manimgl's) ------------------------------------------------

local function smooth(t)
  local s = 1 - t
  return t * t * t * (10 * s * s + 5 * s * t + t * t)
end
M.smooth = smooth
function M.linear(t) return t end
function M.rush_into(t) return 2 * smooth(0.5 * t) end
function M.rush_from(t) return 2 * smooth(0.5 * (t + 1)) - 1 end
function M.slow_into(t) return sqrt(1 - (1 - t) * (1 - t)) end
function M.double_smooth(t)
  if t < 0.5 then return 0.5 * smooth(2 * t) end
  return 0.5 * (1 + smooth(2 * t - 1))
end
function M.there_and_back(t)
  return smooth(t < 0.5 and 2 * t or 2 * (1 - t))
end
function M.there_and_back_with_pause(t, pause_ratio)
  pause_ratio = pause_ratio or 1 / 3
  local a = 2 / (1 - pause_ratio)
  if t < 0.5 - pause_ratio / 2 then return smooth(a * t) end
  if t < 0.5 + pause_ratio / 2 then return 1 end
  return smooth(a - a * t)
end
function M.wiggle(t, wiggles) return M.there_and_back(t) * sin((wiggles or 2) * PI * t) end
--- `f` squeezed into `[a, b]` of the animation, holding its ends outside.
function M.squish_rate_func(f, a, b)
  a, b = a or 0.4, b or 0.6
  return function(t)
    if a == b then return t < a and f(0) or f(1) end
    return f(min(1, max(0, (t - a) / (b - a))))
  end
end
function M.lingering(t) return M.squish_rate_func(M.linear, 0, 0.8)(t) end
function M.exponential_decay(t, half_life)
  return 1 - math.exp(-t / (half_life or 0.1))
end

-- Point lists ---------------------------------------------------------------
-- Paths are flat arrays { x1, y1, z1, x2, ... }, as `pl:polyline` takes them.

local function count(points) return #points / 3 end

local function point_at(points, i)
  local k = 3 * (i - 1)
  return vec(points[k + 1], points[k + 2], points[k + 3])
end

local function flat(list)
  local out = {}
  for _, p in ipairs(list) do
    out[#out + 1], out[#out + 2], out[#out + 3] = p[1], p[2], p[3] or 0
  end
  return out
end

local function copy_array(a)
  local out = {}
  for i = 1, #a do out[i] = a[i] end
  return out
end

--- Cumulative arc lengths of a path (closing it when `closed`).
local function arc_lengths(points, closed)
  local n = count(points)
  local lengths = { 0 }
  local total = 0
  local last = closed and n + 1 or n
  for i = 2, last do
    local a = 3 * (i - 2)
    local b = 3 * ((i - 1) % n)
    local dx = points[b + 1] - points[a + 1]
    local dy = points[b + 2] - points[a + 2]
    local dz = points[b + 3] - points[a + 3]
    total = total + sqrt(dx * dx + dy * dy + dz * dz)
    lengths[i] = total
  end
  return lengths, total
end

--- The point a fraction `t` of the way along the path.
local function proportion_point(points, closed, t)
  local n = count(points)
  if n == 0 then return vec() end
  if n == 1 then return point_at(points, 1) end
  local lengths, total = arc_lengths(points, closed)
  if total == 0 then return point_at(points, 1) end
  local target = max(0, min(1, t)) * total
  local lo, hi = 1, #lengths
  while hi - lo > 1 do
    local mid = floor((lo + hi) / 2)
    if lengths[mid] <= target then lo = mid else hi = mid end
  end
  local span = lengths[hi] - lengths[lo]
  local s = span > 0 and (target - lengths[lo]) / span or 0
  local a = point_at(points, lo)
  local b = point_at(points, (hi - 1) % n + 1)
  return a + (b - a) * s
end

--- The path resampled to `n` points evenly spaced along its length.
local function resample(points, closed, n)
  local out = {}
  if count(points) == 0 then
    for i = 1, 3 * n do out[i] = 0 end
    return out
  end
  for i = 0, n - 1 do
    local t = n > 1 and i / (n - 1) or 0
    local p = proportion_point(points, closed, t)
    out[#out + 1], out[#out + 2], out[#out + 3] = p[1], p[2], p[3]
  end
  return out
end

--- The part of the path from fraction `a` to `b` of its length.
local function partial_path(points, closed, a, b)
  local n = count(points)
  if n < 2 or b <= a then return {} end
  if a <= 0 and b >= 1 then
    if closed then
      local out = copy_array(points)
      out[#out + 1], out[#out + 2], out[#out + 3] = points[1], points[2], points[3]
      return out
    end
    return points
  end
  local lengths, total = arc_lengths(points, closed)
  local from, to = a * total, b * total
  local out = {}
  local function push(p) out[#out + 1], out[#out + 2], out[#out + 3] = p[1], p[2], p[3] end
  push(proportion_point(points, closed, a))
  for i = 2, #lengths - 1 do
    if lengths[i] > from and lengths[i] < to then push(point_at(points, (i - 1) % n + 1)) end
  end
  push(proportion_point(points, closed, b))
  return out
end

-- Mobjects ------------------------------------------------------------------

local Mobject = {}
Mobject.__index = Mobject
M.Mobject = Mobject

--- Fields of a leaf that make up its state, copied by snapshots.
local STATE_KEYS = {
  'kind', 'closed', 'stroke_color', 'stroke_width', 'stroke_opacity', 'fill_color',
  'fill_opacity', 'radius', 'text', 'text_width', 'text_height', 'tip_length', 'tip_width',
  'max_tip_ratio', 'dash_length', 'nu', 'nv', 'z_index', 'value', 'fixed_in_frame',
  'billboard', 'gloss',
}

--- The scene time states are read at while drawing, nil while building.
local drawing = nil

--- Every leaf made while building, so checkpoints can snapshot mobjects
--- before they join a scene (value trackers read by `always_redraw`).
local registry = {}

local function register(m)
  if not drawing then registry[#registry + 1] = m end
  return m
end

local function new_mobject(kind, fields)
  local m = setmetatable({ kind = kind, points = {}, submobjects = {}, z_index = 0 }, Mobject)
  for k, v in pairs(fields or {}) do m[k] = v end
  return register(m)
end

local function class(name, base)
  local c = setmetatable({}, { __index = base or Mobject })
  c.__index = c
  c.__name = name
  return c
end

--- Every leaf (drawn mobject) of the family, in drawing order.
function Mobject:family_leaves(out)
  out = out or {}
  if self.kind ~= 'group' then out[#out + 1] = self end
  for _, sub in ipairs(self.submobjects) do sub:family_leaves(out) end
  return out
end

--- The mobject and all its descendants.
function Mobject:get_family(out)
  out = out or {}
  out[#out + 1] = self
  for _, sub in ipairs(self.submobjects) do sub:get_family(out) end
  return out
end

--- The state of a leaf now: its own fields while building, or its state at
--- the drawing time while drawing (so `always_redraw` sees moving mobjects).
local function current(leaf)
  if drawing then return drawing.state_of(leaf) or leaf end
  return leaf
end

local function touch(m)
  for _, leaf in ipairs(m:family_leaves()) do leaf.version = (leaf.version or 0) + 1 end
end

function Mobject:add(...)
  for _, m in ipairs({ ... }) do self.submobjects[#self.submobjects + 1] = m end
  return self
end

function Mobject:remove(...)
  for _, m in ipairs({ ... }) do
    for i = #self.submobjects, 1, -1 do
      if self.submobjects[i] == m then table.remove(self.submobjects, i) end
    end
  end
  return self
end

function Mobject:__len() return #self.submobjects end

--- Submobject `i` (1-based), or a group of the submobjects from `i` to `j`.
function Mobject:get(i, j)
  if j then
    local g = M.VGroup()
    for k = i, j do g:add(self.submobjects[k]) end
    return g
  end
  return self.submobjects[i]
end

--- A deep copy, family and all.
function Mobject:copy()
  local c = setmetatable({}, getmetatable(self))
  for k, v in pairs(self) do c[k] = v end
  c.points = copy_array(self.points)
  c.submobjects = {}
  c.version = nil
  for i, sub in ipairs(self.submobjects) do c.submobjects[i] = sub:copy() end
  c.target, c.saved_state = nil, nil
  return register(c)
end

--- Applies `f(x, y, z) -> x, y, z` to every point of the family.
function Mobject:apply_points(f)
  for _, leaf in ipairs(self:family_leaves()) do
    local p = leaf.points
    for i = 1, #p, 3 do p[i], p[i + 1], p[i + 2] = f(p[i], p[i + 1], p[i + 2]) end
  end
  touch(self)
  return self
end

--- Every point of the family as vectors.
function Mobject:get_all_points()
  local out = {}
  for _, leaf in ipairs(self:family_leaves()) do
    local p = current(leaf).points
    for i = 1, #p, 3 do out[#out + 1] = vec(p[i], p[i + 1], p[i + 2]) end
  end
  return out
end

--- Bounding box corners `lo, hi` of the family.
function Mobject:get_bounds()
  local lo, hi = vec(math.huge, math.huge, math.huge), vec(-math.huge, -math.huge, -math.huge)
  local any = false
  for _, leaf in ipairs(self:family_leaves()) do
    local s = current(leaf)
    local p = s.points
    local r = s.kind == 'dot' and (s.radius or 0) or 0
    for i = 1, #p, 3 do
      any = true
      for d = 1, 3 do
        local v = p[i + d - 1]
        local pad = d < 3 and r or 0
        if v - pad < lo[d] then lo[d] = v - pad end
        if v + pad > hi[d] then hi[d] = v + pad end
      end
    end
  end
  if not any then return vec(), vec() end
  return lo, hi
end

--- The point of the bounding box in `direction` (manim's critical point).
function Mobject:get_critical_point(direction)
  local lo, hi = self:get_bounds()
  local d = tovec(direction or M.ORIGIN)
  local out = vec()
  for i = 1, 3 do
    if d[i] > 0 then out[i] = hi[i] elseif d[i] < 0 then out[i] = lo[i] else out[i] = (lo[i] + hi[i]) / 2 end
  end
  return out
end

function Mobject:get_center() return self:get_critical_point(M.ORIGIN) end
function Mobject:get_top() return self:get_critical_point(M.UP) end
function Mobject:get_bottom() return self:get_critical_point(M.DOWN) end
function Mobject:get_left() return self:get_critical_point(M.LEFT) end
function Mobject:get_right() return self:get_critical_point(M.RIGHT) end
function Mobject:get_corner(direction) return self:get_critical_point(direction) end
function Mobject:get_zenith() return self:get_critical_point(M.OUT) end
function Mobject:get_width() local lo, hi = self:get_bounds() return hi[1] - lo[1] end
function Mobject:get_height() local lo, hi = self:get_bounds() return hi[2] - lo[2] end
function Mobject:get_depth() local lo, hi = self:get_bounds() return hi[3] - lo[3] end
function Mobject:get_x() return self:get_center()[1] end
function Mobject:get_y() return self:get_center()[2] end
function Mobject:get_z() return self:get_center()[3] end

--- First and last point of the first leaf's path.
function Mobject:get_start()
  local leaf = self:family_leaves()[1]
  if not leaf then return vec() end
  return point_at(current(leaf).points, 1)
end

function Mobject:get_end()
  local leaves = self:family_leaves()
  local leaf = leaves[#leaves]
  if not leaf then return vec() end
  local p = current(leaf).points
  return point_at(p, count(p))
end

function Mobject:get_start_and_end() return self:get_start(), self:get_end() end

--- The direction from start to end, scaled to the length.
function Mobject:get_vector() return self:get_end() - self:get_start() end
function Mobject:get_length() return norm(self:get_vector()) end
function Mobject:get_angle() local v = self:get_vector() return atan2(v[2], v[1]) end

--- The point a fraction `t` along the first leaf's path.
function Mobject:point_from_proportion(t)
  local leaf = self:family_leaves()[1]
  if not leaf then return vec() end
  local s = current(leaf)
  return proportion_point(s.points, s.closed, t)
end

function Mobject:shift(...)
  local args = { ... }
  local v = vec()
  for _, a in ipairs(args) do v = v + tovec(a) end
  return self:apply_points(function(x, y, z) return x + v[1], y + v[2], z + v[3] end)
end

--- Moves the mobject so that its `aligned_edge` point sits at `target`
--- (a point or a mobject's matching point).
function Mobject:move_to(target, aligned_edge)
  aligned_edge = aligned_edge or M.ORIGIN
  local point = getmetatable(target) and target.get_critical_point and target:get_critical_point(aligned_edge)
    or tovec(target)
  return self:shift(point - self:get_critical_point(aligned_edge))
end

function Mobject:set_x(x) return self:shift(vec(x - self:get_x(), 0, 0)) end
function Mobject:set_y(y) return self:shift(vec(0, y - self:get_y(), 0)) end
function Mobject:set_z(z) return self:shift(vec(0, 0, z - self:get_z())) end
function Mobject:center() return self:move_to(M.ORIGIN) end

local function about(self, opts)
  opts = opts or {}
  if opts.about_point then return tovec(opts.about_point) end
  if opts.about_edge then return self:get_critical_point(opts.about_edge) end
  return self:get_center()
end

--- Scales about the centre (or `opts.about_point` / `opts.about_edge`).
function Mobject:scale(factor, opts)
  local c = about(self, opts)
  local f = type(factor) == 'table' and tovec(factor) or vec(factor, factor, factor)
  for _, leaf in ipairs(self:family_leaves()) do
    if leaf.radius then leaf.radius = leaf.radius * abs(f[1]) end
    if leaf.kind == 'path' or leaf.kind == 'arrow' then
      leaf.stroke_scale = (leaf.stroke_scale or 1)
    end
  end
  return self:apply_points(function(x, y, z)
    return c[1] + (x - c[1]) * f[1], c[2] + (y - c[2]) * f[2], c[3] + (z - c[3]) * f[3]
  end)
end

function Mobject:stretch(factor, dim, opts)
  local f = vec(1, 1, 1)
  f[dim] = factor
  return self:scale(f, opts)
end

function Mobject:set_width(width, stretch)
  local w = self:get_width()
  if w == 0 then return self end
  if stretch then return self:stretch(width / w, 1) end
  return self:scale(width / w)
end

function Mobject:set_height(height, stretch)
  local h = self:get_height()
  if h == 0 then return self end
  if stretch then return self:stretch(height / h, 2) end
  return self:scale(height / h)
end

function Mobject:match_width(other) return self:set_width(other:get_width()) end
function Mobject:match_height(other) return self:set_height(other:get_height()) end

--- Rodrigues' rotation of `p` about the unit `axis`.
local function rotate_point(p, angle, axis, c)
  local x, y, z = p[1] - c[1], p[2] - c[2], p[3] - c[3]
  local kx, ky, kz = axis[1], axis[2], axis[3]
  local co, si = cos(angle), sin(angle)
  local d = kx * x + ky * y + kz * z
  local rx = x * co + (ky * z - kz * y) * si + kx * d * (1 - co)
  local ry = y * co + (kz * x - kx * z) * si + ky * d * (1 - co)
  local rz = z * co + (kx * y - ky * x) * si + kz * d * (1 - co)
  return c[1] + rx, c[2] + ry, c[3] + rz
end

--- Rotates by `angle` about `opts.axis` (OUT) through the centre or `opts.about_point`.
function Mobject:rotate(angle, opts)
  opts = opts or {}
  local axis = normalize(tovec(opts.axis or M.OUT))
  local c = about(self, opts)
  return self:apply_points(function(x, y, z) return rotate_point({ x, y, z }, angle, axis, c) end)
end

function Mobject:flip(axis, opts)
  opts = opts or {}
  opts.axis = axis or M.UP
  return self:rotate(PI, opts)
end

--- Applies a 2x2 or 3x3 matrix (rows, or a `mat` Matrix) about the origin.
function Mobject:apply_matrix(matrix, opts)
  local m = M.matrix3(matrix)
  local c = opts and opts.about_point and tovec(opts.about_point) or vec()
  return self:apply_points(function(x, y, z)
    x, y, z = x - c[1], y - c[2], z - c[3]
    return c[1] + m[1][1] * x + m[1][2] * y + m[1][3] * z,
      c[2] + m[2][1] * x + m[2][2] * y + m[2][3] * z,
      c[3] + m[3][1] * x + m[3][2] * y + m[3][3] * z
  end)
end

--- Applies `f(point) -> point` to every point (manim's apply_function).
function Mobject:apply_function(f)
  return self:apply_points(function(x, y, z)
    local p = f(vec(x, y, z))
    return p[1], p[2], p[3] or 0
  end)
end

--- Applies `f(x, y) -> u, v` to points seen as complex numbers `x + iy`.
function Mobject:apply_complex_function(f)
  return self:apply_points(function(x, y, z)
    local u, v = f(x, y)
    return u, v, z
  end)
end

--- Adds points along every straight segment, so curving maps bend lines.
function Mobject:prepare_for_nonlinear_transform(n)
  n = n or 50
  for _, leaf in ipairs(self:family_leaves()) do
    if (leaf.kind == 'path' or leaf.kind == 'arrow') and count(leaf.points) >= 2 and count(leaf.points) < n then
      leaf.points = resample(leaf.points, leaf.closed, max(n, count(leaf.points)))
    end
  end
  touch(self)
  return self
end

--- Places the mobject next to a point or mobject in `direction`, `buff` apart.
function Mobject:next_to(target, direction, buff, aligned_edge)
  direction = tovec(direction or M.RIGHT)
  buff = buff or M.DEFAULT_MOBJECT_TO_MOBJECT_BUFF
  aligned_edge = tovec(aligned_edge or M.ORIGIN)
  local key = aligned_edge - direction
  local point = getmetatable(target) and target.get_critical_point
      and target:get_critical_point(aligned_edge + direction)
    or tovec(target)
  local here = self:get_critical_point(key)
  return self:shift(point + direction * buff - here)
end

--- Moves to the frame edge in `direction`.
function Mobject:to_edge(direction, buff)
  direction = tovec(direction or M.LEFT)
  buff = buff or M.DEFAULT_MOBJECT_TO_EDGE_BUFF
  local target = vec(direction[1] * M.FRAME_X_RADIUS, direction[2] * M.FRAME_Y_RADIUS, 0)
  local here = self:get_critical_point(direction)
  local shift = target - here - direction * buff
  for i = 1, 3 do if direction[i] == 0 then shift[i] = 0 end end
  return self:shift(shift)
end

function Mobject:to_corner(direction, buff) return self:to_edge(direction or M.DL, buff) end

--- Lines up the `direction` edge with the same edge of `target`.
function Mobject:align_to(target, direction)
  direction = tovec(direction)
  local point = getmetatable(target) and target:get_critical_point(direction) or tovec(target)
  local here = self:get_critical_point(direction)
  local shift = vec()
  for i = 1, 3 do if direction[i] ~= 0 then shift[i] = point[i] - here[i] end end
  return self:shift(shift)
end

--- Lays the submobjects out in a row along `direction`, centred.
function Mobject:arrange(direction, buff, opts)
  direction = tovec(direction or M.RIGHT)
  buff = buff or M.DEFAULT_MOBJECT_TO_MOBJECT_BUFF
  local subs = self.submobjects
  for i = 2, #subs do subs[i]:next_to(subs[i - 1], direction, buff, opts and opts.aligned_edge) end
  return self:center_on(opts and opts.center ~= false)
end

function Mobject:center_on(yes)
  if yes then self:center() end
  return self
end

--- Lays the submobjects out in a grid of `opts.rows` or `opts.cols`.
function Mobject:arrange_in_grid(opts)
  opts = opts or {}
  local n = #self.submobjects
  local cols = opts.cols or (opts.rows and math.ceil(n / opts.rows)) or math.ceil(sqrt(n))
  local buff = opts.buff or M.MED_SMALL_BUFF
  local w, h = 0, 0
  for _, s in ipairs(self.submobjects) do w, h = max(w, s:get_width()), max(h, s:get_height()) end
  for i, s in ipairs(self.submobjects) do
    local r, c = floor((i - 1) / cols), (i - 1) % cols
    s:move_to(vec(c * (w + buff), -r * (h + buff), 0))
  end
  return self:center()
end

-- Style

local function each_leaf(self, f)
  for _, leaf in ipairs(self:family_leaves()) do f(leaf) end
  touch(self)
  return self
end

--- Sets stroke and fill colour (fill only where there is fill).
function Mobject:set_color(color)
  local c = rgb(color)
  return each_leaf(self, function(leaf)
    leaf.stroke_color = c
    leaf.fill_color = c
  end)
end

function Mobject:get_color()
  local leaf = self:family_leaves()[1]
  if not leaf then return M.WHITE end
  local s = current(leaf)
  local c = (s.stroke_width or 0) > 0 and s.stroke_color or s.fill_color or s.stroke_color
  return to_hex(c or { 1, 1, 1 })
end

--- Colours the leaves along a gradient through the given colours.
function Mobject:set_color_by_gradient(...)
  local leaves = self:family_leaves()
  local list = M.color_gradient({ ... }, #leaves)
  for i, leaf in ipairs(leaves) do
    leaf.stroke_color, leaf.fill_color = rgb(list[i]), rgb(list[i])
  end
  touch(self)
  return self
end

function Mobject:set_stroke(color, width, opacity)
  if type(color) == 'table' and getmetatable(color) == nil and (color.color or color.width or color.opacity) then
    color, width, opacity = color.color, color.width, color.opacity
  end
  return each_leaf(self, function(leaf)
    if color then leaf.stroke_color = rgb(color) end
    if width then leaf.stroke_width = width end
    if opacity then leaf.stroke_opacity = opacity end
  end)
end

function Mobject:set_fill(color, opacity)
  if type(color) == 'table' and getmetatable(color) == nil and (color.color or color.opacity) then
    color, opacity = color.color, color.opacity
  end
  return each_leaf(self, function(leaf)
    if color then leaf.fill_color = rgb(color) end
    if opacity then leaf.fill_opacity = opacity end
  end)
end

--- Sets stroke and fill opacity together.
function Mobject:set_opacity(opacity)
  return each_leaf(self, function(leaf)
    leaf.stroke_opacity = opacity
    if leaf.kind == 'text' or (leaf.fill_opacity or 0) > 0 or leaf.kind == 'dot' or leaf.kind == 'surface' then
      leaf.fill_opacity = opacity
    end
  end)
end

--- Darkens towards black by `darkness` (0.5 by default).
function Mobject:fade(darkness)
  darkness = darkness or 0.5
  return each_leaf(self, function(leaf)
    leaf.stroke_opacity = (leaf.stroke_opacity or 1) * (1 - darkness)
    leaf.fill_opacity = (leaf.fill_opacity or 0) * (1 - darkness)
  end)
end

function Mobject:set_z_index(z)
  return each_leaf(self, function(leaf) leaf.z_index = z end)
end

--- Keeps the mobject facing the viewer at a fixed place on screen in 3D scenes.
function Mobject:fix_in_frame()
  return each_leaf(self, function(leaf) leaf.fixed_in_frame = true end)
end

--- A copy to set up and then animate to with MoveToTarget.
function Mobject:generate_target()
  self.target = self:copy()
  return self.target
end

function Mobject:save_state()
  self.saved_state = self:copy()
  return self
end

--- Restores what `save_state` saved (Restore animates it).
function Mobject:restore()
  if not self.saved_state then return self end
  local leaves, saved = self:family_leaves(), self.saved_state:family_leaves()
  for i, leaf in ipairs(leaves) do
    local s = saved[i]
    if s then
      for _, key in ipairs(STATE_KEYS) do leaf[key] = s[key] end
      leaf.points = copy_array(s.points)
    end
  end
  touch(self)
  return self
end

--- Moves a line-like mobject so it runs from `start` to `end_`.
function Mobject:put_start_and_end_on(start, end_)
  local s, e = self:get_start(), self:get_end()
  start, end_ = tovec(start), tovec(end_)
  local cur, new = e - s, end_ - start
  local cl, nl = norm(cur), norm(new)
  if cl == 0 then
    return self:apply_points(function() return start[1], start[2], start[3] end)
  end
  local scale = nl / cl
  local a1, a2 = atan2(cur[2], cur[1]), atan2(new[2], new[1])
  self:shift(-s)
  self:scale(scale, { about_point = M.ORIGIN })
  self:rotate(a2 - a1, { about_point = M.ORIGIN })
  return self:shift(start)
end

--- The `.animate` builder: `m:animate():shift(RIGHT):set_color(RED)` is an
--- animation to the result of those calls.
function Mobject:animate(opts)
  return M._MethodAnimation(self, opts)
end

-- Leaf kinds ----------------------------------------------------------------

--- A path of points, stroked and optionally filled.
local VMobject = class('VMobject')
M.VMobject = VMobject

local function vmobject(points, opts, defaults)
  opts = opts or {}
  defaults = defaults or {}
  local function pick(key, fallback)
    if opts[key] ~= nil then return opts[key] end
    if defaults[key] ~= nil then return defaults[key] end
    return fallback
  end
  local color = pick('color', M.WHITE)
  local m = new_mobject('path', {
    points = points,
    closed = pick('closed', false),
    stroke_color = rgb(pick('stroke_color', color)),
    stroke_width = pick('stroke_width', M.DEFAULT_STROKE_WIDTH),
    stroke_opacity = pick('stroke_opacity', 1),
    fill_color = rgb(pick('fill_color', color)),
    fill_opacity = pick('fill_opacity', 0),
    dash_length = pick('dash_length', nil),
  })
  return setmetatable(m, VMobject)
end

--- A path through `points` (a list of `{ x, y, z }`).
function M.VMobject(points, opts)
  return vmobject(flat(points or {}), opts)
end

--- A smooth path through the points (Catmull-Rom), sampled finely.
function VMobject:make_smooth(samples)
  local pts = {}
  local n = count(self.points)
  if n < 3 then return self end
  samples = samples or 8
  for i = 1, n - 1 do
    local p0 = point_at(self.points, max(1, i - 1))
    local p1, p2 = point_at(self.points, i), point_at(self.points, i + 1)
    local p3 = point_at(self.points, min(n, i + 2))
    for k = 0, samples - 1 do
      local t = k / samples
      local t2, t3 = t * t, t * t * t
      pts[#pts + 1] = (p1 * 2 + (p2 - p0) * t + (p0 * 2 - p1 * 5 + p2 * 4 - p3) * t2 + (p1 * 3 - p0 - p2 * 3 + p3) * t3) * 0.5
    end
  end
  pts[#pts + 1] = point_at(self.points, n)
  self.points = flat(pts)
  touch(self)
  return self
end

function M.VGroup(...)
  local g = new_mobject('group')
  g:add(...)
  return g
end
M.Group = M.VGroup

--- A point that draws nothing, for positions animations can move.
function M.VectorizedPoint(point)
  local p = tovec(point or M.ORIGIN)
  return vmobject({ p[1], p[2], p[3] }, { stroke_width = 0 })
end

function M.Dot(point, opts)
  opts = opts or {}
  local p = tovec(point or M.ORIGIN)
  local color = rgb(opts.color or M.WHITE)
  return new_mobject('dot', {
    points = { p[1], p[2], p[3] },
    radius = opts.radius or 0.08,
    fill_color = color,
    stroke_color = color,
    fill_opacity = opts.fill_opacity or opts.opacity or 1,
    stroke_opacity = 1,
    stroke_width = 0,
  })
end

function M.SmallDot(point, opts)
  opts = opts or {}
  opts.radius = opts.radius or 0.04
  return M.Dot(point, opts)
end

function M.Line(start, end_, opts)
  opts = opts or {}
  local a, b = tovec(start or M.LEFT), tovec(end_ or M.RIGHT)
  local buff = opts.buff or 0
  if buff > 0 then
    local d = normalize(b - a)
    a, b = a + d * buff, b - d * buff
  end
  return vmobject({ a[1], a[2], a[3], b[1], b[2], b[3] }, opts)
end

function M.DashedLine(start, end_, opts)
  opts = opts or {}
  local line = M.Line(start, end_, opts)
  line.dash_length = opts.dash_length or 0.05
  return line
end

--- A line ending in a tip; `buff` (0.25) keeps it off its end points.
function M.Arrow(start, end_, opts)
  opts = opts or {}
  local a, b = tovec(start or M.LEFT), tovec(end_ or M.RIGHT)
  local buff = opts.buff or M.MED_SMALL_BUFF
  if buff > 0 and norm(b - a) > 2 * buff then
    local d = normalize(b - a)
    a, b = a + d * buff, b - d * buff
  end
  local color = rgb(opts.color or M.WHITE)
  return new_mobject('arrow', {
    points = { a[1], a[2], a[3], b[1], b[2], b[3] },
    stroke_color = color,
    fill_color = color,
    stroke_width = opts.stroke_width or 6,
    stroke_opacity = opts.opacity or 1,
    fill_opacity = 1,
    tip_length = opts.tip_length or 0.35,
    max_tip_ratio = opts.max_tip_length_to_length_ratio or 0.25,
  })
end

--- An arrow from the origin (or `opts.start`) to `direction`.
function M.Vector(direction, opts)
  opts = opts or {}
  opts.buff = opts.buff or 0
  local start = tovec(opts.start or M.ORIGIN)
  local d = tovec(direction or M.RIGHT)
  if #direction == 2 then d[3] = 0 end
  local v = M.Arrow(start, start + d, opts)
  v.color_value = opts.color
  return v
end

function M.DoubleArrow(start, end_, opts)
  local mid = (tovec(start) + tovec(end_)) / 2
  return M.VGroup(M.Arrow(mid, start, { buff = 0 }), M.Arrow(mid, end_, { buff = 0 }))
end

local function circle_points(radius, start_angle, angle, n, center)
  local pts = {}
  center = center or M.ORIGIN
  for i = 0, n do
    local a = start_angle + angle * i / n
    pts[#pts + 1], pts[#pts + 2], pts[#pts + 3] =
      center[1] + radius * cos(a), center[2] + radius * sin(a), center[3] or 0
  end
  return pts
end

--- An arc of `angle` radians from `start_angle`.
function M.Arc(opts)
  opts = opts or {}
  local radius = opts.radius or 1
  local angle = opts.angle or PI / 2
  local n = opts.num_components or max(8, math.ceil(abs(angle) / TAU * 96))
  return vmobject(circle_points(radius, opts.start_angle or 0, angle, n, opts.arc_center), opts)
end

function M.Circle(opts)
  opts = opts or {}
  local pts = circle_points(opts.radius or 1, 0, TAU, 96, opts.arc_center)
  for _ = 1, 3 do table.remove(pts) end
  return vmobject(pts, opts, { color = M.RED, closed = true })
end

function M.Ellipse(opts)
  opts = opts or {}
  local c = M.Circle(opts)
  c:stretch((opts.width or 2) / 2, 1):stretch((opts.height or 1) / 2, 2)
  return c
end

function M.Annulus(opts)
  opts = opts or {}
  local outer = M.Circle({ radius = opts.outer_radius or 1 })
  local inner = M.Circle({ radius = opts.inner_radius or 0.5 })
  local pts = copy_array(outer.points)
  for i = count(inner.points), 1, -1 do
    local p = point_at(inner.points, i)
    pts[#pts + 1], pts[#pts + 2], pts[#pts + 3] = p[1], p[2], p[3]
  end
  return vmobject(pts, opts, { closed = true, fill_opacity = 1, stroke_width = 0 })
end

function M.Polygon(...)
  local args = { ... }
  local opts = {}
  if #args > 0 and getmetatable(args[#args]) == nil and type(args[#args][1]) ~= 'number' then
    opts = table.remove(args)
  end
  return vmobject(flat(args), opts, { color = M.BLUE, closed = true })
end

function M.RegularPolygon(n, opts)
  opts = opts or {}
  local pts = {}
  local start = opts.start_angle or (n % 2 == 0 and 0 or PI / 2)
  for i = 0, (n or 6) - 1 do
    local a = start + TAU * i / n
    pts[#pts + 1] = vec(cos(a), sin(a), 0)
  end
  local p = M.Polygon(unpack(pts))
  p:set_stroke(opts.color or M.BLUE)
  if opts.radius then p:scale(opts.radius) end
  return p
end

function M.Triangle(opts) return M.RegularPolygon(3, opts) end

function M.Rectangle(opts)
  opts = opts or {}
  local w, h = (opts.width or 4) / 2, (opts.height or 2) / 2
  return vmobject({ -w, h, 0, -w, -h, 0, w, -h, 0, w, h, 0 }, opts, { closed = true })
end

function M.Square(opts)
  opts = opts or {}
  local side = opts.side_length or 2
  opts.width, opts.height = side, side
  return M.Rectangle(opts)
end

--- A rectangle around a mobject, `buff` (0.1) away.
function M.SurroundingRectangle(mob, opts)
  opts = opts or {}
  local buff = opts.buff or M.SMALL_BUFF
  opts.width = mob:get_width() + 2 * buff
  opts.height = mob:get_height() + 2 * buff
  opts.color = opts.color or M.YELLOW
  return M.Rectangle(opts):move_to(mob)
end

--- A dark filled rectangle behind a mobject, for legibility over grids.
function M.BackgroundRectangle(mob, opts)
  opts = opts or {}
  opts.buff = opts.buff or 0
  local r = M.SurroundingRectangle(mob, opts)
  r:set_stroke(M.BLACK, 0)
  r:set_fill(opts.fill_color or M.BLACK, opts.fill_opacity or 0.75)
  r.z_index = (mob.z_index or 0) - 1
  return r
end

--- A graph `y = f(x)` over `x_range = { min, max, step }`.
function M.FunctionGraph(f, opts)
  opts = opts or {}
  local range = opts.x_range or { -8, 8 }
  local n = opts.samples or max(64, math.ceil((range[2] - range[1]) * 24))
  local pts = {}
  for i = 0, n do
    local x = range[1] + (range[2] - range[1]) * i / n
    local y = f(x)
    if y == y and abs(y) < 1e6 then
      pts[#pts + 1], pts[#pts + 2], pts[#pts + 3] = x, y, 0
    end
  end
  return vmobject(pts, opts, { color = M.YELLOW })
end

--- A curve `t -> { x, y, z }` over `t_range = { min, max }`.
function M.ParametricCurve(f, opts)
  opts = opts or {}
  local range = opts.t_range or { 0, 1 }
  local n = opts.samples or 128
  local pts = {}
  for i = 0, n do
    local p = f(range[1] + (range[2] - range[1]) * i / n)
    pts[#pts + 1], pts[#pts + 2], pts[#pts + 3] = p[1], p[2], p[3] or 0
  end
  return vmobject(pts, opts, { color = M.YELLOW })
end
M.ParametricFunction = M.ParametricCurve

-- Text

--- Text with inline TeX (`$...$`), drawn with `pl:text`.
function M.Text(text, opts)
  opts = opts or {}
  local size = (opts.font_size or 48) * FONT_UNIT
  local w, h = pipeline.measureText(text, size)
  w, h = max(w, 1e-3), max(h, 1e-3)
  local color = rgb(opts.color or M.WHITE)
  local m = new_mobject('text', {
    text = text,
    text_width = w / size,
    text_height = h / size,
    -- Corners: bottom left, bottom right, top right, top left.
    points = { -w / 2, -h / 2, 0, w / 2, -h / 2, 0, w / 2, h / 2, 0, -w / 2, h / 2, 0 },
    fill_color = color,
    stroke_color = color,
    fill_opacity = opts.opacity or 1,
    stroke_opacity = opts.opacity or 1,
    stroke_width = 0,
  })
  return m
end

--- TeX math: the arguments are joined and typeset in math mode.
function M.Tex(...)
  local args = { ... }
  local opts = {}
  if type(args[#args]) == 'table' then opts = table.remove(args) end
  return M.Text('$' .. table.concat(args, ' ') .. '$', opts)
end
M.MathTex = M.Tex
M.OldTex = M.Tex

--- Text that may hold inline TeX between dollar signs.
M.TexText = M.Text
M.OldTexText = M.Text

--- A matrix of entries (numbers or TeX strings), typeset with brackets.
function M.Matrix(rows, opts)
  opts = opts or {}
  local lines = {}
  for _, row in ipairs(rows) do
    local cells = {}
    for _, v in ipairs(row) do
      cells[#cells + 1] = type(v) == 'number' and M.format_number(v, opts.num_decimal_places) or tostring(v)
    end
    lines[#lines + 1] = table.concat(cells, ' & ')
  end
  local env = opts.bracket or 'bmatrix'
  return M.Tex('\\begin{' .. env .. '}' .. table.concat(lines, ' \\\\ ') .. '\\end{' .. env .. '}', opts)
end

function M.format_number(v, places)
  places = places or (v == floor(v) and 0 or 2)
  local s = string.format('%.' .. places .. 'f', v)
  if s == '-0' then s = '0' end
  return s
end

--- A number typeset with `num_decimal_places` (2) decimals.
function M.DecimalNumber(value, opts)
  opts = opts or {}
  local places = opts.num_decimal_places or 2
  local text = string.format('%.' .. places .. 'f', value)
  if opts.include_sign and value >= 0 then text = '+' .. text end
  local m = M.Tex(text, opts)
  m.value = value
  return m
end

function M.Integer(value, opts)
  opts = opts or {}
  opts.num_decimal_places = 0
  return M.DecimalNumber(value, opts)
end

--- A curly brace along the `direction` side (DOWN) of a mobject.
function M.Brace(mob, direction, opts)
  opts = opts or {}
  direction = tovec(direction or M.DOWN)
  local angle = atan2(direction[2], direction[1]) + PI / 2
  local copy = mob:copy():rotate(-angle, { about_point = M.ORIGIN })
  local lo, hi = copy:get_bounds()
  local width = hi[1] - lo[1]
  local h = min(0.25, 0.1 + width * 0.05)
  local pts = {}
  local n = 48
  for i = 0, n do
    local t = i / n
    local x = lo[1] + width * t
    local u = abs(t - 0.5) * 2
    local y = -h * (1 - (1 - min(1, u * 6)) ^ 2) * 0.5 - h * 0.5 * (1 - min(1, (1 - u) * 6)) ^ 2
    y = -h * (0.5 * sqrt(min(1, t * 12)) + 0.5 * sqrt(min(1, (1 - t) * 12))) / 1
    if abs(t - 0.5) < 1 / 24 then y = y - h * (1 - abs(t - 0.5) * 24) * 0.6 end
    pts[#pts + 1], pts[#pts + 2], pts[#pts + 3] = x, lo[2] - M.SMALL_BUFF + y + h, 0
  end
  local brace = vmobject(pts, opts, { stroke_width = 3 })
  brace:rotate(angle, { about_point = M.ORIGIN })
  brace.brace_direction = direction
  return setmetatable(brace, M.BraceClass)
end

M.BraceClass = class('Brace', VMobject)

--- Text placed at the tip of the brace.
function M.BraceClass:get_text(text, opts)
  local label = M.Text(text, opts)
  label:next_to(self, self.brace_direction, M.SMALL_BUFF)
  return label
end

function M.BraceClass:get_tex(...)
  local label = M.Tex(...)
  label:next_to(self, self.brace_direction, M.SMALL_BUFF)
  return label
end

--- A value tracked over the timeline, for `always_redraw` and updaters.
function M.ValueTracker(value)
  local t = new_mobject('value', { value = value or 0 })
  t.is_tracker = true
  return t
end

function Mobject:get_value()
  return current(self).value
end

function Mobject:set_value(value)
  self.value = value
  touch(self)
  return self
end

function Mobject:increment_value(d) return self:set_value(self.value + d) end

--- A mobject rebuilt by `f()` every time it is drawn (manim's always_redraw).
function M.always_redraw(f)
  local m = new_mobject('dynamic', { builder = f })
  return m
end

-- Coordinate systems --------------------------------------------------------

local function range_of(r, default)
  r = r or default
  return r[1], r[2], r[3] or 1
end

--- A number line from `x_range = { min, max, step }` over `length` units.
function M.NumberLine(opts)
  opts = opts or {}
  local x0, x1, step = range_of(opts.x_range, { -8, 8, 1 })
  local length = opts.length or (x1 - x0) * (opts.unit_size or 1)
  local color = opts.color or M.GREY_B
  local line = M.NumberLine_class(opts, x0, x1, step, length)
  local axis = M.Line(vec(-length / 2, 0, 0), vec(length / 2, 0, 0),
    { color = color, stroke_width = opts.stroke_width or 2 })
  line:add(axis)
  local ticks = M.VGroup()
  if opts.include_ticks ~= false then
    local size = opts.tick_size or 0.1
    local k = x0
    while k <= x1 + 1e-9 do
      local x = line:n2p(k)[1]
      ticks:add(M.Line(vec(x, -size, 0), vec(x, size, 0), { color = color, stroke_width = 2 }))
      k = k + step
    end
  end
  line:add(ticks)
  line.ticks = ticks
  if opts.include_tip then
    local tip = M.Arrow(vec(length / 2 - 0.2, 0, 0), vec(length / 2 + 0.1, 0, 0),
      { buff = 0, color = color, stroke_width = 2, tip_length = 0.25, max_tip_length_to_length_ratio = 1 })
    line:add(tip)
  end
  if opts.include_numbers then line:add_numbers(nil, opts.decimal_number_config) end
  return line
end

local NumberLine = class('NumberLine')
M.NumberLineClass = NumberLine

function M.NumberLine_class(opts, x0, x1, step, length)
  local line = setmetatable(new_mobject('group'), NumberLine)
  line.x_min, line.x_max, line.x_step, line.length = x0, x1, step, length
  line.origin, line.unit = vec(-length / 2, 0, 0), vec(length / (x1 - x0), 0, 0)
  return line
end

--- The point of number `x`, following the line wherever it was moved.
function NumberLine:number_to_point(x)
  local axis = self.submobjects[1]
  local a, b = axis:get_start(), axis:get_end()
  local t = (x - self.x_min) / (self.x_max - self.x_min)
  return a + (b - a) * t
end
NumberLine.n2p = NumberLine.number_to_point

function NumberLine:point_to_number(p)
  local axis = self.submobjects[1]
  local a, b = axis:get_start(), axis:get_end()
  local d = b - a
  local t = dot(tovec(p) - a, d) / dot(d, d)
  return self.x_min + t * (self.x_max - self.x_min)
end
NumberLine.p2n = NumberLine.point_to_number

function NumberLine:get_unit_size() return norm(self:n2p(1) - self:n2p(0)) end

--- Labels the numbers in `numbers` (every tick but zero by default).
function NumberLine:add_numbers(numbers, opts)
  opts = opts or {}
  local labels = M.VGroup()
  if not numbers then
    numbers = {}
    local k = self.x_min
    while k <= self.x_max + 1e-9 do
      if abs(k) > 1e-9 or opts.include_zero then numbers[#numbers + 1] = k end
      k = k + self.x_step
    end
  end
  local direction = tovec(opts.direction or M.DOWN)
  for _, n in ipairs(numbers) do
    local label = M.Tex(M.format_number(n, opts.num_decimal_places), { font_size = opts.font_size or 24 })
    label:next_to(self:n2p(n), direction, opts.buff or M.MED_SMALL_BUFF)
    labels:add(label)
  end
  self:add(labels)
  self.numbers = labels
  return labels
end

--- x and y axes through the origin of the given ranges.
function M.Axes(opts)
  opts = opts or {}
  local x0, x1, xs = range_of(opts.x_range, { -8, 8, 1 })
  local y0, y1, ys = range_of(opts.y_range, { -4, 4, 1 })
  local config = opts.axis_config or {}
  local function axis_opts(extra, range, length)
    local o = { x_range = range, length = length, include_tip = config.include_tip ~= false,
      color = config.color, stroke_width = config.stroke_width,
      include_numbers = false, tick_size = config.tick_size }
    for k, v in pairs(extra or {}) do o[k] = v end
    return o
  end
  local xl = opts.x_length or opts.width or (x1 - x0)
  local yl = opts.y_length or opts.height or (y1 - y0)
  local axes = setmetatable(new_mobject('group'), M.AxesClass)
  local x_axis = M.NumberLine(axis_opts(opts.x_axis_config, { x0, x1, xs }, xl))
  local y_axis = M.NumberLine(axis_opts(opts.y_axis_config, { y0, y1, ys }, yl))
  y_axis:rotate(PI / 2, { about_point = M.ORIGIN })
  -- Both axes pass through the point (0, 0) of the other.
  local zx = x_axis:n2p(min(max(0, x0), x1))
  local zy = y_axis:n2p(min(max(0, y0), y1))
  x_axis:shift(vec(0, zy[2], 0) * 0 - vec(0, 0, 0))
  y_axis:shift(vec(zx[1], 0, 0))
  x_axis:shift(vec(0, zy[2], 0))
  axes.x_axis, axes.y_axis = x_axis, y_axis
  axes:add(x_axis, y_axis)
  axes:center()
  if opts.include_numbers or config.include_numbers then
    x_axis:add_numbers(nil, { font_size = config.font_size })
    y_axis:add_numbers(nil, { direction = M.LEFT, font_size = config.font_size })
  end
  return axes
end

local Axes = class('Axes')
M.AxesClass = Axes

function Axes:get_axes() return M.VGroup(self.x_axis, self.y_axis, self.z_axis) end

--- The point at coordinates `(x, y)` (and `z` on 3D axes).
function Axes:coords_to_point(x, y, z)
  if type(x) == 'table' then x, y, z = x[1], x[2], x[3] end
  local o = self.x_axis:n2p(0)
  local p = o + (self.x_axis:n2p(x) - o) + (self.y_axis:n2p(y) - self.y_axis:n2p(0))
  if self.z_axis and z then p = p + (self.z_axis:n2p(z) - self.z_axis:n2p(0)) end
  -- n2p(0) of each axis is the shared origin when both ranges hold 0.
  return p
end
Axes.c2p = Axes.coords_to_point

function Axes:point_to_coords(p)
  return self.x_axis:p2n(p), self.y_axis:p2n(p)
end
Axes.p2c = Axes.point_to_coords

--- The graph of `f` over `x_range` (the x axis range by default).
function Axes:plot(f, opts)
  opts = opts or {}
  local range = opts.x_range or { self.x_axis.x_min, self.x_axis.x_max }
  local n = opts.samples or max(64, math.ceil((range[2] - range[1]) * 32))
  local pts = {}
  local y_lo, y_hi = self.y_axis.x_min, self.y_axis.x_max
  local pad = (y_hi - y_lo) * 0.5
  for i = 0, n do
    local x = range[1] + (range[2] - range[1]) * i / n
    local y = f(x)
    if y == y and y > y_lo - pad and y < y_hi + pad then
      local p = self:c2p(x, y)
      pts[#pts + 1], pts[#pts + 2], pts[#pts + 3] = p[1], p[2], p[3]
    end
  end
  local graph = vmobject(pts, opts, { color = M.YELLOW })
  graph.underlying_function = f
  graph.x_range = range
  return graph
end
Axes.get_graph = Axes.plot

--- A parametric curve `t -> x, y` in the axes' coordinates.
function Axes:plot_parametric_curve(f, opts)
  opts = opts or {}
  local range = opts.t_range or { 0, 1 }
  local n = opts.samples or 128
  local pts = {}
  for i = 0, n do
    local c = f(range[1] + (range[2] - range[1]) * i / n)
    local p = self:c2p(c[1], c[2], c[3])
    pts[#pts + 1], pts[#pts + 2], pts[#pts + 3] = p[1], p[2], p[3]
  end
  return vmobject(pts, opts, { color = M.YELLOW })
end

--- The point of a graph above `x`.
function Axes:input_to_graph_point(x, graph)
  return self:c2p(x, graph.underlying_function(x))
end
Axes.i2gp = Axes.input_to_graph_point

--- A vertical line from the x axis up to `point`.
function Axes:get_v_line(point, opts)
  opts = opts or {}
  point = tovec(point)
  local x = self:p2c(point)
  local base = self:c2p(x, 0)
  return M.DashedLine(base, point, { color = opts.color or M.GREY_B, stroke_width = opts.stroke_width or 2 })
end
Axes.get_vertical_line = Axes.get_v_line

function Axes:get_h_line(point, opts)
  opts = opts or {}
  point = tovec(point)
  local _, y = self:p2c(point)
  local base = self:c2p(0, y)
  return M.DashedLine(base, point, { color = opts.color or M.GREY_B, stroke_width = opts.stroke_width or 2 })
end

--- Labels at the ends of the axes.
function Axes:get_axis_labels(x_label, y_label)
  local x = M.Tex(x_label or 'x', { font_size = 36 })
  x:next_to(self.x_axis:get_right(), M.UR, M.SMALL_BUFF)
  local y = M.Tex(y_label or 'y', { font_size = 36 })
  y:next_to(self.y_axis:get_top(), M.UR, M.SMALL_BUFF)
  return M.VGroup(x, y)
end

--- The secant through the graph at `x` and `x + dx`, with its dx and dy legs.
function Axes:get_secant_slope_group(x, graph, opts)
  opts = opts or {}
  local dx = opts.dx or 1
  local f = graph.underlying_function
  local p1, p2 = self:c2p(x, f(x)), self:c2p(x + dx, f(x + dx))
  local corner = self:c2p(x + dx, f(x))
  local group = M.VGroup()
  group.dx_line = M.Line(p1, corner, { color = opts.dx_line_color or M.GREEN })
  group.df_line = M.Line(corner, p2, { color = opts.df_line_color or M.RED })
  local direction = normalize(p2 - p1)
  local length = opts.secant_line_length or 10
  group.secant_line = M.Line(p1 - direction * (length / 2), p1 + direction * (length / 2),
    { color = opts.secant_line_color or M.GREEN })
  if norm(p2 - p1) > 0 then
    local mid = (p1 + p2) / 2
    group.secant_line:move_to(mid)
  end
  group:add(group.dx_line, group.df_line, group.secant_line)
  return group
end

--- Rectangles under a graph over `x_range` with width `dx`.
function Axes:get_riemann_rectangles(graph, opts)
  opts = opts or {}
  local range = opts.x_range or graph.x_range
  local dx = opts.dx or 0.1
  local f = graph.underlying_function
  local group = M.VGroup()
  local n = floor((range[2] - range[1]) / dx + 0.5)
  local colors_list = M.color_gradient(opts.colors or { M.BLUE, M.GREEN }, max(n, 1))
  for i = 0, n - 1 do
    local x = range[1] + i * dx
    local sample = x + dx * (opts.input_sample_type == 'right' and 1 or opts.input_sample_type == 'center' and 0.5 or 0)
    local y = f(sample)
    local corners = { self:c2p(x, 0), self:c2p(x + dx, 0), self:c2p(x + dx, y), self:c2p(x, y) }
    local rect = M.Polygon(corners[1], corners[2], corners[3], corners[4])
    rect:set_stroke(opts.stroke_color or M.BLACK, opts.stroke_width or 1)
    rect:set_fill(colors_list[i + 1], opts.fill_opacity or 0.75)
    group:add(rect)
  end
  return group
end

--- The region between a graph and the x axis.
function Axes:get_area_under_graph(graph, opts)
  opts = opts or {}
  local range = opts.x_range or graph.x_range
  local pts = { self:c2p(range[1], 0) }
  local n = 64
  for i = 0, n do
    local x = range[1] + (range[2] - range[1]) * i / n
    pts[#pts + 1] = self:c2p(x, graph.underlying_function(x))
  end
  pts[#pts + 1] = self:c2p(range[2], 0)
  pts[#pts + 1] = opts
  local area = M.Polygon(unpack(pts))
  area:set_stroke(nil, 0)
  area:set_fill(opts.fill_color or opts.color or M.BLUE, opts.fill_opacity or 0.5)
  return area
end

--- A grid of faint lines with bright axes, as in the linear algebra series.
function M.NumberPlane(opts)
  opts = opts or {}
  local x0, x1, xs = range_of(opts.x_range, { -8, 8, 1 })
  local y0, y1, ys = range_of(opts.y_range, { -4, 4, 1 })
  local axes_opts = {
    x_range = { x0, x1, xs }, y_range = { y0, y1, ys },
    x_length = opts.x_length or opts.width, y_length = opts.y_length or opts.height,
    axis_config = { include_tip = false, color = M.WHITE, stroke_width = 2, tick_size = 0 },
  }
  for k, v in pairs(opts.axis_config or {}) do axes_opts.axis_config[k] = v end
  local plane = M.Axes(axes_opts)
  setmetatable(plane, M.NumberPlaneClass)
  local style = opts.background_line_style or {}
  local color = style.stroke_color or M.BLUE_D
  local width = style.stroke_width or 2
  local opacity = style.stroke_opacity or 1
  local faded = opts.faded_line_ratio or 1
  local lines = M.VGroup()
  local faint = M.VGroup()
  local function add_lines(lo, hi, step, make)
    local sub = step / (faded + 1)
    local k = 0
    local v = lo
    while v <= hi + 1e-9 do
      if abs(v) > 1e-9 then
        local line = make(v)
        if k % (faded + 1) == 0 then
          line:set_stroke(color, width, opacity)
          lines:add(line)
        else
          line:set_stroke(color, 1, opacity * 0.5)
          faint:add(line)
        end
      end
      k = k + 1
      v = lo + k * sub
    end
  end
  add_lines(x0, x1, xs, function(x) return M.Line(plane:c2p(x, y0), plane:c2p(x, y1)) end)
  add_lines(y0, y1, ys, function(y) return M.Line(plane:c2p(x0, y), plane:c2p(x1, y)) end)
  plane.background_lines, plane.faded_lines = lines, faint
  -- Grid lines go under the axes.
  local axes = plane.submobjects
  plane.submobjects = { faint, lines }
  for _, a in ipairs(axes) do plane.submobjects[#plane.submobjects + 1] = a end
  return plane
end

M.NumberPlaneClass = class('NumberPlane', Axes)

--- The plane's point of the complex number `x + iy`.
function M.NumberPlaneClass:n2p(x, y) return self:c2p(x, y or 0) end

function M.ComplexPlane(opts) return M.NumberPlane(opts) end

-- 3D ------------------------------------------------------------------------

--- A surface `(u, v) -> { x, y, z }` over `u_range` and `v_range`.
function M.Surface(f, opts)
  opts = opts or {}
  local u0, u1 = (opts.u_range or { 0, 1 })[1], (opts.u_range or { 0, 1 })[2]
  local v0, v1 = (opts.v_range or { 0, 1 })[1], (opts.v_range or { 0, 1 })[2]
  local res = opts.resolution or { 32, 32 }
  local nu, nv = type(res) == 'number' and res or res[1], type(res) == 'number' and res or res[2]
  local pts = {}
  for j = 0, nv do
    for i = 0, nu do
      local p = f(u0 + (u1 - u0) * i / nu, v0 + (v1 - v0) * j / nv)
      pts[#pts + 1], pts[#pts + 2], pts[#pts + 3] = p[1], p[2], p[3] or 0
    end
  end
  local color = rgb(opts.color or opts.fill_color or M.BLUE_D)
  return new_mobject('surface', {
    points = pts, nu = nu, nv = nv,
    fill_color = color, stroke_color = color,
    fill_opacity = opts.opacity or opts.fill_opacity or 1,
    stroke_opacity = 1, stroke_width = 0,
  })
end
M.ParametricSurface = M.Surface

function M.Sphere(opts)
  opts = opts or {}
  local r = opts.radius or 1
  local s = M.Surface(function(u, v)
    return { r * cos(u) * sin(v), r * sin(u) * sin(v), -r * cos(v) }
  end, { u_range = { 0, TAU }, v_range = { 0, PI }, resolution = opts.resolution or { 48, 24 },
    color = opts.color or M.BLUE, opacity = opts.opacity })
  if opts.center then s:shift(opts.center) end
  return s
end

--- An arrow in 3D, drawn as a tube with a cone tip.
function M.Arrow3D(start, end_, opts)
  opts = opts or {}
  opts.buff = opts.buff or 0
  local a = M.Arrow(start, end_, opts)
  a.tube = true
  return a
end

function M.Line3D(start, end_, opts)
  local l = M.Line(start, end_, opts)
  return l
end

--- x, y and z axes; z points up in 3D scenes.
function M.ThreeDAxes(opts)
  opts = opts or {}
  local axes = M.Axes(opts)
  local z0, z1, zs = range_of(opts.z_range, { -4, 4, 1 })
  local zl = opts.z_length or (z1 - z0)
  local z_axis = M.NumberLine({ x_range = { z0, z1, zs }, length = zl, include_tip = true,
    color = (opts.axis_config or {}).color })
  z_axis:rotate(-PI / 2, { axis = M.UP, about_point = M.ORIGIN })
  local o = axes:c2p(0, 0)
  z_axis:shift(o - z_axis:n2p(0))
  axes.z_axis = z_axis
  axes:add(z_axis)
  return axes
end

-- Animations ----------------------------------------------------------------

local Animation = {}
Animation.__index = Animation
M.Animation = Animation

--- Fields every animation reads from its options.
local function animation(class_table, mob, opts)
  opts = opts or {}
  local a = setmetatable({}, class_table)
  a.mobject = mob
  a.run_time = opts.run_time or 1
  a.rate_func = opts.rate_func or smooth
  a.lag_ratio = opts.lag_ratio or 0
  a.opts = opts
  return a
end

local function anim_class(base)
  local c = setmetatable({}, { __index = base or Animation })
  c.__index = c
  return c
end

--- A snapshot of a leaf's state.
local function snapshot(leaf)
  local s = { points = copy_array(leaf.points), source = leaf }
  for _, key in ipairs(STATE_KEYS) do s[key] = leaf[key] end
  s.builder = leaf.builder
  s.tube = leaf.tube
  return s
end

local function snapshot_family(mob)
  local out = {}
  for _, leaf in ipairs(mob:family_leaves()) do out[#out + 1] = snapshot(leaf) end
  return out
end

--- Copies a snapshot's state back onto its leaf.
local function restore_leaf(leaf, s)
  for _, key in ipairs(STATE_KEYS) do leaf[key] = s[key] end
  leaf.points = copy_array(s.points)
  leaf.version = (leaf.version or 0) + 1
end

--- Alpha of submobject `i` of `n` with `lag` (manim's lag_ratio).
local function sub_alpha(alpha, i, n, lag)
  if lag == 0 or n <= 1 then return alpha end
  local full = (n - 1) * lag + 1
  return max(0, min(1, alpha * full - (i - 1) * lag))
end

local function with_opacity(s, factor)
  local c = {}
  for k, v in pairs(s) do c[k] = v end
  c.stroke_opacity = (s.stroke_opacity or 1) * factor
  c.fill_opacity = (s.fill_opacity or 0) * factor
  return c
end

local function lerp(a, b, t) return a + (b - a) * t end

--- Interpolated state between two snapshots of the same shape.
local function interpolate_state(a, b, t)
  local s = {}
  for k, v in pairs(b) do s[k] = v end
  local pa, pb = a.points, b.points
  local pts = {}
  if #pa == #pb then
    for i = 1, #pa do pts[i] = pa[i] + (pb[i] - pa[i]) * t end
  else
    pts = t < 0.5 and pa or pb
  end
  s.points = pts
  s.source = a.source
  for _, key in ipairs({ 'stroke_width', 'stroke_opacity', 'fill_opacity', 'radius', 'tip_length', 'value' }) do
    if a[key] and b[key] then s[key] = lerp(a[key], b[key], t) end
  end
  if a.stroke_color and b.stroke_color then s.stroke_color = lerp_rgb(a.stroke_color, b.stroke_color, t) end
  if a.fill_color and b.fill_color then s.fill_color = lerp_rgb(a.fill_color, b.fill_color, t) end
  return s
end

local MORPHABLE = { path = true, arrow = true, dot = true, text = true, surface = true }

--- Brings two snapshots to the same number of points so they can morph.
local function align_pair(a, b)
  if not (MORPHABLE[a.kind] and MORPHABLE[b.kind]) then return a, b end
  if a.kind == 'surface' or b.kind == 'surface' then return a, b end
  local na, nb = count(a.points), count(b.points)
  if na == nb and a.closed == b.closed then return a, b end
  local n = max(na, nb, 2)
  local ca, cb = {}, {}
  for k, v in pairs(a) do ca[k] = v end
  for k, v in pairs(b) do cb[k] = v end
  ca.points, cb.points = resample(a.points, a.closed, n + (a.closed and 1 or 0)),
    resample(b.points, b.closed, n + (b.closed and 1 or 0))
  if a.closed ~= b.closed then
    ca.closed, cb.closed = false, false
  elseif a.closed then
    -- Resampling closed loops repeats the first point at the end; drop it.
    for _ = 1, 3 do table.remove(ca.points) table.remove(cb.points) end
  end
  return ca, cb
end

--- A snapshot collapsed to a point, for leaves that appear from nothing.
local function collapsed(s, at)
  local c = {}
  for k, v in pairs(s) do c[k] = v end
  local pts = {}
  for i = 1, #s.points, 3 do pts[i], pts[i + 1], pts[i + 2] = at[1], at[2], at[3] end
  c.points = pts
  c.stroke_opacity, c.fill_opacity = 0, 0
  if c.radius then c.radius = 0 end
  return c
end

local function center_of(states)
  local lo, hi = vec(math.huge, math.huge, math.huge), vec(-math.huge, -math.huge, -math.huge)
  for _, s in ipairs(states) do
    for i = 1, #s.points, 3 do
      for d = 1, 3 do
        lo[d] = min(lo[d], s.points[i + d - 1])
        hi[d] = max(hi[d], s.points[i + d - 1])
      end
    end
  end
  if lo[1] == math.huge then return vec() end
  return (lo + hi) / 2
end

--- Pairs the leaf states of two families, padding the shorter one.
local function align_families(from, to)
  local a, b = {}, {}
  local n = max(#from, #to)
  local ca, cb = center_of(from), center_of(to)
  for i = 1, n do
    local s, t = from[i], to[i]
    if not s then s = collapsed(t, ca) s.source = nil end
    if not t then t = collapsed(s, cb) end
    a[i], b[i] = s, t
  end
  return a, b
end

--- States morphing pairwise from `a` to `b` at `t`, text crossfading.
local function morph(a, b, t, lag)
  local out = {}
  for i = 1, #a do
    local ti = sub_alpha(t, i, #a, lag or 0)
    local s, e = align_pair(a[i], b[i])
    if s.kind == e.kind and (s.kind ~= 'text' or s.text == e.text) then
      out[#out + 1] = interpolate_state(s, e, ti)
    elseif s.kind == 'text' or e.kind == 'text' or s.kind ~= e.kind then
      local moving_s = interpolate_state(s, { points = #s.points == #e.points and e.points or s.points }, ti)
      for k, v in pairs(s) do if moving_s[k] == nil then moving_s[k] = v end end
      moving_s.points = #s.points == #e.points and moving_s.points or s.points
      out[#out + 1] = with_opacity(moving_s, 1 - ti)
      local moving_e = {}
      for k, v in pairs(e) do moving_e[k] = v end
      if #s.points == #e.points then
        local pts = {}
        for k = 1, #e.points do pts[k] = s.points[k] + (e.points[k] - s.points[k]) * ti end
        moving_e.points = pts
      end
      moving_e.source = nil
      out[#out + 1] = with_opacity(moving_e, ti)
    end
  end
  return out
end

function Animation:_begin(scene) end
function Animation:_finish(scene) end
--- Leaf states to draw at `alpha` (after the rate function).
function Animation:_states(alpha) return {} end
--- Leaves this animation draws itself while it runs.
function Animation:_claims()
  return self.start_states and self.mobject:family_leaves() or {}
end

--- Morphs a mobject into a target's shape and style.
local Transform = anim_class()
M.TransformClass = Transform

function M.Transform(mob, target, opts)
  local a = animation(Transform, mob, opts)
  a.target = target
  return a
end

function Transform:_target() return self.target end

function Transform:_begin(scene)
  scene:_ensure_added(self.mobject)
  self.start_states = snapshot_family(self.mobject)
  self.claimed = self.mobject:family_leaves()
  local target = self:_target()
  self.end_states = snapshot_family(target)
  self.from, self.to = align_families(self.start_states, self.end_states)
end

function Transform:_finish(scene)
  -- The mobject takes the target's shape, leaf by leaf.
  local leaves = self.mobject:family_leaves()
  local targets = self:_target():family_leaves()
  for i, leaf in ipairs(leaves) do
    local t = targets[i] or targets[#targets]
    if t then restore_leaf(leaf, snapshot(t)) end
  end
  if #targets > #leaves then
    for i = #leaves + 1, #targets do self.mobject:add(targets[i]:copy()) end
  end
  if self.opts.replace then
    scene:remove(self.mobject)
    scene:add(self.target)
  end
end

function Transform:_states(alpha) return morph(self.from, self.to, alpha, self.lag_ratio) end
function Transform:_claims() return self.claimed or {} end

function M.ReplacementTransform(mob, target, opts)
  opts = opts or {}
  local a = M.Transform(mob, target, opts)
  a.opts.replace = true
  local finish = a._finish
  a._finish = function(self, scene)
    scene:remove(self.mobject)
    scene:add(self.target)
  end
  return a
end

--- A copy of `mob` morphs into `target`, which stays.
function M.TransformFromCopy(mob, target, opts)
  local a = M.Transform(mob:copy(), target, opts)
  a._finish = function(self, scene)
    scene:remove(self.mobject)
    scene:add(self.target)
  end
  return a
end

M.FadeTransform = M.ReplacementTransform
M.TransformMatchingTex = M.ReplacementTransform
M.TransformMatchingShapes = M.ReplacementTransform

--- Transform to `mob.target`, set up with `generate_target`.
function M.MoveToTarget(mob, opts)
  local a = M.Transform(mob, mob.target, opts)
  return a
end

function M.Restore(mob, opts)
  return M.Transform(mob, mob.saved_state, opts)
end

--- Transform to a copy with `f` applied: `f(copy)` changes it in place.
function M.ApplyMethod(mob, f, opts)
  local a = M.Transform(mob, nil, opts)
  a._target = function(self)
    if not self.built then
      self.built = mob:copy()
      f(self.built)
    end
    return self.built
  end
  return a
end

--- Applies a matrix with every point moving in a straight line.
function M.ApplyMatrix(matrix, mob, opts)
  return M.ApplyMethod(mob, function(c) c:apply_matrix(matrix, opts) end, opts)
end

function M.ApplyFunction(f, mob, opts)
  return M.ApplyMethod(mob, function(c)
    local result = f(c)
    if result and result ~= c then
      for i, leaf in ipairs(c:family_leaves()) do
        local r = result:family_leaves()[i]
        if r then restore_leaf(leaf, snapshot(r)) end
      end
    end
  end, opts)
end

function M.ApplyPointwiseFunction(f, mob, opts)
  return M.ApplyMethod(mob, function(c) c:apply_function(f) end, opts)
end

function M.ApplyComplexFunction(f, mob, opts)
  return M.ApplyMethod(mob, function(c) c:apply_complex_function(f) end, opts)
end

function M.Rotate(mob, angle, opts)
  opts = opts or {}
  local a = M.Transform(mob, nil, opts)
  a._target = function(self)
    if not self.built then self.built = mob:copy():rotate(angle, opts) end
    return self.built
  end
  -- Points travel along arcs rather than chords.
  a._states = function(self, alpha)
    local c = {}
    local axis = normalize(tovec(opts.axis or M.OUT))
    local center = opts.about_point and tovec(opts.about_point) or center_of(self.start_states)
    for _, s in ipairs(self.start_states) do
      local r = {}
      for k, v in pairs(s) do r[k] = v end
      local pts = {}
      for i = 1, #s.points, 3 do
        pts[i], pts[i + 1], pts[i + 2] = rotate_point({ s.points[i], s.points[i + 1], s.points[i + 2] },
          angle * alpha, axis, center)
      end
      r.points = pts
      c[#c + 1] = r
    end
    return c
  end
  return a
end
M.Rotating = M.Rotate

--- The `.animate` proxy: method calls are recorded and replayed on a copy.
local MethodAnimation = {}
function M._MethodAnimation(mob, opts)
  local a = M.Transform(mob, nil, opts)
  a.calls = {}
  a._target = function(self)
    if not self.built then
      self.built = mob:copy()
      for _, call in ipairs(self.calls) do self.built[call[1]](self.built, unpack(call[2], 1, call[3])) end
    end
    return self.built
  end
  return setmetatable(a, MethodAnimation)
end
MethodAnimation.__index = function(self, key)
  local value = Transform[key]
  if value ~= nil then return value end
  if Mobject[key] or (self.mobject and self.mobject[key]) then
    return function(proxy, ...)
      local calls = rawget(proxy, 'calls')
      calls[#calls + 1] = { key, { ... }, select('#', ...) }
      return proxy
    end
  end
  return nil
end

--- Draws the stroke along the path (and fades the fill in).
local Create = anim_class()

function M.Create(mob, opts)
  return animation(Create, mob, opts)
end
M.ShowCreation = M.Create

function Create:_begin(scene)
  scene:_ensure_added(self.mobject)
  self.start_states = snapshot_family(self.mobject)
  self.claimed = self.mobject:family_leaves()
end

function Create:_claims() return self.claimed end

--- A snapshot drawn up to fraction `t` of its path.
local function partial_state(s, t, fill_t)
  local c = {}
  for k, v in pairs(s) do c[k] = v end
  if s.kind == 'path' then
    c.points = partial_path(s.points, s.closed, 0, t)
    c.partial = true
    c.closed = false
    c.fill_points = s.points
    c.fill_opacity = (s.fill_opacity or 0) * (fill_t or t)
  elseif s.kind == 'arrow' then
    local a, b = point_at(s.points, 1), point_at(s.points, 2)
    local e = a + (b - a) * t
    c.points = { a[1], a[2], a[3], e[1], e[2], e[3] }
  elseif s.kind == 'surface' then
    local rows = floor(t * s.nv + 0.5)
    if rows < 1 then return nil end
    c.nv = rows
    local pts = {}
    for i = 1, (rows + 1) * (s.nu + 1) * 3 do pts[i] = s.points[i] end
    c.points = pts
  else
    c = with_opacity(s, t)
  end
  return c
end

function Create:_states(alpha)
  local out = {}
  local n = #self.start_states
  for i, s in ipairs(self.start_states) do
    local t = sub_alpha(alpha, i, n, self.lag_ratio)
    if t > 0 then
      local p = partial_state(s, t)
      if p then out[#out + 1] = p end
    end
  end
  return out
end

--- Shows the outline, then fills it (manim's DrawBorderThenFill).
function M.DrawBorderThenFill(mob, opts)
  local a = M.Create(mob, opts)
  a._states = function(self, alpha)
    local out = {}
    for _, s in ipairs(self.start_states) do
      local p = partial_state(s, min(1, alpha * 2), max(0, alpha * 2 - 1))
      if p then out[#out + 1] = p end
    end
    return out
  end
  return a
end

--- Writes text and draws shapes, one submobject after another.
function M.Write(mob, opts)
  opts = opts or {}
  local n = #mob:family_leaves()
  if opts.lag_ratio == nil then opts.lag_ratio = n > 1 and min(0.4, 4 / n) or 0 end
  if opts.run_time == nil then opts.run_time = n < 15 and 1 or 2 end
  return M.Create(mob, opts)
end

--- Undraws and removes the mobject.
function M.Uncreate(mob, opts)
  local a = M.Create(mob, opts)
  local states = a._states
  a._states = function(self, alpha) return states(self, 1 - alpha) end
  a._finish = function(self, scene) scene:remove(self.mobject) end
  return a
end
M.Unwrite = M.Uncreate

local Fade = anim_class()

--- Fades in, moving by `opts.shift` and growing from `opts.scale`.
function M.FadeIn(mob, opts)
  local a = animation(Fade, mob, opts)
  a.direction = 1
  return a
end

--- Fades out and removes the mobject.
function M.FadeOut(mob, opts)
  local a = animation(Fade, mob, opts)
  a.direction = -1
  return a
end

function M.FadeInFromDown(mob, opts)
  opts = opts or {}
  opts.shift = M.UP
  return M.FadeIn(mob, opts)
end

function M.FadeOutAndShift(mob, direction, opts)
  opts = opts or {}
  opts.shift = direction or M.DOWN
  return M.FadeOut(mob, opts)
end

function Fade:_begin(scene)
  scene:_ensure_added(self.mobject)
  self.start_states = snapshot_family(self.mobject)
  self.claimed = self.mobject:family_leaves()
  self.center = center_of(self.start_states)
end

function Fade:_claims() return self.claimed end

function Fade:_finish(scene)
  if self.direction < 0 then scene:remove(self.mobject) end
end

function Fade:_states(alpha)
  local shown = self.direction > 0 and alpha or 1 - alpha
  local shift = self.opts.shift and tovec(self.opts.shift) or vec()
  local scale = self.opts.scale or 1
  -- Fading in arrives from -shift; fading out leaves towards +shift.
  local offset = self.direction > 0 and shift * (alpha - 1) or shift * alpha
  local grow = lerp(scale, 1, shown)
  local c = self.center
  local out = {}
  local n = #self.start_states
  for i, s in ipairs(self.start_states) do
    local t = sub_alpha(shown, i, n, self.lag_ratio)
    local f = with_opacity(s, t)
    local pts = {}
    for k = 1, #s.points, 3 do
      for d = 0, 2 do
        pts[k + d] = c[d + 1] + (s.points[k + d] - c[d + 1]) * grow + offset[d + 1]
      end
    end
    f.points = pts
    out[#out + 1] = f
  end
  return out
end

--- Grows from a point (the centre by default).
local Grow = anim_class()

function M.GrowFromPoint(mob, point, opts)
  local a = animation(Grow, mob, opts)
  a.point = point
  return a
end

function M.GrowFromCenter(mob, opts) return M.GrowFromPoint(mob, nil, opts) end

function M.GrowFromEdge(mob, edge, opts)
  local a = M.GrowFromPoint(mob, nil, opts)
  a.edge = edge
  return a
end

--- Grows an arrow out of its start.
function M.GrowArrow(arrow, opts)
  local a = M.GrowFromPoint(arrow, nil, opts)
  a.from_start = true
  return a
end

function M.SpinInFromNothing(mob, opts)
  local a = M.GrowFromCenter(mob, opts)
  a.spin = true
  return a
end

function Grow:_begin(scene)
  scene:_ensure_added(self.mobject)
  self.start_states = snapshot_family(self.mobject)
  self.claimed = self.mobject:family_leaves()
  if self.from_start then
    self.origin = self.mobject:get_start()
  elseif self.edge then
    self.origin = self.mobject:get_critical_point(self.edge)
  else
    self.origin = self.point and tovec(self.point) or center_of(self.start_states)
  end
end

function Grow:_claims() return self.claimed end

function Grow:_states(alpha)
  local c = self.origin
  local out = {}
  for _, s in ipairs(self.start_states) do
    local g = {}
    for k, v in pairs(s) do g[k] = v end
    local pts = {}
    for k = 1, #s.points, 3 do
      local p = { c[1] + (s.points[k] - c[1]) * alpha, c[2] + (s.points[k + 1] - c[2]) * alpha,
        c[3] + (s.points[k + 2] - c[3]) * alpha }
      if self.spin then
        p = { rotate_point(p, (1 - alpha) * PI / 2, M.OUT, c) }
      end
      pts[k], pts[k + 1], pts[k + 2] = p[1], p[2], p[3]
    end
    g.points = pts
    if g.radius then g.radius = g.radius * alpha end
    if g.tip_length then g.tip_length = g.tip_length * alpha end
    out[#out + 1] = g
  end
  return out
end

--- Briefly enlarges and recolours the mobject (YELLOW, 1.2 times).
local Indicate = anim_class()

function M.Indicate(mob, opts)
  opts = opts or {}
  local a = animation(Indicate, mob, opts)
  if not opts.rate_func then a.rate_func = M.there_and_back end
  a.color = rgb(opts.color or M.YELLOW)
  a.scale = opts.scale_factor or 1.2
  return a
end

function Indicate:_begin(scene)
  self.start_states = snapshot_family(self.mobject)
  self.claimed = self.mobject:family_leaves()
  self.center = center_of(self.start_states)
end

function Indicate:_claims() return self.claimed end

function Indicate:_states(alpha)
  local c = self.center
  local grow = lerp(1, self.scale, alpha)
  local out = {}
  for _, s in ipairs(self.start_states) do
    local g = {}
    for k, v in pairs(s) do g[k] = v end
    local pts = {}
    for k = 1, #s.points, 3 do
      for d = 0, 2 do pts[k + d] = c[d + 1] + (s.points[k + d] - c[d + 1]) * grow end
    end
    g.points = pts
    if g.stroke_color then g.stroke_color = lerp_rgb(g.stroke_color, self.color, alpha) end
    if g.fill_color then g.fill_color = lerp_rgb(g.fill_color, self.color, alpha) end
    if g.radius then g.radius = g.radius * grow end
    out[#out + 1] = g
  end
  return out
end

M.FocusOn = M.Indicate
M.WiggleOutThenIn = M.Indicate

--- Lines flying out of a point and vanishing.
local Flash = anim_class()

function M.Flash(point, opts)
  opts = opts or {}
  local a = animation(Flash, nil, opts)
  a.point = point
  a.color = rgb(opts.color or M.YELLOW)
  a.lines = opts.num_lines or 12
  a.radius = opts.flash_radius or 0.3
  a.length = opts.line_length or 0.2
  return a
end

function Flash:_begin(scene)
  local p = self.point
  if getmetatable(p) == Mobject or (type(p) == 'table' and p.get_center) then p = p:get_center() end
  self.center = tovec(p)
end

function Flash:_claims() return {} end

function Flash:_states(alpha)
  local out = {}
  local c = self.center
  local r0 = self.radius + self.length * (alpha - 1)
  for i = 1, self.lines do
    local a = TAU * i / self.lines
    local d = vec(cos(a), sin(a), 0)
    local from, to = c + d * (self.radius * 0 + r0 + self.length * alpha), c + d * (r0 + self.length)
    local p0 = c + d * (self.radius + self.length * alpha)
    local p1 = c + d * (self.radius + self.length)
    local _ = from and to
    out[#out + 1] = {
      kind = 'path', points = { p0[1], p0[2], p0[3], p1[1], p1[2], p1[3] }, closed = false,
      stroke_color = self.color, stroke_width = 3, stroke_opacity = 1 - alpha * 0.5, fill_opacity = 0,
    }
  end
  return out
end

--- Calls `f(mob)` on a fresh copy of the mobject every frame.
local Updater = anim_class()

function M.UpdateFromFunc(mob, f, opts)
  local a = animation(Updater, mob, opts)
  a.rate_func = M.linear
  a.f = function(m) f(m) end
  return a
end

--- Calls `f(mob, alpha)` on a fresh copy every frame.
function M.UpdateFromAlphaFunc(mob, f, opts)
  local a = animation(Updater, mob, opts)
  a.f = f
  return a
end

function Updater:_begin(scene)
  scene:_ensure_added(self.mobject)
  self.base = self.mobject:copy()
  self.claimed = self.mobject:family_leaves()
end

function Updater:_claims() return self.claimed end

function Updater:_finish(scene)
  local c = self.base:copy()
  self.f(c, 1)
  for i, leaf in ipairs(self.mobject:family_leaves()) do
    local r = c:family_leaves()[i]
    if r then restore_leaf(leaf, snapshot(r)) end
  end
end

function Updater:_states(alpha)
  local c = self.base:copy()
  self.f(c, alpha)
  local out = snapshot_family(c)
  for i, s in ipairs(out) do s.source = self.claimed[i] end
  return out
end

--- Moves a value tracker to `value`.
function M.ChangeValue(tracker, value, opts)
  local target = M.ValueTracker(value)
  return M.Transform(tracker, target, opts)
end

--- Plays animations together; `lag_ratio` staggers their starts.
local Group = anim_class()

function M.AnimationGroup(...)
  local args = { ... }
  local opts = {}
  if #args > 0 and getmetatable(args[#args]) == nil then opts = table.remove(args) end
  local a = animation(Group, nil, opts)
  a.animations = args
  a.rate_func = opts.rate_func or M.linear
  -- Children keep their own run times; the group spans them.
  local longest, n = 0, #args
  local lag = opts.lag_ratio or 0
  a.offsets = {}
  local start = 0
  for i, child in ipairs(args) do
    a.offsets[i] = start
    longest = max(longest, start + child.run_time)
    start = start + child.run_time * lag
  end
  if a.sequential then longest = start end
  a.run_time = opts.run_time or longest
  a.span = longest
  a._n = n
  return a
end

function M.LaggedStart(...)
  local args = { ... }
  local opts = {}
  if #args > 0 and getmetatable(args[#args]) == nil then opts = table.remove(args) end
  opts.lag_ratio = opts.lag_ratio or 0.05
  args[#args + 1] = opts
  return M.AnimationGroup(unpack(args))
end

--- `anim_class(mob, ...)` for every submobject, lagged.
function M.LaggedStartMap(anim, group, opts)
  opts = opts or {}
  local list = {}
  for _, sub in ipairs(group.submobjects) do list[#list + 1] = anim(sub, { run_time = opts.sub_run_time }) end
  list[#list + 1] = { lag_ratio = opts.lag_ratio or 0.05, run_time = opts.run_time }
  return M.LaggedStart(unpack(list))
end

--- Plays animations one after another.
function M.Succession(...)
  local args = { ... }
  local opts = {}
  if #args > 0 and getmetatable(args[#args]) == nil then opts = table.remove(args) end
  opts.lag_ratio = 1
  args[#args + 1] = opts
  return M.AnimationGroup(unpack(args))
end

function Group:_window(i)
  local child = self.animations[i]
  return self.offsets[i] / self.span, (self.offsets[i] + child.run_time) / self.span
end

function Group:_begin(scene)
  -- Children that start later begin after earlier ones have finished, so
  -- a succession builds on what came before.
  local order = {}
  for i = 1, #self.animations do order[i] = i end
  table.sort(order, function(a, b) return self.offsets[a] < self.offsets[b] end)
  self.finished = {}
  for _, i in ipairs(order) do
    local s = self:_window(i)
    for _, j in ipairs(order) do
      local _, e = self:_window(j)
      if e <= s + 1e-9 and not self.finished[j] then
        self.animations[j]:_finish(scene)
        self.finished[j] = true
      end
    end
    self.animations[i]:_begin(scene)
  end
end

function Group:_finish(scene)
  for i, child in ipairs(self.animations) do
    if not self.finished[i] then child:_finish(scene) end
  end
end

function Group:_claims()
  local out = {}
  for _, child in ipairs(self.animations) do
    for _, leaf in ipairs(child:_claims()) do out[#out + 1] = leaf end
  end
  return out
end

function Group:_states(alpha)
  local out = {}
  for i, child in ipairs(self.animations) do
    local s, e = self:_window(i)
    local local_alpha = e > s and max(0, min(1, (alpha - s) / (e - s))) or 1
    if alpha >= s or local_alpha > 0 then
      local states = child:_states(child.rate_func(local_alpha))
      for _, st in ipairs(states) do out[#out + 1] = st end
    else
      for _, st in ipairs(child.start_states or {}) do
        if child.direction ~= 1 and not getmetatable(child) == Create then out[#out + 1] = st end
      end
    end
  end
  return out
end

--- Does nothing for its run time (a pause inside a group).
function M.Wait(run_time)
  local a = animation(anim_class(), nil, { run_time = run_time or 1 })
  a._claims = function() return {} end
  return a
end

-- Drawing -------------------------------------------------------------------

local function stroke_opts(s, opacity)
  return {
    color = s.stroke_color, width = (s.stroke_width or 0) * STROKE_UNIT,
    opacity = (s.stroke_opacity or 1) * opacity, closed = s.closed,
  }
end

--- Draws one leaf state with the pass.
local function draw_state(pl, s, ctx)
  local kind = s.kind
  if kind == 'path' then
    local pts = s.points
    local fill = s.fill_opacity or 0
    if fill > 0 and count(s.fill_points or pts) >= 3 then
      pl:polygon(s.fill_points or pts, { fill = s.fill_color, fillOpacity = fill, style = ctx.style })
    end
    if (s.stroke_width or 0) > 0 and (s.stroke_opacity or 1) > 0 and count(pts) >= 2 then
      local o = stroke_opts(s, 1)
      o.style = ctx.style
      if s.dash_length then
        local lengths, total = arc_lengths(pts, s.closed)
        local _ = lengths
        local dashes = max(1, floor(total / (2 * s.dash_length)))
        for k = 0, dashes - 1 do
          local seg = partial_path(pts, s.closed, k / dashes, (k + 0.5) / dashes)
          if #seg >= 6 then pl:polyline(seg, o) end
        end
      else
        pl:polyline(pts, o)
      end
    end
  elseif kind == 'arrow' then
    local p = s.points
    local n = count(p)
    local tip = s.tip_length or 0.35
    if n >= 2 and (s.stroke_opacity or 1) > 0 and tip > 1e-6 then
      local a, b = point_at(p, 1), point_at(p, n)
      pl:arrow(a[1], a[2], a[3], b[1], b[2], b[3], {
        width = (s.stroke_width or 6) * STROKE_UNIT, color = s.stroke_color,
        opacity = s.stroke_opacity or 1, tipLength = tip,
        maxTipRatio = s.max_tip_ratio or 0.25,
        style = s.tube and 'tube' or ctx.style,
      })
    end
  elseif kind == 'dot' then
    local p = s.points
    if #p >= 3 and (s.radius or 0) > 0 and (s.fill_opacity or 1) > 0 then
      pl:dot(p[1], p[2], p[3], { radius = s.radius, color = s.fill_color, opacity = s.fill_opacity or 1,
        style = ctx.style })
    end
  elseif kind == 'text' then
    local p = s.points
    if #p < 12 or (s.fill_opacity or 1) <= 0 then return end
    local bl, br, tl = point_at(p, 1), point_at(p, 2), point_at(p, 4)
    local center = (point_at(p, 1) + point_at(p, 3)) / 2
    local right = (br - bl) / s.text_width
    local up = (tl - bl) / s.text_height
    local h = norm(up)
    if h <= 1e-9 or norm(right) <= 1e-9 then return end
    local opts = { size = 1, color = s.fill_color, opacity = s.fill_opacity or 1 }
    if ctx.three_d and (s.billboard ~= false) then
      opts.size = h
      opts.billboard = true
      pl:text(center[1], center[2], center[3], s.text, opts)
      return
    end
    local n = cross(right, up)
    if norm(n) <= 1e-12 then return end
    n = normalize(n)
    pl:push()
    pl:translate(center[1], center[2], center[3])
    pl:transform({ { right[1], up[1], n[1] }, { right[2], up[2], n[2] }, { right[3], up[3], n[3] } })
    opts.billboard = false
    pl:text(0, 0, 0, s.text, opts)
    pl:pop()
  elseif kind == 'surface' then
    local pts, nu, nv = s.points, s.nu, s.nv
    local row = nu + 1
    local c = s.fill_color
    pl:setColor(c[1], c[2], c[3], s.fill_opacity or 1)
    pl:surface(function(u, v)
      local i = floor(u * nu + 0.5)
      local j = floor(v * nv + 0.5)
      local k = 3 * (j * row + i)
      return pts[k + 1], pts[k + 2], pts[k + 3]
    end, { segments = { nu, nv }, name = s.name or 'surface' })
    pl:setColor(1, 1, 1, 1)
  end
end

-- Scenes --------------------------------------------------------------------

local Scene = {}
Scene.__index = Scene
M.SceneClass = Scene

--- A 2D scene: orthographic, front facing, manim's 8 unit tall frame.
function M.Scene(opts)
  opts = opts or {}
  local s = setmetatable({
    time = 0,
    mobjects = {},
    checkpoints = {},
    histories = {},
    segments = {},
    three_d = opts.three_d or false,
    background = opts.background == nil and M.BLACK or opts.background,
    title = opts.title,
    camera_events = {},
    camera_state = {
      phi = 0, theta = -PI / 2, focus = vec(), height = M.FRAME_HEIGHT,
    },
    ambient = {},
  }, Scene)
  s:_checkpoint()
  return s
end

--- A 3D scene: perspective, z up, orbitable, with camera moves.
function M.ThreeDScene(opts)
  opts = opts or {}
  opts.three_d = true
  local s = M.Scene(opts)
  return s
end

--- Makes `mob` drawn from now on, if it is not already.
function Scene:_ensure_added(mob)
  for _, m in ipairs(self.mobjects) do if m == mob then return end end
  self.mobjects[#self.mobjects + 1] = mob
end

function Scene:add(...)
  for _, mob in ipairs({ ... }) do
    self:remove(mob)
    self.mobjects[#self.mobjects + 1] = mob
  end
  self:_checkpoint()
  return self
end

--- Adds mobjects to be drawn on top of everything else.
function Scene:add_foreground_mobjects(...)
  for _, mob in ipairs({ ... }) do mob:set_z_index(max(mob.z_index or 0, 100)) end
  return self:add(...)
end
Scene.add_foreground_mobject = Scene.add_foreground_mobjects

function Scene:add_fixed_in_frame_mobjects(...)
  for _, mob in ipairs({ ... }) do mob:fix_in_frame() end
  return self:add(...)
end

function Scene:remove(...)
  for _, mob in ipairs({ ... }) do
    for i = #self.mobjects, 1, -1 do
      if self.mobjects[i] == mob then table.remove(self.mobjects, i) end
    end
  end
  self:_checkpoint()
  return self
end

function Scene:clear()
  self.mobjects = {}
  self:_checkpoint()
  return self
end

--- Records which leaves are drawn from now on and snapshots the changed ones.
function Scene:_checkpoint()
  for _, leaf in ipairs(registry) do
    if leaf.kind ~= 'group' then
      local history = self.histories[leaf]
      if not history then
        history = {}
        self.histories[leaf] = history
      end
      local last = history[#history]
      if not last or last.version ~= leaf.version then
        local s = snapshot(leaf)
        s.version = leaf.version
        s.time = self.time
        if last and last.time == self.time then history[#history] = s else history[#history + 1] = s end
      end
    end
  end
  local leaves = {}
  local seen = {}
  for _, mob in ipairs(self.mobjects) do
    for _, leaf in ipairs(mob:family_leaves()) do
      if not seen[leaf] then
        seen[leaf] = true
        leaves[#leaves + 1] = leaf
      end
    end
  end
  local stable = {}
  for i, leaf in ipairs(leaves) do stable[i] = { leaf, i } end
  table.sort(stable, function(a, b)
    local za, zb = a[1].z_index or 0, b[1].z_index or 0
    if za ~= zb then return za < zb end
    return a[2] < b[2]
  end)
  for i, pair in ipairs(stable) do leaves[i] = pair[1] end
  local list = self.checkpoints
  if list[#list] and list[#list].time == self.time then
    list[#list].leaves = leaves
  else
    list[#list + 1] = { time = self.time, leaves = leaves }
  end
end

--- Plays animations together, then moves the scene clock on.
--- The last argument may be `{ run_time, rate_func, lag_ratio }`.
function Scene:play(...)
  local args = { ... }
  local opts = {}
  if #args > 0 and getmetatable(args[#args]) == nil and args[#args].mobject == nil and not args[#args].calls then
    opts = table.remove(args)
  end
  if #args == 0 then return self end
  local run_time = opts.run_time
  if not run_time then
    run_time = 0
    for _, a in ipairs(args) do run_time = max(run_time, a.run_time) end
  end
  for _, a in ipairs(args) do
    if opts.rate_func then a.rate_func = opts.rate_func end
    if opts.lag_ratio then a.lag_ratio = opts.lag_ratio end
    a:_begin(self)
  end
  self:_checkpoint()
  local t0 = self.time
  local claims = {}
  for _, a in ipairs(args) do
    for _, leaf in ipairs(a:_claims()) do claims[leaf] = a end
  end
  self.segments[#self.segments + 1] = {
    t0 = t0, t1 = t0 + run_time, animations = args, claims = claims, run_time = run_time,
  }
  for _, a in ipairs(args) do a:_finish(self) end
  self.time = t0 + run_time
  self:_checkpoint()
  return self
end

function Scene:wait(duration)
  self:_checkpoint()
  self.time = self.time + (duration or 1)
  self:_checkpoint()
  return self
end

--- Seconds the scene lasts.
function Scene:duration() return self.time end

-- Camera

local function camera_copy(c)
  return { phi = c.phi, theta = c.theta, focus = tovec(c.focus), height = c.height }
end

--- Sets the 3D camera: `phi` (from the z axis), `theta` (about it, -90
--- degrees looks along +y), `zoom` and `focus`, in radians.
function Scene:set_camera_orientation(opts)
  local c = self.camera_state
  if opts.phi then c.phi = opts.phi end
  if opts.theta then c.theta = opts.theta end
  if opts.zoom then c.height = M.FRAME_HEIGHT / opts.zoom end
  if opts.frame_center or opts.focus then c.focus = tovec(opts.frame_center or opts.focus) end
  self.camera_events[#self.camera_events + 1] = { t0 = self.time, t1 = self.time, to = camera_copy(c) }
  return self
end

--- Animates the camera to new angles, zoom or focus over `run_time`.
function Scene:move_camera(opts)
  local from = camera_copy(self.camera_state)
  self:set_camera_orientation(opts)
  local to = camera_copy(self.camera_state)
  local run_time = opts.run_time or 1
  self.camera_events[#self.camera_events] = {
    t0 = self.time, t1 = self.time + run_time, from = from, to = to, rate_func = opts.rate_func or smooth,
  }
  if opts.added_anims and #opts.added_anims > 0 then
    local list = {}
    for _, a in ipairs(opts.added_anims) do list[#list + 1] = a end
    list[#list + 1] = { run_time = run_time }
    self:play(unpack(list))
  else
    self:wait(run_time)
  end
  return self
end

--- Turns the camera about the z axis at `rate` radians per second until stopped.
function Scene:begin_ambient_camera_rotation(rate)
  self.ambient[#self.ambient + 1] = { t0 = self.time, rate = rate or 0.02 }
  return self
end

function Scene:stop_ambient_camera_rotation()
  local last = self.ambient[#self.ambient]
  if last and not last.t1 then last.t1 = self.time end
  return self
end

--- The camera (manim angles, focus and frame height) at time `t`.
function Scene:camera_at(t)
  local c = { phi = 0, theta = -PI / 2, focus = vec(), height = M.FRAME_HEIGHT }
  for _, e in ipairs(self.camera_events) do
    if t >= e.t1 then
      c = camera_copy(e.to)
    elseif t > e.t0 and e.from then
      local a = e.rate_func((t - e.t0) / (e.t1 - e.t0))
      c = {
        phi = lerp(e.from.phi, e.to.phi, a), theta = lerp(e.from.theta, e.to.theta, a),
        focus = e.from.focus + (e.to.focus - e.from.focus) * a, height = lerp(e.from.height, e.to.height, a),
      }
    end
  end
  for _, r in ipairs(self.ambient) do
    local stop = r.t1 or math.huge
    if t > r.t0 then c.theta = c.theta + r.rate * (min(t, stop) - r.t0) end
  end
  return c
end

--- Manim coordinates (z up in 3D) to world coordinates (y up).
local function to_world(p, three_d)
  if three_d then return vec(p[1], p[3], -p[2]) end
  return tovec(p)
end

--- The orbit camera pose for a manim camera.
function Scene:_pose(c, time)
  local tan_half = math.tan(PI / 8)
  local radius = c.height / (2 * tan_half)
  local yaw, pitch = 0, 0
  if self.three_d then
    pitch = PI / 2 - c.phi
    yaw = atan2(cos(c.theta), -sin(c.theta))
    local limit = PI / 2 - 1e-3
    pitch = max(-limit, min(limit, pitch))
  end
  local f = to_world(c.focus, self.three_d)
  return { time = time, focus = { f[1], f[2], f[3] }, yaw = yaw, pitch = pitch, radius = radius }
end

--- Camera keyframes for `t.camera`, sampled where the camera moves.
function Scene:camera_keys()
  local keys = { self:_pose(self:camera_at(0), 0) }
  local moving = #self.ambient > 0
  for _, e in ipairs(self.camera_events) do if e.t1 > 0 then moving = true end end
  if not moving then return keys end
  local step = 1 / 15
  local n = math.ceil(self.time / step)
  for i = 1, n do
    local t = min(self.time, i * step)
    keys[#keys + 1] = self:_pose(self:camera_at(t), t)
  end
  return keys
end

--- Fills the config table: duration, view and camera keys.
function Scene:configure(t)
  self:_checkpoint()
  if self.title then t.title = self.title end
  t.timeline.duration = self.time > 0 and self.time or 1
  t.timeline.loop = false
  if self.three_d then
    t.view = { projection = 'perspective', orbit = true, grid = false, shading = 'lit',
      background = self.background or nil }
  else
    t.view = { projection = 'orthographic', orbit = false, grid = false, shading = 'flat',
      background = self.background or nil }
  end
  t.camera = self:camera_keys()
end

--- The checkpoint in effect at time `t`.
local function checkpoint_at(list, t)
  local lo, hi = 1, #list
  if t < list[1].time then return list[1] end
  while lo < hi do
    local mid = floor((lo + hi + 1) / 2)
    if list[mid].time <= t then lo = mid else hi = mid - 1 end
  end
  return list[lo]
end

--- The snapshot of `leaf` in effect at time `t`.
function Scene:_history_state(leaf, t)
  local history = self.histories[leaf]
  if not history or #history == 0 then return nil end
  return checkpoint_at(history, t)
end

--- Segments running at time `t`.
function Scene:_active(t)
  local out = {}
  for _, seg in ipairs(self.segments) do
    if t >= seg.t0 and t < seg.t1 then out[#out + 1] = seg end
  end
  return out
end

--- Draws the scene as it is at time `t` (the timeline's time by default).
function Scene:draw(pl, t)
  t = t or pipeline.timeline.getTime()
  if not self.closed then self:_checkpoint() end
  local frame = checkpoint_at(self.checkpoints, t)
  local active = self:_active(t)
  -- Animation states first, so `always_redraw` builders see them.
  local claimed_by, states_of = {}, {}
  local now = {}
  for _, seg in ipairs(active) do
    local raw = (t - seg.t0) / seg.run_time
    for _, a in ipairs(seg.animations) do
      local states = a:_states(a.rate_func(max(0, min(1, raw))))
      states_of[a] = states
      for leaf, owner in pairs(seg.claims) do if owner == a then claimed_by[leaf] = a end end
      for _, s in ipairs(states) do if s.source then now[s.source] = s end end
    end
  end
  local scene = self
  local previous = drawing
  drawing = {
    time = t,
    state_of = function(leaf)
      return now[leaf] or scene:_history_state(leaf, t)
    end,
  }
  local ctx = { style = self.three_d and 'tube' or 'flat', three_d = self.three_d }
  local camera = self.three_d and self:camera_at(t)
  pl:push()
  if self.three_d then
    pl:transform({ { 1, 0, 0 }, { 0, 0, 1 }, { 0, -1, 0 } })
  end
  local drawn = {}
  local ok, err = pcall(function()
    for _, leaf in ipairs(frame.leaves) do
      local owner = claimed_by[leaf]
      if owner then
        if not drawn[owner] then
          drawn[owner] = true
          for _, s in ipairs(states_of[owner]) do self:_draw_one(pl, s, ctx, camera) end
        end
      elseif leaf.kind == 'dynamic' then
        local built = leaf.builder()
        if built then
          for _, sub in ipairs(built:family_leaves()) do self:_draw_one(pl, snapshot(sub), ctx, camera) end
        end
      else
        local s = self:_history_state(leaf, t)
        if s then self:_draw_one(pl, s, ctx, camera) end
      end
    end
    -- Animations of mobjects not in the scene (flashes) draw last.
    for _, seg in ipairs(active) do
      for _, a in ipairs(seg.animations) do
        if not drawn[a] and #a:_claims() == 0 then
          for _, s in ipairs(states_of[a]) do self:_draw_one(pl, s, ctx, camera) end
        end
      end
    end
  end)
  pl:pop()
  drawing = previous
  if not ok then error(err, 0) end
end

--- Draws a state, placing fixed-in-frame ones relative to the camera.
function Scene:_draw_one(pl, s, ctx, camera)
  if s.kind == 'value' or s.kind == 'group' then return end
  if s.fixed_in_frame and self.three_d and camera then
    local pose = self:_pose(camera, 0)
    local scale = camera.height / M.FRAME_HEIGHT
    local sy, cy = sin(pose.yaw), cos(pose.yaw)
    local sp, cp = sin(-pose.pitch), cos(-pose.pitch)
    local right = vec(cy, 0, -sy)
    local up = vec(sy * sp, cp, cy * sp)
    local f = pose.focus
    pl:push()
    pl:origin()
    pl:translate(f[1], f[2], f[3])
    pl:transform({ { right[1] * scale, up[1] * scale, 0 }, { right[2] * scale, up[2] * scale, 0 },
      { right[3] * scale, up[3] * scale, 1 } })
    draw_state(pl, s, { style = 'flat', three_d = false })
    pl:pop()
    return
  end
  draw_state(pl, s, ctx)
end

--- Defines `pipeline.conf` and `pipeline.draw` for this scene, keeping any
--- the script already has: its `conf` runs after the scene's settings, its
--- `draw` after the scene is drawn.
function Scene:install()
  local conf, draw = pipeline.conf, pipeline.draw
  local scene = self
  scene.closed = false
  function pipeline.conf(t)
    scene:configure(t)
    if conf then conf(t) end
  end
  function pipeline.draw(pl)
    scene:draw(pl, pipeline.timeline.getTime())
    if draw then draw(pl) end
  end
  return self
end

-- Matrices ------------------------------------------------------------------

--- A 3x3 table of rows from a 2x2 / 3x3 table of rows or a `mat` Matrix.
function M.matrix3(m)
  local rows = m
  if type(m) == 'userdata' then rows = m:totable() end
  local out = { { 1, 0, 0 }, { 0, 1, 0 }, { 0, 0, 1 } }
  for i = 1, min(3, #rows) do
    for j = 1, min(3, #rows[i]) do out[i][j] = rows[i][j] end
  end
  return out
end

return M
