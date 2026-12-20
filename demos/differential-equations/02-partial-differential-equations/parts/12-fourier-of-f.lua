-- A FourierOfPiSymbol scene (_2019/diffyq/part2/fourier_series.py) drawing
-- a lowercase f: 100 rotating vectors, added tip to tail, trace the shape.
--
-- Adapted from 3Blue1Brown's "But what is a partial differential
-- equation? | DE2" (github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
--
-- manim takes the f's outline from TeX; the script has no glyph outlines,
-- so the target is the f's pen stroke traced there and back (a closed path).
local m = require 'manim'
local C = require 'parts.common'
local F = require 'parts.fourier'

local function f_shape()
  local pts = {}
  local function add(x, y) pts[#pts + 1] = { x, y } end
  local function hook(from, to, step)
    for a = from, to, step do add(0.8 + 0.8 * math.cos(a * C.DEG), 1.6 + 0.8 * math.sin(a * C.DEG)) end
  end
  for y = -3.2, 1.6, 0.4 do add(-0.05 * (y + 3.2) * (y < -2.4 and 1 or 0), y) end
  hook(180, 30, -10)
  hook(30, 180, 10)
  add(0, 1.2)
  add(0, 0.9)
  for x = 0, -0.8, -0.2 do add(x, 0.9) end
  for x = -0.8, 0.9, 0.2 do add(x, 0.9) end
  for x = 0.9, 0, -0.2 do add(x, 0.9) end
  for y = 0.9, -3.0, -0.4 do add(0, y) end
  for _, p in ipairs(pts) do p[1], p[2] = 1.1 * p[1] - 0.1, 1.1 * p[2] + 0.4 end
  return pts
end

return function(scene)
  C.start(scene, 'A hundred circles draw an f', 142)
  local shape = f_shape()
  local freqs = F.freqs(100)
  local coefs = F.coefficients(shape, freqs)
  local samples = F.path_points(coefs, freqs, m.ORIGIN, 1000)
  local target = {}
  for i, p in ipairs(shape) do target[i] = m.vec(p[1], p[2], 0) end
  target[#target + 1] = target[1]
  local path = m.VMobject(target, { color = m.WHITE, stroke_width = 1 })

  local clock = m.ValueTracker(0)
  local drawing = m.always_redraw(function()
    local t = clock:get_value()
    local vectors, circles = F.vectors_and_circles(coefs, freqs, t, m.ORIGIN,
      { decreasing = true, max_circle_stroke_width = 1, vector_width = 2 })
    return m.VGroup(F.drawn_path(samples, t, { traced = true }), circles, vectors)
  end)
  scene:add(path, drawing)
  -- slow_factor 0.1: one turn every 10 seconds.
  local seconds = 52
  scene:play(m.ChangeValue(clock, seconds / 10, { run_time = seconds, rate_func = m.linear }))
end
