-- More of GraphScene's methods on axes: vertical lines up to a graph and
-- the slope and angle of a graph's tangent.

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local atan2 = math.atan2
local Axes = I.Axes

--- A line from the x axis at `x` up (or down) to `graph`, solid by default
--- (GraphScene's get_vertical_line_to_graph): `opts.color` (YELLOW),
--- `stroke_width` (2), `line_class` (M.Line or M.DashedLine).
function Axes:get_vertical_line_to_graph(x, graph, opts)
  opts = opts or {}
  local line_class = opts.line_class or M.Line
  return line_class(self:c2p(x, 0), self:i2gp(x, graph),
    { color = opts.color or M.YELLOW, stroke_width = opts.stroke_width or 2 })
end

--- The slope of `graph`'s tangent at `x`, in the axes' coordinates.
function Axes:slope_of_tangent(x, graph, dx)
  local f, h = graph.underlying_function, dx or 1e-4
  return (f(x + h) - f(x - h)) / (2 * h)
end

--- The angle of `graph`'s tangent at `x` on screen, in radians.
function Axes:angle_of_tangent(x, graph, dx)
  local h = dx or 1e-4
  local d = self:i2gp(x + h, graph) - self:i2gp(x - h, graph)
  return atan2(d[2], d[1])
end
