-- Coordinate systems: number lines, axes and number planes.

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local floor, abs, min, max, PI, unpack = math.floor, math.abs, math.min, math.max, math.pi, unpack or table.unpack
local dot, norm, normalize, tovec, vec, class = I.dot, I.norm, I.normalize, I.tovec, I.vec, I.class
local new_mobject, vmobject = I.new_mobject, I.vmobject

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
  local line = I.number_line(opts, x0, x1, step, length)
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
I.NumberLine = NumberLine

function I.number_line(opts, x0, x1, step, length)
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
  local axes = setmetatable(new_mobject('group'), I.Axes)
  axes.x_range, axes.y_range = { x0, x1, xs }, { y0, y1, ys }
  local x_axis = M.NumberLine(axis_opts(opts.x_axis_config, { x0, x1, xs }, xl))
  local y_axis = M.NumberLine(axis_opts(opts.y_axis_config, { y0, y1, ys }, yl))
  y_axis:rotate(PI / 2, { about_point = M.ORIGIN })
  -- Each axis crosses the other at its 0 (or the nearest end of its range).
  local zx = x_axis:n2p(min(max(0, x0), x1))
  local zy = y_axis:n2p(min(max(0, y0), y1))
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
I.Axes = Axes

function Axes:get_axes() return M.VGroup(self.x_axis, self.y_axis, self.z_axis) end

--- The point at coordinates `(x, y)` (and `z` on 3D axes).
function Axes:coords_to_point(x, y, z)
  if type(x) == 'table' then x, y, z = x[1], x[2], x[3] end
  -- The x axis sits at y = 0, so its point for x plus the y axis offset
  -- (and z's) lands on (x, y, z) wherever the axes were moved.
  local p = self.x_axis:n2p(x) + (self.y_axis:n2p(y) - self.y_axis:n2p(0))
  if self.z_axis and z then p = p + (self.z_axis:n2p(z) - self.z_axis:n2p(0)) end
  return p
end
Axes.c2p = Axes.coords_to_point

--- The coordinates of point `p`: x, y (and z on 3D axes).
function Axes:point_to_coords(p)
  if self.z_axis then return self.x_axis:p2n(p), self.y_axis:p2n(p), self.z_axis:p2n(p) end
  return self.x_axis:p2n(p), self.y_axis:p2n(p)
end
Axes.p2c = Axes.point_to_coords

--- The graph of `f` cut where it leaves `y_lo..y_hi`: a group of paths,
--- each ending on the edge it crosses.
local function clipped_plot(self, f, range, n, y_lo, y_hi, opts)
  local group = M.VGroup()
  local current
  local function finish()
    if current and #current >= 6 then group:add(vmobject(current, opts, { color = M.YELLOW })) end
    current = nil
  end
  local function push(x, y)
    local p = self:c2p(x, y)
    current[#current + 1], current[#current + 2], current[#current + 3] = p[1], p[2], p[3]
  end
  -- Where the segment from (px, py) to (x, y) crosses the edge `edge`.
  local function crossing(px, py, x, y, edge)
    local s = (edge - py) / (y - py)
    if s >= 0 and s <= 1 then return px + (x - px) * s end
  end
  local px, py
  for i = 0, n do
    local x = range[1] + (range[2] - range[1]) * i / n
    local y = f(x)
    local inside = y == y and y >= y_lo and y <= y_hi
    if inside then
      if not current then
        current = {}
        if py and py == py then
          local edge = py > y_hi and y_hi or y_lo
          local cx = crossing(px, py, x, y, edge)
          if cx then push(cx, edge) end
        end
      end
      push(x, y)
    elseif current then
      if y == y then
        local edge = y > y_hi and y_hi or y_lo
        local cx = crossing(px, py, x, y, edge)
        if cx then push(cx, edge) end
      end
      finish()
    end
    px, py = x, y
  end
  finish()
  return group
end

--- The graph of `f` over `x_range` (the x axis range by default). With
--- `clip` (true for the y axis range, or `{ min, max }`) the curve stops at
--- the window's edges and the graph is a group of the pieces inside.
function Axes:plot(f, opts)
  opts = opts or {}
  local range = opts.x_range or { self.x_axis.x_min, self.x_axis.x_max }
  local n = opts.samples or max(64, math.ceil((range[2] - range[1]) * 32))
  if opts.clip then
    local window = type(opts.clip) == 'table' and opts.clip or { self.y_axis.x_min, self.y_axis.x_max }
    local graph = clipped_plot(self, f, range, n, window[1], window[2], opts)
    graph.underlying_function = f
    graph.x_range = range
    return graph
  end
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
  setmetatable(plane, I.NumberPlane)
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

local NumberPlane = class('NumberPlane', Axes)
I.NumberPlane = NumberPlane

--- The plane's point of the complex number `x + iy`.
function NumberPlane:n2p(x, y) return self:c2p(x, y or 0) end

--- An arrow from the plane's origin to the point at `coords`.
function NumberPlane:get_vector(coords, opts)
  opts = opts or {}
  opts.buff = opts.buff or 0
  return M.Arrow(self:c2p(0, 0), self:c2p(coords[1], coords[2]), opts)
end

--- Numbers along both axes (every step but zero by default), added to the
--- plane and returned as a group.
function NumberPlane:add_coordinates(x_values, y_values, opts)
  opts = opts or {}
  local font_size = opts.font_size or 24
  local x_labels = self.x_axis:add_numbers(x_values, { font_size = font_size, buff = opts.buff })
  local y_labels = self.y_axis:add_numbers(y_values, { font_size = font_size, buff = opts.buff, direction = M.LEFT })
  self.coordinate_labels = M.VGroup(x_labels, y_labels)
  return self.coordinate_labels
end
NumberPlane.add_coordinate_labels = NumberPlane.add_coordinates

function M.ComplexPlane(opts) return M.NumberPlane(opts) end

I.range_of = range_of
