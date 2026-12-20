-- DirectlyUseful: the 3D volume is directly useful for the 2D area.
--
-- Adapted from 3Blue1Brown's "Why pi is in the normal distribution (beyond
-- integral tricks)" (_2023/gauss_int/supplements.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- The two screens show titled cards for the 2D and 3D graphs.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'Directly useful', 559)
  scene:add(m.FullScreenRectangle({ fill_color = m.GREY_E, fill_opacity = 1, stroke_width = 0 }))
  local rects = m.VGroup()
  for _, title in ipairs({ 'The 2D bell curve', 'The 3D bell surface' }) do
    local screen = m.ScreenRectangle({ color = m.WHITE, stroke_width = 2, fill_color = m.BLACK, fill_opacity = 1 })
    local label = m.Text(title, { font_size = 36, color = m.GREY_B })
    rects:add(m.VGroup(screen, label))
  end
  rects:arrange(m.RIGHT, m.LARGE_BUFF)
  rects:set_width(m.FRAME_WIDTH - 1)
  rects:to_edge(m.DOWN, 1.5)
  for i = 1, 2 do rects[i][2]:move_to(rects[i][1]) end
  scene:add(rects)
  local arrow = m.CurvedArrow(rects[2]:get_top(), rects[1]:get_top(), { buff = 0.25, angle = 0.5 * math.pi })
  local words = m.Text('Directly useful')
  words:next_to(arrow, m.UP)
  scene:play(m.Create(arrow), m.FadeIn(words, { lag_ratio = 0.1 }))
  scene:wait()
end
