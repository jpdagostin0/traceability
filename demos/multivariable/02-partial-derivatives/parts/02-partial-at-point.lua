-- PartialAtPoint (built from the captions; no manim source): the question,
-- the partial derivative of f with respect to x at (-1, 1).
--
-- Adapted from 3Blue1Brown's "Partial derivatives and graphs" (Grant
-- Sanderson for Khan Academy's multivariable calculus). CC BY-NC-SA 4.0,
-- see demos/LICENSE.
local m = require 'manim'
local G = require 'parts.graph'

return function(scene)
  scene:section('The partial derivative with respect to x', { source = 20 })
  -- Green, under the formula on the left, as the video writes it.
  G.question = G.hud('{\\partial f \\over \\partial x}', '(-1, 1)', { font_size = G.WORK_SIZE, color = G.X_WORK })
  G.question:next_to(G.formula_mob, m.DOWN, 0.35, m.LEFT)
  scene:move_camera(G.camera_right(1.6, { run_time = 2, added_anims = { m.Write(G.question[1], { run_time = 1.5 }) } }))
  scene:wait(5)
  scene:play(m.Write(G.question[2]))
  scene:play(m.Indicate(G.question, { run_time = 1.5 }))
end
