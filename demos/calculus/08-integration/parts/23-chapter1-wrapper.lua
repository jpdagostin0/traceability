-- Chapter1Wrapper: a frame for chapter 1, which first took this idea on.
--
-- Adapted from 3Blue1Brown's "Integration and the fundamental theorem of
-- calculus" (_2017/eoc/chapter8.py of github.com/3b1b/videos). CC BY-NC-SA
-- 4.0, see demos/LICENSE.
local m = require 'manim'
local W = require 'parts.wrapper'

return function(scene)
  scene:section('Back to chapter 1', { source = 563 })
  scene:clear()
  local title = m.TexText('Essence of calculus, chapter 1')
  title:to_edge(m.UP)
  local rect = m.Rectangle({ width = 16, height = 9, color = m.WHITE })
  rect:set_height(1.5 * m.FRAME_HEIGHT / 2)
  rect:next_to(title, m.DOWN)
  scene:add(title)
  scene:play(m.Create(rect))
  -- The video shows chapter 1's closing picture in the screen.
  scene:play(m.FadeIn(W.into(W.chapter1_still(), rect)))
  scene:wait(2)
end
