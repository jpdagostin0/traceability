-- TitleCard (derivative_supplements.py): the transform's name on a grey
-- card.
--
-- Adapted from 3Blue1Brown's "Why Laplace transforms are so useful"
-- (_2025/laplace/derivative_supplements.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'Laplace transform', 52)
  local bg = m.FullScreenRectangle():set_fill(m.GREY_E, 1):set_stroke(nil, 0)
  bg:scale(3):shift(m.IN * 0.05)
  scene:add(bg)
  local title = m.Text('Laplace Transform', { font_size = 72 }):to_edge(m.UP)
  scene:play(m.Write(title))
  scene:wait()
end
