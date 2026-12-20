-- IntegrateByParts (derivatives.py), the end: back from the students, the
-- two pieces of the result are boxed, s and - f(0). Why each of them?
--
-- Adapted from 3Blue1Brown's "Why Laplace transforms are so useful"
-- (_2025/laplace/derivatives.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Where did they come from?', { source = 1261 })
  C.restore('ibp', scene)
  scene:set_camera_orientation({ phi = 0, theta = -90 * m.DEGREES, zoom = 1, focus = { 0, 0, 0 } })
  local lines = C.saved.ibp_lines
  local final = lines[4]
  local s_rect = C.rect(final[2], { buff = 0.05, color = m.YELLOW, stroke_width = 2 })
  local f0_rect = C.rect(final[4], { buff = 0.05, color = m.BLUE, stroke_width = 2 })
  local why = m.Text('Why?', { color = m.YELLOW }):next_to(s_rect, m.LEFT, 1.5):shift(m.UP * 0.5)
  local why_arrow = m.CurvedArrow(why:get_right() + m.RIGHT * 0.1, s_rect:get_top(), { angle = -90 * m.DEGREES })
  why_arrow:set_color(m.YELLOW)
  local why2 = m.Text('Why?', { color = m.BLUE }):next_to(f0_rect, m.RIGHT)
  scene:play(m.Write(why), m.Create(why_arrow), m.Create(s_rect),
    m.VGroup(lines[2], lines[3]):animate():set_opacity(0.3))
  scene:wait()
  scene:play(m.Create(f0_rect), m.Write(why2))
  scene:wait()
end
