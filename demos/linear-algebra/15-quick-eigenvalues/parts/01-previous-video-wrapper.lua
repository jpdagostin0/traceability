-- PreviousVideoWrapper: the introduction to eigenvectors and eigenvalues, a
-- screen (the video thumbnail is a titled card here).
--
-- Adapted from 3Blue1Brown's "A quick trick for computing eigenvalues"
-- (_2021/quick_eigen.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'The introduction to eigenvalues', 8)
  scene:add(m.FullScreenRectangle({ stroke_width = 0, fill_color = m.GREY_E, fill_opacity = 1 }):scale(3))
  local screen = m.ScreenRectangle({ height = 6, fill_color = m.BLACK, fill_opacity = 1,
    stroke_color = m.BLUE, stroke_width = 3 })
  screen:to_edge(m.DOWN)
  local im = m.TexText('Eigenvectors and eigenvalues\\\\ \\textit{Essence of linear algebra, chapter 14}',
    { font_size = 40 })
  im:move_to(screen)
  local group = m.VGroup(screen, im)
  local title = m.Text('Introduction', { font_size = 48 })
  title:next_to(screen, m.UP, m.MED_LARGE_BUFF)
  scene:add(group)
  scene:play(m.Write(title))
  scene:wait(2)
  scene:play(m.FadeOut(title, { shift = m.UP }),
    group:animate():scale(7 / 6):move_to(m.ORIGIN))
  scene:wait()
end
