-- UHatIsTransformInDisguise: u-hat is secretly a transform in disguise.
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('A transform in disguise', { source = 629 })
  scene:clear()
  local u_tex = '$\\hat{\\textbf{u}}$'
  local words = m.TexText(u_tex, 'is secretly a \\\\', 'transform', 'in disguise', { arg_separator = ' ' })
  words[1]:set_color(m.YELLOW)
  words[3]:set_color(m.BLUE)
  words:scale(2)
  if words:get_width() > m.FRAME_WIDTH - 1 then words:set_width(m.FRAME_WIDTH - 1) end
  scene:play(m.Write(words))
  scene:wait()
end
