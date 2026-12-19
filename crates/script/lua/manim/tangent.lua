-- GraphScene's tangent helpers (manimlib/scene/graph_scene.py, 2017):
-- vertical lines to a graph, the tangent's angle and slope on screen, and
-- the 2017 sigmoid `smooth` with an `inflection`, which the Essence of
-- Calculus graphs of a car's distance (100 smooth(t / 10)) are drawn with.

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local atan2, exp, max, min = math.atan2 or math.atan, math.exp, math.max, math.min
local Axes = I.Axes

--- A vertical line from the x axis up (or down) to `graph` at input `x`
--- (GraphScene's `get_vertical_line_to_graph`). `opts.line_class` is
--- 'DashedLine' (the default) or 'Line'; `color` (the graph's),
--- `stroke_width` (2) and `dash_length` style it.
function Axes:get_vertical_line_to_graph(x, graph, opts)
  opts = opts or {}
  local style = { color = opts.color or graph:get_color(), stroke_width = opts.stroke_width or 2,
    dash_length = opts.dash_length }
  local make = opts.line_class == 'Line' and M.Line or M.DashedLine
  return make(self:c2p(x, 0), self:i2gp(x, graph), style)
end

--- The angle on screen (radians from the x direction) of `graph`'s
--- tangent at input `x`, from the points at `x` and `x + dx` (dx 0.01), as
--- GraphScene's `angle_of_tangent`.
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

local function sigmoid(x) return 1 / (1 + exp(-x)) end

--- The 2017 manim `smooth(t, inflection)`: a sigmoid squeezed onto 0..1,
--- steeper in the middle for a larger `inflection` (10). `t` is clamped to
--- 0..1. Today's `m.smooth` is a polynomial close to inflection 10.
function M.sigmoid_smooth(t, inflection)
  inflection = inflection or 10
  t = max(0, min(1, t))
  local err = sigmoid(-inflection / 2)
  return min(1, max(0, (sigmoid(inflection * (t - 0.5)) - err) / (1 - 2 * err)))
end
