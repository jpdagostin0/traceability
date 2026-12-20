-- RecommendChapter3: a screen for a clip of chapter 3 (the clip itself is
-- a titled card).
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Watch chapter 3', { source = 283 })
  scene:clear()
  local title = m.TexText("Definitely watch Chapter 3 \\\\ if you haven't already")
  title:to_edge(m.UP)
  local rect = m.Rectangle({ width = 16, height = 9, color = m.BLUE })
  rect:set_height(6)
  rect:next_to(title, m.DOWN)
  local card = m.TexText('Chapter 3: Linear transformations and matrices', { font_size = 32, color = m.GREY_B })
  card:move_to(rect)
  scene:add(title)
  scene:play(m.ShowCreation(rect), m.FadeIn(card))
  scene:wait()
end
