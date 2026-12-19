-- ThisSquareTellsEverything: the unit square gives everything you need.
--
-- Adapted from 3Blue1Brown's "The determinant" (_2016/eola/chapter5.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('This square tells everything', { source = 106 })
  scene:setup_linear_transformation()
  scene:add_unit_square()
  local words = C.boxed(m.TexText('This square gives you \\\\ everything you need.'), m.YELLOW)
  words:to_corner(m.UR)
  local arrow = m.Arrow(words:get_bottom(), scene.square:get_right(), { color = m.WHITE })
  scene:play(m.Write(words, { run_time = 2 }))
  scene:play(m.Create(arrow))
  scene:add_foreground_mobject(words, arrow)
  scene:wait()
  scene:apply_transposed_matrix({ { 1.5, -0.5 }, { 1, 1.5 } })
  scene:wait()
end
