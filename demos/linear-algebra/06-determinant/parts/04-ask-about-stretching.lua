-- AskAboutStretching: exactly how much are things stretched?
--
-- Adapted from 3Blue1Brown's "The determinant" (_2016/eola/chapter5.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('How much stretching?', { source = 31 })
  scene:setup_linear_transformation()
  local words = C.boxed(m.TexText('Exactly how much are \\\\ things being stretched?'), m.YELLOW)
  words:to_corner(m.UR)
  scene:add_foreground_mobject(words)
  scene:remove(words)
  scene:apply_transposed_matrix({ { 2, 1 }, { -1, 3 } }, { added_anims = { m.Write(words) } })
  scene:wait()
end
