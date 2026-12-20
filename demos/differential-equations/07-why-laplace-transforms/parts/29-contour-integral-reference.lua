-- ContourIntegralReference (derivative_supplements.py): the inverse
-- transform involves a contour integral.
--
-- Adapted from 3Blue1Brown's "Why Laplace transforms are so useful"
-- (_2025/laplace/derivative_supplements.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'A contour integral', 1323)
  local inv_words = m.Text('Inverse Laplace Transform', { color = m.GREY_B }):shift(m.UP * 1.5)
  scene:add(inv_words)
  local contour_words = m.Text('Contour Integral'):next_to(inv_words, m.DOWN, 1.0)
  local integral = m.Tex('\\int_\\gamma', { font_size = 72 }):next_to(contour_words, m.DOWN, 0.4):shift(m.RIGHT * 0.25)
  local integral_rect = C.rect(integral, { color = m.YELLOW, stroke_width = 2 })
  scene:play(m.Write(contour_words), m.Create(integral_rect), m.FadeIn(integral),
    m.ShowPassingFlash(integral_rect:copy():set_stroke(m.YELLOW, 3), { time_width = 0.5 }), { run_time = 2 })
  scene:wait()
end
