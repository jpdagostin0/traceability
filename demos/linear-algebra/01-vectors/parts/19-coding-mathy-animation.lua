-- CodingMathyAnimation: the class is empty in the source (the video shows
-- footage of animation code here); a titled card stands in for it.
--
-- Adapted from 3Blue1Brown's "Vectors" (_2016/eola/chapter1.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Coding mathy animations', { source = 552 })
  scene:clear()
  local card = m.ImageMobject('Coding mathy animations', { height = 4, aspect = 16 / 9,
    caption = 'footage of animation code (not ported)' })
  scene:play(m.FadeIn(card))
  scene:wait(13)
  scene:play(m.FadeOut(card))
end
