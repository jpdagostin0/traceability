-- Fourier series: the closed paths the rotating vectors draw.
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series?" (DE4,
-- _2019/diffyq/part4 of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
--
-- The video reads its drawings from SVG files (EighthNote, Nail_And_Gear,
-- FourierOneLine: a one-line portrait of Fourier) and TeX glyphs (\pi,
-- \leftarrow). The port has neither, so these are hand-built closed
-- outlines of the same shapes; the portrait is replaced by an intricate
-- closed doodle (a few hundred harmonics' worth of detail is what the
-- scenes need, not the likeness).
local m = require 'manim'
local cos, sin, sqrt, PI, TAU = math.cos, math.sin, math.sqrt, math.pi, 2 * math.pi

local S = {}

-- Quadratic Bezier samples from a to c through control b (excluding a).
local function quad(out, a, b, c, n)
  for k = 1, n do
    local t = k / n
    local u = 1 - t
    out[#out + 1] = { u * u * a[1] + 2 * u * t * b[1] + t * t * c[1], u * u * a[2] + 2 * u * t * b[2] + t * t * c[2] }
  end
end

local function line(out, a, b, n)
  for k = 1, n do
    local t = k / n
    out[#out + 1] = { a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t }
  end
end

--- Scales the outline `pts` ({x, y} pairs) to `height`, centres it on
--- `center` and returns a flat xyz list.
function S.place(pts, height, center)
  local lo_x, lo_y, hi_x, hi_y = math.huge, math.huge, -math.huge, -math.huge
  for _, p in ipairs(pts) do
    lo_x, lo_y, hi_x, hi_y = math.min(lo_x, p[1]), math.min(lo_y, p[2]), math.max(hi_x, p[1]), math.max(hi_y, p[2])
  end
  local s = height / (hi_y - lo_y)
  local cx, cy = (lo_x + hi_x) / 2, (lo_y + hi_y) / 2
  center = m.tovec(center or m.ORIGIN)
  local out = {}
  for _, p in ipairs(pts) do
    out[#out + 1] = center[1] + (p[1] - cx) * s
    out[#out + 1] = center[2] + (p[2] - cy) * s
    out[#out + 1] = 0
  end
  return out
end

--- A closed VMobject through a flat xyz list.
function S.mob(flat, opts)
  local pts = {}
  for i = 1, #flat, 3 do pts[#pts + 1] = { flat[i], flat[i + 1], 0 } end
  opts = opts or {}
  opts.closed = true
  return m.VMobject(pts, opts)
end

--- An eighth note: a tilted oval head, a stem and a flag, one outline.
function S.eighth_note()
  local a, b, tilt = 0.62, 0.42, 0.35
  local function head(th)
    local x, y = a * cos(th), b * sin(th)
    return { x * cos(tilt) - y * sin(tilt), x * sin(tilt) + y * cos(tilt) }
  end
  local r0, l0 = head(0.55), head(1.05)
  local out = {}
  local right, left = r0[1], l0[1] - 0.02
  out[#out + 1] = { right, r0[2] }
  line(out, { right, r0[2] }, { right, 2.15 }, 12)
  -- The flag: out and down to its tip, back up along its top edge.
  quad(out, { right, 2.15 }, { right + 0.9, 1.75 }, { right + 0.62, 0.85 }, 14)
  quad(out, { right + 0.62, 0.85 }, { right + 1.05, 1.9 }, { right, 3.05 }, 16)
  line(out, { right, 3.05 }, { left, 3.05 }, 3)
  line(out, { left, 3.05 }, { left, l0[2] }, 14)
  for k = 1, 60 do
    local th = 1.05 + (TAU - 0.5) * k / 60
    out[#out + 1] = head(th)
  end
  return out
end

--- The outline of a pi.
function S.pi()
  local poly = {
    { -2.2, 1.7 }, { 2.3, 1.7 }, { 2.3, 1.1 }, { 1.25, 1.1 }, { 1.25, -1.2 }, { 1.55, -1.7 }, { 0.9, -1.7 },
    { 0.6, -1.25 }, { 0.6, 1.1 }, { -0.65, 1.1 }, { -1.15, -1.7 }, { -1.8, -1.7 }, { -1.3, 1.1 }, { -2.2, 1.1 },
  }
  local out = {}
  for i, p in ipairs(poly) do
    local q = poly[i % #poly + 1]
    line(out, p, q, 6)
  end
  return out
end

--- The outline of a left arrow.
function S.left_arrow()
  local poly = { { -1, 0 }, { -0.45, 0.42 }, { -0.45, 0.1 }, { 1, 0.1 }, { 1, -0.1 }, { -0.45, -0.1 }, { -0.45, -0.42 } }
  local out = {}
  for i, p in ipairs(poly) do line(out, p, poly[i % #poly + 1], 6) end
  return out
end

--- A gear of 12 teeth (the video's nail-and-gear drawing).
function S.gear()
  local out = {}
  for k = 0, 359 do
    local th = TAU * k / 360
    local tooth = math.max(-1, math.min(1, 4 * sin(12 * th)))
    local r = 1 + 0.16 * tooth
    out[#out + 1] = { r * cos(th), r * sin(th) }
  end
  return out
end

--- An intricate closed doodle standing in for the one-line portrait: a sum
--- of rotations whose sizes fall off like a drawing's, fixed pseudo-random
--- phases.
function S.doodle()
  local out = {}
  local seed = 7
  local function rnd()
    seed = (seed * 1103515245 + 12345) % 2147483648
    return seed / 2147483648
  end
  local terms = {}
  for n = -60, 60 do
    if n ~= 0 then
      local r = 1.4 / (math.abs(n) ^ 1.35) * (0.4 + rnd())
      terms[#terms + 1] = { n, r, TAU * rnd() }
    end
  end
  for k = 0, 1999 do
    local t = k / 2000
    local x, y = 0, 0
    for _, term in ipairs(terms) do
      local a = TAU * term[1] * t + term[3]
      x, y = x + term[2] * cos(a), y + term[2] * sin(a)
    end
    out[#out + 1] = { x, y }
  end
  return out
end

--- The y-flattened copy of a placed path (RealValuedFunctionFourierSeries):
--- every point moved to height `y`.
function S.flatten(flat, y)
  local out = {}
  for i = 1, #flat, 3 do out[i], out[i + 1], out[i + 2] = flat[i], y, 0 end
  return out
end

return S
