-- LastVideoFrame: the previous video, on the central limit theorem.
--
-- Adapted from 3Blue1Brown's "Why pi is in the normal distribution (beyond
-- integral tricks)" (_2023/gauss_int/supplements.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'Last video', 127)
  scene:add(m.FullScreenRectangle({ fill_color = m.GREY_E, fill_opacity = 1, stroke_width = 0 }))
  local screen = m.ScreenRectangle({ height = 6.5, fill_color = m.BLACK, fill_opacity = 1, stroke_width = 0 })
  screen:to_edge(m.DOWN, m.MED_SMALL_BUFF)
  local outline = screen:copy():set_stroke(m.BLUE_D, 2)
  scene:add(screen)
  local top = m.vec(0, m.FRAME_HEIGHT / 2, 0)
  local titles = {}
  for i, t in ipairs({ 'Central Limit Theorem', 'Normal Distribution', 'Normal Distribution (aka a Gaussian)' }) do
    titles[i] = m.Text(t):scale(56 / 48)
    titles[i]:move_to((screen:get_top() + top) / 2)
  end
  scene:add(titles[1])
  scene:play(m.Create(outline, { run_time = 3 }))
  scene:wait(2)
  scene:play(m.FadeOut(titles[1], { shift = m.UP }), m.FadeIn(titles[2], { shift = m.UP }))
  scene:wait()
  scene:play(m.ReplacementTransform(titles[2], titles[3]))
  scene:wait(3)
end
