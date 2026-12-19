-- TryWithCos: what about cos(theta)?
--
-- Adapted from 3Blue1Brown's "Derivative formulas through geometry"
-- (_2017/eoc/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('What about cosine?', { source = 1004 })
  scene:clear()
  local words = m.TexText('What about $\\cos(\\theta)$?')
  words:set_color(m.YELLOW)
  scene:play(m.Write(words))
  scene:wait()
end
