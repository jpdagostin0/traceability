-- ComplexFourierSeriesExample (_2019/diffyq/part4/fourier_series_scenes.py).
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series?" (DE4,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- The opening: 200 rotating vectors draw an eighth note, the first seven
-- turn on their own in a row along the top, the title comes in, each of
-- those seven is circled in turn, and the chain moves over to a gear.
local m = require 'manim'
local C = require 'parts.common'
local S = require 'parts.shapes'

return function(scene)
  scene:section('Rotating vectors draw an eighth note', { source = 0 })
  scene:clear()
  local fc = C.new(scene, { n_vectors = 200, slow_factor = 0.1 })
  local path = C.get_path(fc, S.eighth_note())
  local vectors, circles = C.add_vectors_circles_path(fc, path)
  local top_row = C.add_top_row(fc, vectors, circles, 3)

  -- write_title
  local title = m.TexText('Complex\\\\Fourier series'):scale(1.5)
  title:to_edge(m.LEFT)
  title:set_y(-1)
  scene:wait(11)
  scene:play(m.FadeInFromDown(title))
  scene:wait(2)

  -- highlight_vectors_one_by_one
  scene:section('Each vector of the top row', { source = 14 })
  local labels = top_row.labels
  local next_anims = {}
  for i = 1, #top_row.circles.submobjects do
    local circle = top_row.circles[i]
    local label = labels[i]
    local color, width = circle.stroke_color, circle.stroke_width
    local rect = m.SurroundingRectangle(label, { color = m.PINK })
    local anims = { circle:animate():set_stroke(m.RED, 3), m.FadeIn(rect) }
    for _, a in ipairs(next_anims) do anims[#anims + 1] = a end
    scene:play(unpack(anims))
    scene:wait()
    next_anims = { circle:animate():set_stroke(color, width), m.FadeOut(rect) }
  end
  scene:play(unpack(next_anims))

  -- change_shape: the vectors move over to a gear's coefficients.
  scene:section('The same vectors draw a gear', { source = 29 })
  local gear = C.get_path(fc, S.gear(), { height = 4 })
  for i = 2, #gear, 3 do gear[i] = gear[i] + 0.5 end
  local new_coefs = fc:get_coefficients_of_path(gear)
  fc.vector_clock:suspend_updating()
  scene:play(vectors:morph_to(new_coefs), m.FadeOut(fc.drawn_path), { run_time = 3 })
  local new_drawn = fc:get_drawn_path(vectors)
  scene:add(new_drawn)
  fc.vector_clock:set_value(0)
  fc.vector_clock:resume_updating()
  fc.drawn_path = new_drawn
  scene:wait(5)
end
