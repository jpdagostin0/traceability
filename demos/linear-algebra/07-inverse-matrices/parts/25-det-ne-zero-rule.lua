-- DetNEZeroRule: a nonzero determinant means A inverse exists.
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (_2016/eola/chapter6.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Inverse exists', { source = 375 })
  scene:clear()
  local text = m.Tex('\\det(A) \\ne 0')
  text:shift(m.UP * 2)
  local A_inv = m.TexText('$A^{-1}$ exists')
  A_inv:shift(m.DOWN)
  local arrow = m.Arrow(text:get_bottom(), A_inv:get_top(), { color = m.YELLOW_C })  -- 2016 Arrow default
  scene:play(m.Write(text))
  scene:wait()
  scene:play(m.ShowCreation(arrow))
  scene:play(m.Write(A_inv, { run_time = 1 }))
  scene:wait()
end
