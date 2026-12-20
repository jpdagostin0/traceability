-- ImplicationPIP: the defining property and the classic proof: one implies the other.
--
-- Adapted from 3Blue1Brown's "Why pi is in the normal distribution (beyond
-- integral tricks)" (_2023/gauss_int/supplements.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
--
-- The two screens hold other footage in the video: titled cards here.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'Less out of the blue', 1328)
  scene:add(m.FullScreenRectangle({ fill_color = m.GREY_E, fill_opacity = 1, stroke_width = 0 }))
  local screens = m.VGroup()
  for _, title in ipairs({ 'Herschel-Maxwell derivation', 'The volume trick' }) do
    local screen = m.ScreenRectangle({ height = 0.45 * m.FRAME_HEIGHT, color = m.WHITE, stroke_width = 2,
      fill_color = m.BLACK, fill_opacity = 1 })
    screens:add(m.VGroup(screen, m.Text(title, { font_size = 30, color = m.GREY_B }):move_to(screen)))
  end
  screens:arrange(m.RIGHT, 0.75)
  screens:move_to(0.5 * m.DOWN)
  local arrow = m.CurvedArrow(screens[1]:get_top(), screens[2]:get_top(), { buff = 0.25, angle = -0.4 * math.pi })
  local words = m.Text('These necessarily imply'):next_to(arrow, m.UP)
  scene:add(screens)
  scene:wait()
  scene:play(m.Create(arrow), m.FadeIn(words, { lag_ratio = 0.1 }))
  scene:wait()
  -- 22:42: the proof used the radial symmetry, then the factoring.
  scene:section('Symmetry and factoring', { source = 1362 })
  local uses = m.VGroup(m.Text('Radial symmetry', { font_size = 30, color = m.TEAL }),
    m.Text('Factoring along each axis', { font_size = 30, color = m.TEAL }))
  uses:arrange(m.DOWN, 0.2)
  uses:next_to(screens[2], m.DOWN)
  scene:play(m.FadeIn(uses[1], { shift = 0.3 * m.UP }))
  scene:wait(2)
  scene:play(m.FadeIn(uses[2], { shift = 0.3 * m.UP }))
  scene:wait()
end
