-- Shared pieces of the Herschel-Maxwell scenes (herschel.py): the plane and
-- dartboard of TwoDGaussianAsADistribution, twinkling random darts, the
-- t2c colours, and a seeded normal sampler (the scene must be the same on
-- every load, so no math.random).
--
-- Adapted from 3Blue1Brown's "Why pi is in the normal distribution (beyond
-- integral tricks)" (_2023/gauss_int/herschel.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local sin, cos, sqrt, log, PI, TAU = math.sin, math.cos, math.sqrt, math.log, math.pi, 2 * math.pi
local H = {}

--- herschel.py's t2c: x blue, y yellow, r and c and sigma red.
H.T2C = { ['{x}'] = '#58C4DD', ['{y}'] = '#FFFF00', ['{r}'] = '#FC6255', ['{c}'] = '#FC6255',
  ['{\\sigma}'] = '#FC6255' }

--- One Tex with the t2c colours.
function H.tex(tex, opts) return C.ctex(tex, opts, H.T2C) end

--- A seeded generator of standard normal samples (Box-Muller on an LCG).
function H.normals(seed)
  local state = seed or 1
  local function uniform()
    state = (1103515245 * state + 12345) % 2147483648
    return (state + 0.5) / 2147483648
  end
  local spare
  return function(sigma)
    sigma = sigma or 1
    if spare then
      local s = spare
      spare = nil
      return s * sigma
    end
    local u, v = uniform(), uniform()
    local r = sqrt(-2 * log(u))
    spare = r * sin(TAU * v)
    return r * cos(TAU * v) * sigma
  end, uniform
end

--- get_plane: a plane over [-2, 2]^2, 7 tall, at the bottom, labelled x, y.
function H.get_plane()
  local plane = m.NumberPlane({ x_range = { -2, 2, 1 }, y_range = { -2, 2, 1 }, width = 7, height = 7,
    background_line_style = { stroke_color = m.GREY, stroke_width = 1, stroke_opacity = 1 } })
  plane:to_edge(m.DOWN, 0.25)
  plane:add(m.Tex('x'):next_to(plane.x_axis:get_right(), m.RIGHT, m.SMALL_BUFF))
  plane:add(m.Tex('y'):next_to(plane.y_axis:get_top(), m.UP, m.SMALL_BUFF))
  return plane
end

--- An annular sector of the board: radii r0..r1, angles a0..a1.
local function sector(center, r0, r1, a0, a1, color)
  local pts, n = {}, 6
  for i = 0, n do
    local a = a0 + (a1 - a0) * i / n
    pts[#pts + 1] = center + m.vec(r1 * cos(a), r1 * sin(a), 0)
  end
  for i = n, 0, -1 do
    local a = a0 + (a1 - a0) * i / n
    pts[#pts + 1] = center + m.vec(r0 * cos(a), r0 * sin(a), 0)
  end
  return m.Polygon(unpack(pts)):set_stroke(nil, 0):set_fill(color, 1)
end

--- manimgl's Dartboard, matched to the plane's axes: 20 sectors of dark and
--- light singles, red/green doubles and trebles, and the bulls.
function H.get_dartboard(plane, opacity)
  local center = plane:c2p(0, 0)
  local R = (plane:c2p(2, 0) - center)[1]
  local board = m.VGroup()
  local dark, light = m.interpolate_color(m.BLACK, m.GREY_E, 0.5), m.interpolate_color(m.GREY_B, m.WHITE, 0.3)
  local rings = { { 0.16, 0.58, 'single' }, { 0.58, 0.63, 'treble' }, { 0.63, 0.95, 'single' }, { 0.95, 1.0, 'double' } }
  for k = 0, 19 do
    local a0 = (k - 0.5) * TAU / 20 + PI / 2
    local a1 = a0 + TAU / 20
    for _, ring in ipairs(rings) do
      local color
      if ring[3] == 'single' then color = k % 2 == 0 and dark or light
      else color = k % 2 == 0 and m.RED_E or m.GREEN_E end
      board:add(sector(center, ring[1] * R, ring[2] * R, a0, a1, color))
    end
  end
  board:add(m.Circle({ radius = 0.16 * R, color = m.GREEN_E, fill_color = m.GREEN_E, fill_opacity = 1, stroke_width = 0 }):move_to(center))
  board:add(m.Circle({ radius = 0.0635 * R, color = m.RED_E, fill_color = m.RED_E, fill_opacity = 1, stroke_width = 0 }):move_to(center))
  board:set_opacity(opacity or 0.75)
  return board
end

--- add_random_points_anim: `n` darts, coordinates normal with spread 0.5,
--- each glowing in and out in turn over `run_time` (an updater animation to
--- play alongside others).
function H.twinkle(plane, n, run_time, seed)
  local normal = H.normals(seed or 7)
  local dots = m.VGroup()
  for _ = 1, n do
    local x, y = normal(0.5), normal(0.5)
    dots:add(m.Dot(plane:c2p(x, y), { color = m.YELLOW, radius = 0.06 }))
    dots:add(m.Dot(plane:c2p(x, y), { color = m.YELLOW, radius = 0.15, opacity = 0.25 }))
  end
  dots:set_opacity(0)
  local width = 10 / n -- each dart is lit for a tenth of the run, ten at a time
  return m.UpdateFromAlphaFunc(dots, function(g, alpha)
    for i = 1, n do
      local t0 = (i - 1) / n * (1 - width)
      local t = (alpha - t0) / width
      local o = (t > 0 and t < 1) and (t < 0.5 and 2 * t or 2 - 2 * t) or 0
      g[2 * i - 1]:set_opacity(o)
      g[2 * i]:set_opacity(0.3 * o)
    end
  end, { run_time = run_time, rate_func = m.linear })
end

return H
