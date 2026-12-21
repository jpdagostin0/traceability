-- Shapes: paths, dots, lines, arrows, circles, polygons and graphs.

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local sin, cos, abs, min, max, PI, TAU, unpack = math.sin, math.cos, math.abs, math.min, math.max, math.pi, 2 * math.pi, unpack or table.unpack
local dot, norm, normalize, tovec, vec, rgb = I.dot, I.norm, I.normalize, I.tovec, I.vec, I.rgb
local copy_array, count, flat, point_at, class, new_mobject = I.copy_array, I.count, I.flat, I.point_at, I.class, I.new_mobject
local touch = I.touch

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
--- Adds an arrow tip (a filled triangle of `opts.tip_length`, 0.35) at the
--- end of the path, pointing along its last stretch; `opts.at_start` puts
--- it at the start instead. The tip is a submobject (`self.tip`).
function VMobject:add_tip(opts)
  opts = opts or {}
  local p = self.points
  local n = #p / 3
  if n < 2 then return self end
  local i, j = n, n - 1
  if opts.at_start then i, j = 1, 2 end
  local tip_point = vec(p[3 * i - 2], p[3 * i - 1], p[3 * i])
  local before = vec(p[3 * j - 2], p[3 * j - 1], p[3 * j])
  local d = tip_point - before
  if I.norm(d) < 1e-12 then return self end
  d = I.normalize(d)
  local L = opts.tip_length or 0.35
  local side = vec(-d[2], d[1], 0) * (L / 2)
  local base = tip_point - d * L
  local color = self.stroke_color or I.rgb(M.WHITE)
  local tip = M.Polygon(tip_point, base + side, base - side,
    { stroke_width = 0, fill_color = color, fill_opacity = 1 })
  self.tip = tip
  self:add(tip)
  return self
end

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
--- Without `color` it is `M.config.arrow_color` or WHITE: manim before 2019
--- drew arrows YELLOW_C by default, so 2016-2018 scenes set
--- `m.config.arrow_color = m.YELLOW_C` once at the top.
function M.Arrow(start, end_, opts)
  opts = opts or {}
  local a, b = tovec(start or M.LEFT), tovec(end_ or M.RIGHT)
  local buff = opts.buff or M.MED_SMALL_BUFF
  if buff > 0 and norm(b - a) > 2 * buff then
    local d = normalize(b - a)
    a, b = a + d * buff, b - d * buff
  end
  local color = rgb(opts.color or (M.config and M.config.arrow_color) or M.WHITE)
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
  return M.Arrow(start, start + tovec(direction or M.RIGHT), opts)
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
  -- manim's keyword form: RegularPolygon({ n = 3, ... }).
  if type(n) == 'table' then n, opts = n.n or 6, n end
  opts = opts or {}
  local pts = {}
  local start = opts.start_angle or (n % 2 == 0 and 0 or PI / 2)
  for i = 0, (n or 6) - 1 do
    local a = start + TAU * i / n
    pts[#pts + 1] = vec(cos(a), sin(a), 0)
  end
  local p = M.Polygon(unpack(pts))
  p:set_stroke(opts.stroke_color or opts.color or M.BLUE, opts.stroke_width)
  if opts.fill_color or opts.fill_opacity then p:set_fill(opts.fill_color or opts.color, opts.fill_opacity) end
  if opts.radius then p:scale(opts.radius) end
  return p
end

function M.Triangle(opts) return M.RegularPolygon(3, opts) end

function M.Rectangle(opts)
  opts = opts or {}
  local w, h = (opts.width or 4) / 2, (opts.height or 2) / 2
  -- From the upper right corner anticlockwise, like circles from angle 0.
  return vmobject({ w, h, 0, -w, h, 0, -w, -h, 0, w, -h, 0 }, opts, { closed = true })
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

--- A dark filled rectangle behind a mobject, for legibility over grids. It
--- draws right under `mob`, over everything drawn before `mob`.
function M.BackgroundRectangle(mob, opts)
  opts = opts or {}
  opts.buff = opts.buff or 0
  local r = M.SurroundingRectangle(mob, opts)
  r:set_stroke(M.BLACK, 0)
  r:set_fill(opts.fill_color or M.BLACK, opts.fill_opacity or 0.75)
  r.z_index = mob.z_index or 0
  r.backing = mob
  local first = mob:family_leaves()[1]
  if first and first.fixed_in_frame then r.fixed_in_frame = true end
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

I.VMobject, I.vmobject = VMobject, vmobject
