-- Arcs between two points and curved arrows (manim's ArcBetweenPoints,
-- CurvedArrow, CurvedDoubleArrow).

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local sin, cos, tan, abs, atan2, max, ceil, PI = math.sin, math.cos, math.tan, math.abs, math.atan2, math.max, math.ceil, math.pi
local tovec, vec, norm, normalize = I.tovec, I.vec, I.norm, I.normalize

--- The points of the arc from `a` to `b` turning through `angle` (radians,
--- counterclockwise; manim's sign: positive bends to the right of a -> b).
local function arc_points(a, b, angle, n)
  local pts = {}
  local chord = b - a
  local length = norm(chord)
  if abs(angle) < 1e-6 or length < 1e-9 then
    for i = 0, n do
      local p = a + chord * (i / n)
      pts[#pts + 1], pts[#pts + 2], pts[#pts + 3] = p[1], p[2], p[3]
    end
    return pts
  end
  local perp = vec(-chord[2], chord[1], 0) / length
  local center = (a + b) / 2 + perp * (length / 2 / tan(angle / 2))
  local radius = norm(a - center)
  local start = atan2(a[2] - center[2], a[1] - center[1])
  for i = 0, n do
    local th = start + angle * i / n
    pts[#pts + 1], pts[#pts + 2], pts[#pts + 3] = center[1] + radius * cos(th), center[2] + radius * sin(th),
      a[3] + (b[3] - a[3]) * i / n
  end
  -- The ends exactly, without rounding.
  pts[1], pts[2], pts[3] = a[1], a[2], a[3]
  pts[#pts - 2], pts[#pts - 1], pts[#pts] = b[1], b[2], b[3]
  return pts
end

--- An arc from `start` to `end_` through `opts.angle` (PI / 2 by default;
--- positive turns counterclockwise, so LEFT -> RIGHT bulges down).
function M.ArcBetweenPoints(start, end_, opts)
  opts = opts or {}
  local angle = opts.angle or PI / 2
  local n = opts.num_components or max(8, ceil(abs(angle) / (2 * PI) * 96))
  return I.vmobject(arc_points(tovec(start), tovec(end_), angle, n), opts)
end

--- The tip of a curved arrow: a short all-tip arrow ending at the last point
--- of `arc`, along its last segment.
local function tip_at_end(arc, opts, reverse)
  local p = arc.points
  local count = #p / 3
  local i, j = count, count - 1
  if reverse then i, j = 1, 2 end
  local tip = vec(p[3 * i - 2], p[3 * i - 1], p[3 * i])
  local before = vec(p[3 * j - 2], p[3 * j - 1], p[3 * j])
  local length = opts.tip_length or 0.25
  local d = tip - before
  if norm(d) < 1e-9 then d = vec(1, 0, 0) end
  local back = tip - normalize(d) * length
  return M.Arrow(back, tip, {
    buff = 0, color = opts.color, stroke_width = opts.stroke_width or M.DEFAULT_STROKE_WIDTH,
    tip_length = length, max_tip_length_to_length_ratio = 1,
  })
end

--- An arc with an arrow tip at `end_` (`opts.angle`, `opts.tip_length`,
--- style options). A group: `arrow.arc` and `arrow.tip`.
function M.CurvedArrow(start, end_, opts)
  opts = opts or {}
  local arc = M.ArcBetweenPoints(start, end_, opts)
  local tip = tip_at_end(arc, opts)
  local group = M.VGroup(arc, tip)
  group.arc, group.tip = arc, tip
  return group
end

--- A curved arrow with tips at both ends (`arrow.tips`).
function M.CurvedDoubleArrow(start, end_, opts)
  opts = opts or {}
  local arc = M.ArcBetweenPoints(start, end_, opts)
  local group = M.VGroup(arc, tip_at_end(arc, opts, true), tip_at_end(arc, opts))
  group.arc, group.tips = arc, M.VGroup(group[2], group[3])
  return group
end
