-- NameUnitCircle: the words "Unit circle".
--
-- Adapted from 3Blue1Brown's "Derivative formulas through geometry"
-- (_2017/eoc/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('The unit circle', { source = 768 })
  scene:clear()
  local words = m.TexText('Unit circle')
  words:scale(2)
  words:set_color(m.BLUE)
  scene:play(m.Write(words))
  scene:wait()
end
