-- CirclesToPopulation: what do circles have to do with population statistics?
--
-- Adapted from 3Blue1Brown's "Why pi is in the normal distribution (beyond
-- integral tricks)" (_2023/gauss_int/supplements.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

--- `source`: the video reuses this scene later (scene.lua plays it twice).
return function(scene, source)
  C.start(scene, 'Circles and populations', source or 116)
  local circle = m.Circle({ radius = 1.5, color = m.RED, stroke_width = 3, fill_color = m.RED, fill_opacity = 0.25 })
  circle:to_corner(m.UL)
  local screen = m.ScreenRectangle({ height = 5 })
  screen:to_corner(m.DR)
  local title = m.Text('Population statistics')
  title:next_to(screen, m.UP, m.SMALL_BUFF)
  local arrow = m.CurvedArrow(circle:get_right() + m.UP, title, { buff = 0.25, angle = -0.5 * math.pi })
  local q_marks = m.Text('???')
  q_marks:move_to(arrow)
  scene:add(circle, screen)
  scene:play(m.Create(arrow), m.FadeIn(title, { shift = m.DR }))
  scene:wait()
  scene:play(m.Write(q_marks))
  scene:wait()
end
