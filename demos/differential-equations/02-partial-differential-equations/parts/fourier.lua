-- FourierCirclesScene (_2019/diffyq/part2/fourier_series.py): rotating
-- vectors at whole-number frequencies added tip to tail, a circle around
-- each, and the path their sum draws.
--
-- Adapted from 3Blue1Brown's "But what is a partial differential
-- equation? | DE2" (github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
--
-- manim drives the vectors with a clock updater; here everything is a
-- function of the vector time, so any frame can be drawn on its own.
local m = require 'manim'

local F = {}
local TAU, cos, sin, sqrt = 2 * math.pi, math.cos, math.sin, math.sqrt

F.COLORS = { m.BLUE_D, m.BLUE_C, m.BLUE_E, m.GREY_BROWN }

--- FourierCirclesScene.get_freqs: n frequencies around 0, by size.
function F.freqs(n)
  local list = {}
  for f = math.floor(n / 2), -math.floor(n / 2) + (n % 2 == 0 and 1 or 0), -1 do list[#list + 1] = f end
  table.sort(list, function(a, b)
    if math.abs(a) ~= math.abs(b) then return math.abs(a) < math.abs(b) end
    return a > b
  end)
  return list
end

--- get_coefficients_of_path: c_f = integral of path(t) e^{-2 pi i f t} dt
--- over points sampled evenly along a closed polyline `pts` ({x, y} pairs).
function F.coefficients(pts, freqs, n_samples)
  n_samples = n_samples or 2000
  -- Resample by arc length.
  local lengths, total = { 0 }, 0
  local count = #pts
  for i = 1, count do
    local a, b = pts[i], pts[i % count + 1]
    total = total + sqrt((b[1] - a[1]) ^ 2 + (b[2] - a[2]) ^ 2)
    lengths[i + 1] = total
  end
  local samples, seg = {}, 1
  for k = 0, n_samples - 1 do
    local d = total * k / n_samples
    while lengths[seg + 1] < d do seg = seg + 1 end
    local a, b = pts[seg], pts[seg % count + 1]
    local span = lengths[seg + 1] - lengths[seg]
    local u = span > 0 and (d - lengths[seg]) / span or 0
    samples[k + 1] = { a[1] + (b[1] - a[1]) * u, a[2] + (b[2] - a[2]) * u }
  end
  local coefs = {}
  for i, f in ipairs(freqs) do
    local re, im = 0, 0
    for k = 1, n_samples do
      local t = (k - 1) / n_samples
      local c, s = cos(-TAU * f * t), sin(-TAU * f * t)
      local x, y = samples[k][1], samples[k][2]
      re, im = re + x * c - y * s, im + x * s + y * c
    end
    coefs[i] = { re / n_samples, im / n_samples }
  end
  return coefs
end

--- The tips of the vectors at vector time `t`, from `center`.
function F.tips(coefs, freqs, t, center)
  local x, y = center[1], center[2]
  local out = { { x, y } }
  for i, c in ipairs(coefs) do
    local a = TAU * freqs[i] * t
    local ca, sa = cos(a), sin(a)
    x, y = x + c[1] * ca - c[2] * sa, y + c[1] * sa + c[2] * ca
    out[i + 1] = { x, y }
  end
  return out
end

local function circle(cx, cy, r, color, width, opacity)
  local n = math.max(8, math.min(64, math.floor(r * 60)))
  local pts = {}
  for k = 0, n do pts[k + 1] = m.vec(cx + r * cos(TAU * k / n), cy + r * sin(TAU * k / n), 0) end
  return m.VMobject(pts, { color = color, stroke_width = width, stroke_opacity = opacity })
end

--- Vectors and circles at vector time `t`; `opts.max_circle_stroke_width`
--- thins the circles as manim's set_decreasing_stroke_widths does.
function F.vectors_and_circles(coefs, freqs, t, center, opts)
  opts = opts or {}
  local tips = F.tips(coefs, freqs, t, center)
  local vectors, circles = m.VGroup(), m.VGroup()
  local mcsw = opts.max_circle_stroke_width or 2
  for i = 1, #coefs do
    local a, b = tips[i], tips[i + 1]
    local r = sqrt(coefs[i][1] ^ 2 + coefs[i][2] ^ 2)
    if r > 0.004 then
      local color = F.COLORS[(i - 1) % #F.COLORS + 1]
      circles:add(circle(a[1], a[2], r, color, opts.decreasing and math.max(mcsw / i, 0.3) or mcsw, 0.75))
      local start, stop = m.vec(a[1], a[2], 0), m.vec(b[1], b[2], 0)
      if r > 0.15 then
        vectors:add(m.Arrow(start, stop, { buff = 0, color = m.WHITE, stroke_width = opts.vector_width or 3,
          tip_length = math.min(0.25, 0.35 * r), opacity = 0.75 }))
      else
        vectors:add(m.Line(start, stop, { color = m.WHITE, stroke_width = 1.5 }))
      end
    end
  end
  return vectors, circles, tips[#tips]
end

--- The sum's path sampled `n` times over one turn.
function F.path_points(coefs, freqs, center, n)
  local pts = {}
  for k = 0, n do
    local tip = F.tips(coefs, freqs, k / n, center)
    local p = tip[#tip]
    pts[k + 1] = { p[1], p[2] }
  end
  return pts
end

--- get_drawn_path with its fader at vector time `t`: the stretch just drawn
--- is brightest, older stretches fade. With `traced` only the part drawn
--- since time 0 shows.
function F.drawn_path(samples, t, opts)
  opts = opts or {}
  local n = #samples - 1
  local alpha = t % 1
  local g = m.VGroup()
  local chunks = opts.chunks or 40
  local width, color = opts.stroke_width or 2, opts.color or m.YELLOW
  for c = 0, chunks - 1 do
    local s0, s1 = c / chunks, (c + 1) / chunks
    if not (opts.traced and t < 1 and s0 > alpha) then
      local fade = ((s1 - alpha) % 1) ^ (opts.fade_rate or 0.2)
      if opts.traced and t < 1 then fade = 1 end
      local pts = {}
      local last = math.floor(s1 * n + 0.5)
      if opts.traced and t < 1 and s1 > alpha then last = math.floor(alpha * n + 0.5) end
      for k = math.floor(s0 * n + 0.5), last do pts[#pts + 1] = m.vec(samples[k + 1][1], samples[k + 1][2], 0) end
      if #pts >= 2 then
        g:add(m.VMobject(pts, { color = color, stroke_width = width * math.max(fade, 0.05),
          stroke_opacity = math.max(fade, 0.05) }))
      end
    end
  end
  return g
end

return F
