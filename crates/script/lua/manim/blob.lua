-- manim's Blob (3b1b/videos _2016/eola): a lumpy filled closed curve
-- standing for "any region", and a test for points inside it.

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local cos, sin, PI = math.cos, math.sin, math.pi
local vec = I.vec

--- A smooth closed blob `opts.height` (2) tall, centred at the origin: a
--- circle whose nine anchors are pushed in or out at random by up to
--- `random_nudge_size / 2` (0.5) of the radius, seeded by `random_seed`
--- (1) so the same seed is the same shape. Teal edge, filled BLUE_E.
function M.Blob(opts)
  opts = opts or {}
  local nudge = opts.random_nudge_size or 0.5
  local seed = opts.random_seed or 1
  -- A small LCG: deterministic and independent of math.random.
  local state = (seed * 2654435761) % 4294967296
  local function rand()
    state = (1103515245 * state + 12345) % 2147483648
    return state / 2147483648
  end
  local n = 9
  local anchors = {}
  for k = 0, n - 1 do
    local a = 2 * PI * k / n
    local r = 1 + nudge * (rand() - 0.5)
    anchors[#anchors + 1] = vec(r * cos(a), r * sin(a), 0)
  end
  -- Closed Catmull-Rom through the anchors.
  local pts = {}
  local steps = 12
  for k = 1, n do
    local p0, p1 = anchors[(k - 2) % n + 1], anchors[k]
    local p2, p3 = anchors[k % n + 1], anchors[(k + 1) % n + 1]
    for s = 0, steps - 1 do
      local t = s / steps
      local t2, t3 = t * t, t * t * t
      local p = (p1 * 2 + (p2 - p0) * t + (p0 * 2 - p1 * 5 + p2 * 4 - p3) * t2 + (p1 * 3 - p0 - p2 * 3 + p3) * t3) * 0.5
      pts[#pts + 1] = vec(p[1], p[2], 0)
    end
  end
  local blob = M.VMobject(pts, {
    color = opts.stroke_color or opts.color or M.TEAL,
    fill_color = opts.fill_color or M.BLUE_E,
    fill_opacity = opts.fill_opacity or 1,
    closed = true,
  })
  blob.closed = true
  blob:set_height(opts.height or 2)
  blob:center()
  return blob
end

--- Whether `point` lies inside the closed curve (even-odd rule on its
--- points; manim's `probably_contains`).
function I.Mobject:probably_contains(point)
  local p = I.tovec(point)
  local pts = self.points
  local n = #pts / 3
  local inside = false
  local j = n
  for i = 1, n do
    local xi, yi = pts[3 * i - 2], pts[3 * i - 1]
    local xj, yj = pts[3 * j - 2], pts[3 * j - 1]
    if (yi > p[2]) ~= (yj > p[2]) and p[1] < (xj - xi) * (p[2] - yi) / (yj - yi) + xi then
      inside = not inside
    end
    j = i
  end
  return inside
end
