-- RealValuedFunctionFourierSeries (_2019/diffyq/part4/fourier_series_scenes.py).
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series?" (DE4,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- The pi flattened onto the real line: its vectors come in mirror pairs,
-- frequencies n and -n of equal length, and each pair stays on the line,
-- oscillating like a cosine; their x positions fall away as graphs.
local m = require 'manim'
local C = require 'parts.common'
local S = require 'parts.shapes'
local PFS = require 'parts.26-pi-fourier-series'

return function(scene)
  scene:section('A boring one-dimensional drawing', { source = 686 })
  local fc = PFS.setup(scene, { start_drawn = true })
  local vectors, circles, top_row = fc.vectors, fc.circles, fc.top_row

  -- flatten_path
  local y0 = fc.plane:n2p(0)[2]
  local flat = S.flatten(fc.path_points, y0)
  local new_coefs = C.coefficients(fc, flat)
  fc.vector_clock:set_value(10)
  fc.vector_clock:suspend_updating()
  scene:play(vectors:morph_to(new_coefs), m.FadeOut(fc.drawn_path), { run_time = 3 })
  local drawn = fc:get_drawn_path(vectors)
  scene:add(drawn)
  fc.vector_clock:resume_updating()
  fc:run_one_cycle()

  -- focus_on_vector_pair
  scene:section('Frequencies 1 and -1 pair up', { source = 700 })
  local function rects_for(i1, i2)
    local g = m.VGroup()
    for _, i in ipairs({ i1, i2 }) do
      g:add(m.SurroundingRectangle(m.VGroup(top_row.circles[i], top_row.labels[i]), { color = m.GREY_B, stroke_width = 2 }))
    end
    return g
  end
  local rects1, rects2, rects3 = rects_for(2, 3), rects_for(4, 5), rects_for(6, 7)
  local function opacity_anim(i1, i2, value)
    local anims = {}
    for i = i1, i2 do
      anims[#anims + 1] = vectors[i]:animate():set_opacity(value)
      anims[#anims + 1] = circles[i]:animate():set_stroke(nil, nil, value)
    end
    return m.AnimationGroup(unpack(anims))
  end
  scene:play(m.FadeOut(drawn), opacity_anim(4, #vectors.submobjects, 0), m.Create(rects1, { lag_ratio = 0.3 }))
  local trace3 = C.falling_tracing(fc, vectors, 3, m.GREEN)
  scene:add(trace3)
  for _ = 1, 2 do fc:run_one_cycle() end

  scene:section('Then 2 and -2', { source = 724 })
  scene:play(opacity_anim(4, 5, 1), opacity_anim(1, 3, 0.25), m.ReplacementTransform(rects1, rects2))
  trace3.width:set_value(1)
  local trace5 = C.falling_tracing(fc, vectors, 5, m.YELLOW)
  scene:add(trace5)
  scene:wait(9)

  scene:section('Pairs of opposite rotations', { source = 734 })
  scene:play(opacity_anim(6, 7, 1), opacity_anim(4, 5, 0.25), m.ReplacementTransform(rects2, rects3))
  trace5.width:set_value(1)
  local trace7 = C.falling_tracing(fc, vectors, 7, m.TEAL)
  scene:add(trace7)
  fc:run_one_cycle()
  scene:wait(9)
end
