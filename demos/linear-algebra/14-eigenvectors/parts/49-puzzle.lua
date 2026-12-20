-- The puzzle left on screen at the end of the video (not in the source file: a titled card).
--
-- Adapted from 3Blue1Brown's "Eigenvectors and eigenvalues" (_2016/eola/chapter10.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('A puzzle', { source = 989 })
  scene:clear()
  local card = m.ImageMobject('Puzzle', { height = 5, aspect = 16 / 9,
    caption = 'Eigenbases in action: the prompt shown on screen in the video' })
  scene:play(m.FadeIn(card))
  -- The first caption here is long: this stretch runs longer than the video's.
  scene:wait(5.6)
  scene:section('The prompt', { source = 994.5 })
  scene:wait(3)
  scene:play(m.FadeOut(card))
end
