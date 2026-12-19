-- More of manim's 2017 GraphScene on Axes: vertical lines up to a graph,
-- tangent slopes and angles, and tangent lines, which the Essence of
-- Calculus scenes (Taylor series, derivatives) call by these names.

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local atan = math.atan
local Axes = I.Axes

--- A line from the x axis up (or down) to `graph` above `x`
--- (GraphScene's get_vertical_line_to_graph): `opts.line_class` 'Line' (the
--- default) or 'DashedLine', with `color` and `stroke_width`.
function Axes:get_vertical_line_to_graph(x, graph, opts)
  opts = opts or {}
  local make = opts.line_class == 'DashedLine' and M.DashedLine or M.Line
  return make(self:c2p(x, 0), self:i2gp(x, graph),
    { color = opts.color or M.YELLOW, stroke_width = opts.stroke_width })
end

--- The slope of `graph` at `x` on screen (rise over run in scene units), by
--- a central difference of step `dx` (0.01).
function Axes:slope_of_tangent(x, graph, dx)
  dx = dx or 0.01
  local a, b = self:i2gp(x - dx / 2, graph), self:i2gp(x + dx / 2, graph)
  return (b[2] - a[2]) / (b[1] - a[1])
end

--- The angle of `graph`'s tangent at `x` on screen, in radians.
function Axes:angle_of_tangent(x, graph, dx)
  return atan(self:slope_of_tangent(x, graph, dx))
end

--- A segment of `graph`'s tangent at `x`, `opts.length` (4) scene units long,
--- centred on the graph point, in `opts.color` (YELLOW).
function Axes:get_tangent_line(x, graph, opts)
  opts = opts or {}
  local line = M.Line(M.LEFT, M.RIGHT, { color = opts.color or M.YELLOW, stroke_width = opts.stroke_width })
  line:scale((opts.length or 4) / 2)
  line:rotate(self:angle_of_tangent(x, graph))
  return line:move_to(self:i2gp(x, graph))
end
