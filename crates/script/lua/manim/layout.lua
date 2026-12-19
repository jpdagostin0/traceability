-- Layout helpers of manim's Mobject and GraphScene that the 2017 scenes
-- use: keeping a mobject on screen, spacing out submobjects and the
-- GraphScene's comb of vertical lines under a graph.

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local max = math.max
local vec = I.vec
local Mobject, Axes = I.Mobject, I.Axes

--- Shifts the mobject back inside the frame, `buff`
--- (DEFAULT_MOBJECT_TO_EDGE_BUFF) from any edge it crossed (manim's
--- `shift_onto_screen`).
function Mobject:shift_onto_screen(buff)
  buff = buff or M.DEFAULT_MOBJECT_TO_EDGE_BUFF
  local lo, hi = self:get_bounds()
  local shift = vec()
  for d = 1, 2 do
    local r = I.frame_radii[d] - buff
    if hi[d] > r then shift[d] = r - hi[d] end
    if lo[d] + shift[d] < -r then shift[d] = -r - lo[d] end
  end
  return self:shift(shift)
end

--- Scales the submobjects' places about the centre by `factor` (1.5),
--- keeping each one's size (manim's `space_out_submobjects`).
function Mobject:space_out_submobjects(factor)
  factor = factor or 1.5
  local center = self:get_center()
  self:scale(factor, { about_point = center })
  for _, sub in ipairs(self.submobjects) do sub:scale(1 / factor) end
  return self
end

--- GraphScene's `get_vertical_lines_to_graph`: `num_lines` (20) lines from
--- the x axis up to `graph`, evenly spread over `x_min`..`x_max` (the
--- graph's range), in the graph's colour (`opts.color`), `stroke_width` 2.
function Axes:get_vertical_lines_to_graph(graph, opts)
  opts = opts or {}
  local x0 = opts.x_min or graph.x_range[1]
  local x1 = opts.x_max or graph.x_range[2]
  local n = max(1, math.floor((opts.num_lines or 20) + 0.5))
  local color = opts.color or graph:get_color()
  local lines = M.VGroup()
  for i = 0, n - 1 do
    local x = n == 1 and x0 or x0 + (x1 - x0) * i / (n - 1)
    local top = self:i2gp(x, graph)
    local bottom = self:c2p(x, 0)
    if math.abs(top[2] - bottom[2]) < 1e-6 then top = bottom + vec(0, 1e-4, 0) end
    lines:add(M.Line(bottom, top, { color = color, stroke_width = opts.stroke_width or 2 }))
  end
  return lines
end
