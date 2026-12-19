-- ClosingStoryWords: the end of the story (StoryWords with another quote).
--
-- Adapted from 3Blue1Brown's "Why pi is in the normal distribution (beyond
-- integral tricks)" (_2023/gauss_int/supplements.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'Nothing to do with circles', 54)
  local quote = m.TexText('...surely the population has', '\\\\', 'nothing to do with the', '\\\\',
    'circumference of the circle!\'\'', { font_size = 75 })
  quote:to_corner(m.DL)
  scene:play(m.FadeIn(quote, { lag_ratio = 0.1, run_time = 2 }))
  scene:wait()
end
