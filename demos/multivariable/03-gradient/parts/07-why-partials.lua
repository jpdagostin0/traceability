-- Why should a vector of partial derivatives point in the direction of
-- steepest ascent? Not obvious yet: it takes the directional derivative,
-- the next video.
--
-- No source class: the video stays on the last graph with its board (the
-- vector of partials) and the note "direction of steepest ascent"; the
-- question is the link between the two.
-- Adapted from 3Blue1Brown's multivariable calculus lessons for Khan
-- Academy ("Gradient and graphs"). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  local B = C.B
  scene:section('Why the partials?', { source = 341 })
  scene:play(m.Indicate(B.partials))
  scene:wait(1)
  scene:play(m.Indicate(C.note))
  local link = m.Arrow(B.partials:get_right() + m.RIGHT * 0.1, C.note:get_left() + m.LEFT * 0.1,
    { buff = 0.1, color = m.WHITE, stroke_width = 3 })
  link:fix_in_frame()
  local q = m.Tex('?', { font_size = 60, color = m.YELLOW })
  q:next_to(link:get_center(), m.UP, 0.15)
  q:fix_in_frame()
  scene:play(m.GrowArrow(link), m.Write(q))
  scene:wait(8)

  -- 5:52, "ultimately it will", but it is not obvious at first.
  scene:section('Not obvious at first', { source = 352 })
  scene:play(m.Indicate(q, { scale_factor = 1.5 }))
  scene:wait(10)

  -- 6:04, it takes the directional derivative.
  scene:section('Next: the directional derivative', { source = 364 })
  scene:play(m.FadeOut(link), m.FadeOut(q), { run_time = 1.5 })
  scene:wait(3)
end
