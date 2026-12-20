-- Blackboard: the Jacobian determinant measures how much a function, seen
-- as a transformation, stretches or squishes areas in a small neighbourhood
-- of a point. No manim source (the video's handwriting): rebuilt from the
-- captions.
--
-- Adapted from 3Blue1Brown's (Grant Sanderson's) "The Jacobian determinant"
-- for Khan Academy. CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local B = require 'parts.board'

return function(scene)
  scene:section('A local area factor', { source = 504 })
  scene:clear()
  local det = B.ctx.det_function
  det:move_to({ 0, 1.6, 0 })
  scene:play(m.FadeIn(det))
  local values = m.VGroup(
    B.tex('\\det J(-2, 1) \\approx 1.227', m.YELLOW),
    B.tex('\\det J(0, 1) \\approx 0.46', m.YELLOW))
  values:arrange(m.DOWN, 0.5)
  values:next_to(det, m.DOWN, 0.8)
  scene:play(m.FadeIn(values))

  scene:section('Stretch or squish a neighbourhood?', { source = 514 })
  local words = m.TexText('How much do areas change', 'near a point?',
    { font_size = 44, arg_separator = ' ' })
  words:arrange(m.DOWN, 0.2)
  words:next_to(values, m.DOWN, 0.8)
  scene:wait(4)
  B.write(scene, 2, words)
  scene:section('See you next video', { source = 530.16 })
  scene:wait(2.4)
end
