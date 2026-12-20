-- FourierSeriesIntroBackground20 (_2019/diffyq/part2/fourier_series.py):
-- 20 circles at odd frequencies with radii 1.5 / k, the path of their sum,
-- and its height drawn out as a wave to the right (a square wave forming).
--
-- Adapted from 3Blue1Brown's "But what is a partial differential
-- equation? | DE2" (github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local F = require 'parts.fourier'

return function(scene)
  C.start(scene, 'Circles and a square wave', 195)
  local n, big_radius, center = 20, 1.5, m.vec(-4, 0, 0)
  local freqs, coefs = {}, {}
  for i = 1, n do
    local k = 2 * i - 1
    freqs[i], coefs[i] = k, { big_radius / k, 0 }
  end
  local samples = F.path_points(coefs, freqs, center, 600)
  local left_x, shift_rate = 1, 5
  local clock = m.ValueTracker(0)
  local drawing = m.always_redraw(function()
    local t = clock:get_value()
    local vectors, circles, tip = F.vectors_and_circles(coefs, freqs, t, center, { max_circle_stroke_width = 2 })
    -- The wave: heights of the sum over the last two turns, newest at left_x.
    local pts = {}
    for k = 0, 200 do
      local s = t - 2 * k / 200
      if s < 0 then break end
      local tips = F.tips(coefs, freqs, s, center)
      pts[#pts + 1] = m.vec(left_x + shift_rate * (t - s), tips[#tips][2], 0)
    end
    local g = m.VGroup(F.drawn_path(samples, t), circles, vectors)
    if #pts >= 2 then g:add(m.VMobject(pts, { color = m.PINK, stroke_width = 3 })) end
    g:add(m.DashedLine(m.vec(tip[1], tip[2], 0), m.vec(left_x, tip[2], 0), { stroke_width = 1, dash_length = 0.025 }))
    return g
  end)
  scene:add(drawing)
  -- slow_factor 0.25: a turn every 4 seconds.
  local seconds = 13.5
  scene:play(m.ChangeValue(clock, seconds / 4, { run_time = seconds, rate_func = m.linear }))
end
