-- StoryWords: the start of Wigner's story.
--
-- Adapted from 3Blue1Brown's "Why pi is in the normal distribution (beyond
-- integral tricks)" (_2023/gauss_int/supplements.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'Two classmates', 11)
  local quote = m.TexText('``There is a story about', '\\\\', 'two friends who were', '\\\\',
    'classmates in high school...', { font_size = 75 })
  quote:to_corner(m.DL)
  quote:add_background_rectangle({ opacity = 0.8 })
  scene:play(m.FadeIn(quote, { lag_ratio = 0.1, run_time = 2 }))
  scene:wait()
  -- The quick question in the captions needs a little more room.
  scene:section('How can you know that?', { source = 40 })
  scene:wait(11)
end
