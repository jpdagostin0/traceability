-- ShowComments: viewers asking for this topic (an empty class in the source: a titled card for the comment screenshots).
--
-- Adapted from 3Blue1Brown's "Eigenvectors and eigenvalues" (_2016/eola/chapter10.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Viewer comments', { source = 33 })
  scene:clear()
  local card = m.ImageMobject('Viewer comments', { height = 5, aspect = 16 / 9,
    caption = 'Comments asking to see eigenvectors visualized' })
  scene:play(m.FadeIn(card))
  scene:wait(4.4)
  scene:play(m.FadeOut(card))
end
