-- IncreaseOrderOfApproximation (_2019/diffyq/part4/fourier_series_scenes.py).
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series?" (DE4,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- The approximation with more and more vectors, from 2 up to 250: the
-- drawn path closes in on the drawing (the doodle standing in for the
-- video's one-line portrait).
local m = require 'manim'
local C = require 'parts.common'
local S = require 'parts.shapes'
local floor = math.floor

return function(scene)
  scene:section('More vectors, better approximation', { source = 1298 })
  scene:clear()
  local fc = C.new(scene, { n_vectors = 250, slow_factor = 0.05, drawing_height = 6 })
  local path = C.get_path(fc, S.doodle(), { center = m.vec(0, -0.4, 0), height = 6 })
  local coefs = C.coefficients(fc, path)
  local vectors = fc:get_rotating_vectors({ coefficients = coefs })
  local circles = fc:get_circles(vectors)
  fc:set_decreasing_stroke_widths(circles)
  local n_tracker = m.ValueTracker(2)
  -- Only the first n vectors (and circles) show; the curve is their sum.
  for i = 1, 250 do
    local v, c = vectors[i], circles[i]
    local vb, cb = v.builder, c.builder
    v.builder = function(s)
      if i > floor(n_tracker:get_value()) then return nil end
      return vb(s)
    end
    c.builder = function(s)
      if i > floor(n_tracker:get_value()) then return nil end
      return cb(s)
    end
  end
  local freqs = vectors.freqs
  local curve_cache = {}
  local changing_path = m.always_redraw(function()
    local n = floor(n_tracker:get_value())
    if curve_cache.n ~= n then
      local pts = {}
      local center = fc.center_point
      for k = 0, 600 do
        local t = k / 600
        local x, y = center[1], center[2]
        for i = 1, n do
          local a = 2 * math.pi * freqs[i] * t
          local q = coefs[i]
          x, y = x + q[1] * math.cos(a) - q[2] * math.sin(a), y + q[1] * math.sin(a) + q[2] * math.cos(a)
        end
        pts[#pts + 1] = { x, y, 0 }
      end
      curve_cache = { n = n, mob = m.VMobject(pts, { color = m.YELLOW, stroke_width = 2 }) }
    end
    return curve_cache.mob
  end)
  local n_label = m.always_redraw(function()
    local g = m.VGroup(m.TexText('Approximation using'), m.Integer(floor(n_tracker:get_value()), { color = m.YELLOW }),
      m.TexText('vectors'))
    g:arrange(m.RIGHT, 0.2)
    return g:to_corner(m.UL)
  end)
  scene:add(n_label, changing_path, vectors, circles)
  scene:play(m.ChangeValue(n_tracker, 250, { rate_func = m.smooth }), { run_time = 10 })
  scene:wait(5)
end
