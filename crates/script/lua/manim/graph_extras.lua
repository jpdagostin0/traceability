-- More of manim's GraphScene (2017) for the Essence of Calculus ports:
-- vertical lines up to a graph, a secant slope group that slides along its
-- graph, the unit interval, and two Mobject helpers the scenes lean on
-- (`shift_onto_screen`, `add_to_back`).

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local abs = math.abs
local tovec = I.tovec
local Axes, Mobject = I.Axes, I.Mobject

--- A line from the x axis at `x` up (or down) to `graph`: `opts.line_class`
--- (`M.Line`, or `M.DashedLine`), `color` (the graph's), `stroke_width`.
function Axes:get_vertical_line_to_graph(x, graph, opts)
  opts = opts or {}
  local class = opts.line_class or M.Line
  local o = { color = opts.color or graph:get_color() }
  if opts.stroke_width then o.stroke_width = opts.stroke_width end
  return class(self:c2p(x, 0), self:input_to_graph_point(x, graph), o)
end

--- `opts.num_lines` (20) vertical lines to `graph`, evenly spaced from
--- `opts.x_min` to `opts.x_max` (the x axis's range), both ends included.
function Axes:get_vertical_lines_to_graph(graph, opts)
  opts = opts or {}
  local x0 = opts.x_min or self.x_axis.x_min
  local x1 = opts.x_max or self.x_axis.x_max
  local n = opts.num_lines or 20
  local group = M.VGroup()
  for i = 0, n - 1 do
    local x = n == 1 and x0 or x0 + (x1 - x0) * i / (n - 1)
    group:add(self:get_vertical_line_to_graph(x, graph, opts))
  end
  return group
end

local secant_group = Axes.get_secant_slope_group

--- The secant group remembers its `x`, `dx`, graph and options, so
--- `animate_secant_slope_group_change` can slide it.
function Axes:get_secant_slope_group(x, graph, opts)
  local group = secant_group(self, x, graph, opts)
  group.ss_x, group.ss_dx, group.ss_graph, group.ss_opts = x, (opts and opts.dx) or 1, graph, opts or {}
  return group
end

--- Slides a secant slope group (from `get_secant_slope_group`) to
--- `opts.target_x` and/or `opts.target_dx`, rebuilding it on its graph
--- each frame (GraphScene's animate_secant_slope_group_change). Returns the
--- animation; play it with any others. `run_time`, `rate_func` as usual.
function Axes:animate_secant_slope_group_change(group, opts)
  opts = opts or {}
  local x0, dx0 = group.ss_x, group.ss_dx
  local x1, dx1 = opts.target_x or x0, opts.target_dx or dx0
  local graph, base = group.ss_graph, group.ss_opts
  -- The next change starts where this one ends.
  group.ss_x, group.ss_dx = x1, dx1
  local axes = self
  return M.UpdateFromAlphaFunc(group, function(g, alpha)
    local o = {}
    for k, v in pairs(base) do o[k] = v end
    o.dx = dx0 + (dx1 - dx0) * alpha
    g:become(secant_group(axes, x0 + (x1 - x0) * alpha, graph, o))
  end, { run_time = opts.run_time, rate_func = opts.rate_func })
end

--- A number line from 0 to 1 with ticks every tenth (manim's UnitInterval):
--- `unit_size` (1), `color`, `tick_frequency` (0.1).
function M.UnitInterval(opts)
  opts = opts or {}
  return M.NumberLine({ x_range = { 0, 1, opts.tick_frequency or 0.1 }, unit_size = opts.unit_size or 1,
    color = opts.color, tick_size = opts.tick_size, stroke_width = opts.stroke_width })
end

--- Moves the mobject back inside the frame (less `buff`) wherever an edge
--- sticks out.
function Mobject:shift_onto_screen(buff)
  buff = buff or M.DEFAULT_MOBJECT_TO_EDGE_BUFF
  for _, vect in ipairs({ M.UP, M.DOWN, M.LEFT, M.RIGHT }) do
    local d = tovec(vect)
    local dim = abs(d[1]) > 0 and 1 or 2
    local edge = self:get_critical_point(d)
    if edge[dim] * d[dim] > I.frame_radii[dim] - buff then self:to_edge(d, buff) end
  end
  return self
end

--- Puts `...` first among the submobjects (drawn underneath the rest).
function Mobject:add_to_back(...)
  local front = { ... }
  for _, m in ipairs(self.submobjects) do front[#front + 1] = m end
  self.submobjects = front
  return self
end
