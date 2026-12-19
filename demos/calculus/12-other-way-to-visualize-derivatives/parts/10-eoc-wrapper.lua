-- EoCWrapper: the "Essence of calculus" title.
--
-- Adapted from 3Blue1Brown's "The other way to visualize derivatives"
-- (_2018/alt_calc.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Essence of calculus', { source = 137 })
  scene:clear()
  local title = m.Title('Essence of calculus')
  scene:play(m.Write(title))
  scene:wait()
end
