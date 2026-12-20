-- OtherResources (_2019/diffyq/part4/staging.py).
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series?" (DE4,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- Other Fourier series videos and a blog post (titled cards).
local m = require 'manim'

return function(scene)
  scene:section('Other resources', { source = 1421 })
  scene:clear()
  local thumbs = m.VGroup(m.ImageMobject('Mathologer', { caption = 'Fourier series video', aspect = 16 / 9, height = 3 }),
    m.ImageMobject('The Coding Train', { caption = 'Fourier series video', aspect = 16 / 9, height = 3 }))
  thumbs:arrange(m.RIGHT, m.LARGE_BUFF)
  thumbs:set_width(m.FRAME_WIDTH - 1)
  local names = { m.TexText('Mathologer'), m.TexText('The Coding Train') }
  for i = 1, 2 do
    names[i]:scale(1.5):next_to(thumbs[i], m.UP)
    thumbs[i]:add(names[i])
    scene:play(m.FadeInFromDown(names[i]), m.GrowFromCenter(thumbs[i]))
    scene:wait()
  end
  local url = m.TexText('www.jezzamon.com'):scale(1.5)
  url:move_to(m.RIGHT * (m.FRAME_WIDTH / 5))
  url:to_edge(m.UP)
  local target = thumbs:copy()
  target:arrange(m.DOWN, m.LARGE_BUFF)
  target:set_height(m.FRAME_HEIGHT - 2)
  target:to_edge(m.LEFT)
  scene:play(m.Transform(thumbs, target))
  scene:play(m.FadeInFromDown(url))
  scene:wait()
end
