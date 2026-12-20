-- DemonstrateAddingArrows (_2019/diffyq/part4/fourier_series_scenes.py).
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series?" (DE4,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- The top row's vectors come down into the plane and add up tip to tail,
-- then more of the chain (a left arrow's coefficients) is drawn in.
local m = require 'manim'
local C = require 'parts.common'
local S = require 'parts.shapes'

return function(scene)
  scene:section('Adding vectors tip to tail', { source = 846 })
  scene:clear()
  local fc = C.new(scene, { n_vectors = 101, max_circle_stroke_width = 1, top_row_copy_scale_factor = 0.6,
    slow_factor = 0.1, parametric_function_step_size = 0.1 })
  C.setup_plane(fc)
  fc.plane:set_stroke(nil, 1)
  local path = S.place(S.left_arrow(), 3.5, m.vec(0, -3 + 0.8, 0))
  local coefs = C.coefficients(fc, path)
  local vectors = fc:get_rotating_vectors({ coefficients = coefs })
  local circles = fc:get_circles(vectors)
  fc.vector_clock:suspend_updating()
  local top_row = C.get_top_row(fc, vectors, circles)
  scene:add(top_row)
  -- Static copies of the chain, transformed in from the top row.
  local arrows, tops = {}, {}
  for i = 1, 25 do
    local a, b = vectors:get_start_and_end(i)
    arrows[i] = m.Arrow(a, b, { buff = 0, stroke_width = 6, max_tip_length_to_length_ratio = 0.35, tip_length = 0.35 })
  end
  local anims1 = {}
  for i, v in ipairs(top_row.vectors.submobjects) do
    local a, b = vectors:get_start_and_end(i)
    local c = v.center_point
    local sf = fc.top_row_copy_scale_factor
    local copy = m.Arrow(c, c + (b - a) * sf, { buff = 0 })
    anims1[#anims1 + 1] = m.Transform(copy, arrows[i])
    tops[i] = true
  end
  anims1[#anims1 + 1] = { lag_ratio = 0.2, run_time = 2 }
  scene:play(m.LaggedStart(unpack(anims1)))
  local anims2 = {}
  for i = #top_row.vectors.submobjects + 1, 25 do anims2[#anims2 + 1] = m.Create(arrows[i]) end
  anims2[#anims2 + 1] = { lag_ratio = 0.1, run_time = 3 }
  scene:play(m.LaggedStart(unpack(anims2)))
end
