-- GraphsNotTheOnlyWay (built from the captions; no manim source): rise over
-- run of a nudge is one reading of the ratio; graphs are handy for two
-- inputs and one output, but they are not the only way to think about it.
-- The video holds its last view of the slice and the board.
--
-- Adapted from 3Blue1Brown's "Partial derivatives and graphs" (Grant
-- Sanderson for Khan Academy's multivariable calculus). CC BY-NC-SA 4.0,
-- see demos/LICENSE.
local m = require 'manim'
local G = require 'parts.graph'

return function(scene)
  scene:section('One way to read the ratio', { source = 387 })
  scene:play(m.Indicate(G.py_question, { run_time = 1.5 }))
  scene:wait(2)
  scene:play(m.FadeOut(G.y_nudge), { run_time = 1.5 })

  scene:section('Graphs are useful, not the only way', { source = 397 })
  scene:play(m.Indicate(G.y_tangent, { color = m.YELLOW, run_time = 1.5 }))
  scene:wait(11)
  scene:play(m.Indicate(G.x_curve, { color = m.YELLOW, run_time = 1.5 }))

  scene:section('See you next video', { source = 409 })
  scene:play(m.Indicate(G.dot, { scale_factor = 1.8, run_time = 1.5 }))
  scene:wait(3.5)
end
