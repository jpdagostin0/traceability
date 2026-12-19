-- The function: a two-dimensional input (t, s) and a three-dimensional
-- output vector of cosines and sines.
--
-- The video is Grant Sanderson's Khan Academy lesson, drawn on a blackboard
-- and in a 3D grapher; 3b1b/videos has no Scene class for it, so this part
-- is built from the captions in the manim style of the rest of the port.
--
-- Adapted from Grant Sanderson's "Parametric surfaces" (Multivariable
-- calculus, Khan Academy). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local S = require 'parts.surface'

return function(scene)
  scene:section('A two-input, three-output function', { source = 0 })
  scene:clear()
  scene:set_camera_orientation(S.FLAT_VIEW)

  local formula = S.formula({ at = { 0, 0.6, 0 } })
  scene:play(m.Write(formula, { run_time = 2 }))

  scene:section('Two coordinates in', { source = 2 })
  local input_box = m.SurroundingRectangle(formula.lhs, { color = m.YELLOW, buff = 0.12 })
  input_box:fix_in_frame()
  local input_words = S.note('\\text{two-dimensional input}')
  input_words:set_color(m.YELLOW)
  input_words:next_to(input_box, m.DOWN, 0.35)
  input_words:shift(m.DOWN * 1.2)
  scene:play(m.Create(input_box), m.FadeIn(input_words))
  scene:wait(2)

  scene:section('A vector out', { source = 6 })
  local output_box = m.SurroundingRectangle(formula.matrix, { color = m.TEAL, buff = 0.12 })
  output_box:fix_in_frame()
  local output_words = S.note('\\text{three-dimensional output}')
  output_words:set_color(m.TEAL)
  output_words:next_to(output_box, m.DOWN, 0.35)
  scene:play(m.Create(output_box), m.FadeIn(output_words))
  scene:wait(3)

  scene:section('Cosines and sines', { source = 12 })
  for i = 1, 3 do
    scene:play(m.Indicate(formula.rows[i], { color = m.YELLOW, run_time = 1.2 }))
  end
  scene:wait(1)
  scene:play(m.FadeOut(input_box), m.FadeOut(input_words), m.FadeOut(output_box), m.FadeOut(output_words))
  scene:wait(1)
end
