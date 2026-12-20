-- GraphScene's helpers on Axes (manimlib/scene/graph_scene.py, 2017), as
-- the Essence of Calculus scenes call them: secant slope groups with their
-- dx/df labels and the animation sliding them along a graph, vertical lines
-- up to a graph, and the slope, angle and line of a graph's tangent.

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local atan2, unpack = math.atan2 or math.atan, unpack or table.unpack
local Axes, Scene = I.Axes, I.Scene

local function sign(v) return v < 0 and -1 or 1 end

local function as_label(label)
  if label == nil then return nil end
  if type(label) == 'table' then return label:copy() end
  return M.Tex(label)
end

--- The secant slope group at `x` (GraphScene's `get_secant_slope_group`):
--- `dx_line` from the graph's point at `x` to `x + dx` at the same height,
--- `df_line` up (or down) to the graph, `secant_line` through both points
--- (`secant_line_length`, 10; left out with `include_secant_line = false`),
--- and with `dx_label`/`df_label` (TeX strings or mobjects) labels beside the
--- legs in their colours, no wider than 0.8 of dx_line and no taller than 0.8
--- of df_line. Options: `dx` (1), `dx_line_color` (GREEN), `df_line_color`
--- (RED), `secant_line_color` (GREEN). The group keeps `secant_x`,
--- `secant_dx`, `secant_graph`, `secant_axes` and `secant_opts` for
--- `m.SecantSlopeGroupChange`.
function Axes:get_secant_slope_group(x, graph, opts)
  opts = opts or {}
  local dx = opts.dx or 1
  local f = graph.underlying_function
  local p1, p2 = self:c2p(x, f(x)), self:c2p(x + dx, f(x + dx))
  local corner = self:c2p(x + dx, f(x))
  local group = M.VGroup()
  group.dx_line = M.Line(p1, corner, { color = opts.dx_line_color or M.GREEN })
  group.df_line = M.Line(corner, p2, { color = opts.df_line_color or M.RED })
  group:add(group.dx_line, group.df_line)

  local labels = M.VGroup()
  group.dx_label, group.df_label = as_label(opts.dx_label), as_label(opts.df_label)
  if group.dx_label then labels:add(group.dx_label) end
  if group.df_label then labels:add(group.df_label) end
  if labels:len() > 0 then
    local max_width = 0.8 * group.dx_line:get_width()
    local max_height = 0.8 * group.df_line:get_height()
    if labels:get_width() > max_width and max_width > 0 then labels:set_width(max_width) end
    if labels:get_height() > max_height and max_height > 0 then labels:set_height(max_height) end
  end
  if group.dx_label then
    group.dx_label:next_to(group.dx_line, M.DOWN * sign(dx), group.dx_label:get_height() / 2)
    group.dx_label:set_color(group.dx_line:get_color())
    group:add(group.dx_label)
  end
  if group.df_label then
    group.df_label:next_to(group.df_line, M.RIGHT * sign(dx), group.df_label:get_height() / 2)
    group.df_label:set_color(group.df_line:get_color())
    group:add(group.df_label)
  end

  if opts.include_secant_line ~= false then
    local d = p2 - p1
    local len = I.norm(d)
    local direction = len > 0 and d / len or M.RIGHT
    local length = opts.secant_line_length or 10
    local mid = len > 0 and (p1 + p2) / 2 or p1
    group.secant_line = M.Line(mid - direction * (length / 2), mid + direction * (length / 2),
      { color = opts.secant_line_color or M.GREEN })
    group:add(group.secant_line)
  end

  group.secant_x, group.secant_dx, group.secant_graph, group.secant_axes = x, dx, graph, self
  group.secant_opts = opts
  return group
end

--- The animation of a secant slope group (from `get_secant_slope_group`)
--- sliding to `opts.target_x` and/or changing to `opts.target_dx`, rebuilt
--- every frame (GraphScene's `animate_secant_slope_group_change` as an
--- animation to `play` with others): `run_time` (3) and `rate_func` as for
--- any animation. When it ends the group's `secant_x` and `secant_dx` are
--- the targets, so the next change starts there.
function M.SecantSlopeGroupChange(group, opts)
  opts = opts or {}
  local axes, graph, base = group.secant_axes, group.secant_graph, group.secant_opts
  if not axes then error('not a secant slope group (use axes:get_secant_slope_group)', 2) end
  local start_x, start_dx = group.secant_x, group.secant_dx
  local target_x = opts.target_x or start_x
  local target_dx = opts.target_dx or start_dx
  local function build(alpha)
    local o = {}
    for k, v in pairs(base) do o[k] = v end
    o.dx = start_dx + (target_dx - start_dx) * alpha
    return axes:get_secant_slope_group(start_x + (target_x - start_x) * alpha, graph, o)
  end
  group.secant_x, group.secant_dx = target_x, target_dx
  return M.UpdateFromAlphaFunc(group, function(g, alpha) g:become(build(alpha)) end,
    { run_time = opts.run_time or 3, rate_func = opts.rate_func })
end

--- GraphScene's method: plays `group` sliding to `opts.target_x` and/or
--- changing to `opts.target_dx` over `opts.run_time` (3), with
--- `opts.added_anims` alongside. A run time of 0 jumps there at once.
function Scene:animate_secant_slope_group_change(group, opts)
  opts = opts or {}
  local anim = M.SecantSlopeGroupChange(group, opts)
  if opts.run_time == 0 then
    anim:_begin(self)
    I.finish_animation(anim, self)
    self:_checkpoint()
    return self
  end
  local anims = { anim }
  for _, a in ipairs(opts.added_anims or {}) do anims[#anims + 1] = a end
  self:play(unpack(anims))
  return self
end

--- A line from the x axis at `x` up (or down) to `graph` (GraphScene's
--- `get_vertical_line_to_graph`): `opts.line_class` (`m.Line`, the default,
--- or `m.DashedLine`, also by name), `color` (the graph's), `stroke_width`,
--- `dash_length`.
function Axes:get_vertical_line_to_graph(x, graph, opts)
  opts = opts or {}
  local make = opts.line_class or M.Line
  if type(make) == 'string' then make = M[make] end
  local y = graph.underlying_function(x)
  if y ~= y then y = 0 end
  local bottom, top = self:c2p(x, 0), self:c2p(x, y)
  -- A zero-length line has no direction to draw or grow along.
  if y == 0 then top = bottom + I.vec(0, 1e-4, 0) end
  return make(bottom, top, { color = opts.color or graph:get_color(),
    stroke_width = opts.stroke_width, dash_length = opts.dash_length })
end

--- `opts.num_lines` (20) vertical lines to `graph`, evenly spaced from
--- `opts.x_min` to `opts.x_max` (the x axis's range), both ends included
--- (GraphScene's `get_vertical_lines_to_graph`); other options as for
--- `get_vertical_line_to_graph`.
function Axes:get_vertical_lines_to_graph(graph, opts)
  opts = opts or {}
  local x0 = opts.x_min or self.x_axis.x_min
  local x1 = opts.x_max or self.x_axis.x_max
  local n = math.max(1, math.floor((opts.num_lines or 20) + 0.5))
  local group = M.VGroup()
  for i = 0, n - 1 do
    local x = n == 1 and x0 or x0 + (x1 - x0) * i / (n - 1)
    group:add(self:get_vertical_line_to_graph(x, graph, opts))
  end
  return group
end

--- The angle on screen (radians from the x direction) of `graph`'s tangent
--- at `x`, from its points at `x` and `x + dx` (0.01), as GraphScene's
--- `angle_of_tangent`.
function Axes:angle_of_tangent(x, graph, dx)
  dx = dx or 0.01
  local a, b = self:i2gp(x, graph), self:i2gp(x + dx, graph)
  return atan2(b[2] - a[2], b[1] - a[1])
end

--- The slope on screen of `graph`'s tangent at `x` (GraphScene's
--- `slope_of_tangent`): the tangent of `angle_of_tangent`.
function Axes:slope_of_tangent(x, graph, dx)
  return math.tan(self:angle_of_tangent(x, graph, dx))
end

--- A segment of `graph`'s tangent at `x`, `opts.length` (4) scene units
--- long, centred on the graph point, in `opts.color` (YELLOW); its
--- direction is a central difference of step `opts.dx` (0.01).
function Axes:get_tangent_line(x, graph, opts)
  opts = opts or {}
  local h = (opts.dx or 0.01) / 2
  local line = M.Line(M.LEFT, M.RIGHT, { color = opts.color or M.YELLOW, stroke_width = opts.stroke_width })
  line:scale((opts.length or 4) / 2)
  line:rotate(self:angle_of_tangent(x - h, graph, 2 * h))
  return line:move_to(self:i2gp(x, graph))
end
