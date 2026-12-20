-- ImagineYouDontKnowThis: forget that the dot product is about projection.
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section("Imagine you don't know this", { source = 442 })
  scene:clear()
  local words = m.TexText("Imagine you don't know this")
  words:set_color(m.RED)
  words:scale(1.5)
  scene:play(m.Write(words))
  scene:wait()
end
