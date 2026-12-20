-- ClarifyInputAndOutput and SimpleComplexExponentExample's set-up
-- (_2019/diffyq/part4/complex_functions.py): a complex plane as the output
-- space, an input space (a rectangle with a number line) above it, a tip
-- or dot following the input, and helpers for a closed path f(t).
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series?" (DE4,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local S = require 'parts.shapes'
local floor = math.floor

local IO = {}

local PINK = m.interpolate_color(m.PINK, m.PINK, 0)
IO.PINK = PINK

--- `get_complex_plane`: unit 2, with coordinates and a "Complex plane" label.
function IO.complex_plane(opts)
  opts = opts or {}
  local u = opts.unit_size or 2
  local plane = m.ComplexPlane({ x_range = { -4, 4, 1 }, y_range = { -2, 2, 1 }, x_length = 8 * u, y_length = 4 * u,
    background_line_style = { stroke_color = m.BLUE_D, stroke_width = 2, stroke_opacity = 1 } })
  if opts.shift then plane:shift(opts.shift) end
  plane:add_coordinates(nil, nil, { font_size = 22 })
  plane.label = m.TexText('Complex plane'):scale(1.5)
  plane.label:to_corner(m.UR, m.MED_SMALL_BUFF)
  return plane
end

--- `setup_input_space`: the input rectangle (`opts.width` 6, `height` 2) in
--- the upper left with its number line from x_min to x_max (0..1).
function IO.input_space(opts)
  opts = opts or {}
  local rect = m.Rectangle({ width = opts.width or 6, height = opts.height or 2, stroke_color = m.WHITE, stroke_width = 1,
    fill_color = m.GREY_E, fill_opacity = 1 })
  rect:to_corner(m.UL, m.SMALL_BUFF)
  local x_min, x_max = opts.x_min or 0, opts.x_max or 1
  local step = opts.step or (x_max - x_min) / 10
  local line = m.NumberLine({ x_range = { x_min, x_max, step }, length = rect:get_width() - (opts.margin or 1),
    stroke_width = 2, color = m.WHITE })
  line:move_to(rect)
  line:shift(m.UP * (opts.line_shift or 0.25))
  line:add_numbers(opts.numbers or { 0, 0.5, 1 }, { font_size = 24 })
  local words = m.TexText('Input space')
  words:next_to(rect:get_bottom(), m.UP, m.SMALL_BUFF)
  return rect, line, words
end

--- The input tip (a pink triangle over the line) and its label
--- ("t = 0.25" with `tex` before the number), following `tracker`.
function IO.input_tip(line, tracker, opts)
  opts = opts or {}
  local tip = m.always_redraw(function()
    local p = line:n2p(tracker:get_value())
    return m.Polygon(p + m.vec(0, 0.02, 0), p + m.vec(-0.1, 0.2, 0), p + m.vec(0.1, 0.2, 0),
      { fill_color = m.PINK, fill_opacity = 1, stroke_width = 0 })
  end)
  local label = m.always_redraw(function()
    local p = line:n2p(tracker:get_value())
    local parts = m.VGroup()
    if opts.tex ~= false then parts:add(m.Tex('{\\textcolor{' .. PINK .. '}{t}} =', { font_size = 28 })) end
    parts:add(m.DecimalNumber(tracker:get_value(), { font_size = 28 }))
    parts:arrange(m.RIGHT, m.SMALL_BUFF)
    return parts:next_to(p + m.vec(0, 0.2, 0), m.UP, m.SMALL_BUFF)
  end)
  return tip, label
end

--- A closed outline's point at proportion t (by arc length), from
--- `n` samples of the flat xyz list.
function IO.path_function(flat, n)
  n = n or 1000
  local xs, ys = m.sample_closed_path(flat, n)
  return function(t)
    t = math.max(0, math.min(1, t))
    local s = t * n
    local k = floor(s)
    local u = s - k
    local a, b = k % n, (k + 1) % n
    return m.vec(xs[a] + (xs[b] - xs[a]) * u, ys[a] + (ys[b] - ys[a]) * u, 0)
  end
end

--- The pi outline of ClarifyInputAndOutput: 3.5 tall, its bottom at 2 DOWN.
function IO.pi_path()
  return S.place(S.pi(), 3.5, m.vec(0.2, -2 + 1.75, 0))
end

--- The part of the curve `f` (proportion -> point) from 0 to `a`.
function IO.partial_curve(f, a, opts)
  opts = opts or {}
  local n = opts.samples or 200
  local k = math.max(1, floor(a * n))
  local pts = {}
  for i = 0, k do pts[#pts + 1] = f(a * i / k) end
  return m.VMobject(pts, { color = opts.color or m.YELLOW, stroke_width = opts.stroke_width or 2 })
end

return IO
