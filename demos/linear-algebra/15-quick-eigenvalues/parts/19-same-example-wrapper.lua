-- SameExampleWrapper: the same example as the usual computation at the start
-- (the screen shows TypicalComputation's final line).
--
-- Adapted from 3Blue1Brown's "A quick trick for computing eigenvalues"
-- (_2021/quick_eigen.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'Same example from before', 340)
  scene:add(m.FullScreenRectangle({ stroke_width = 0, fill_color = m.GREY_E, fill_opacity = 1 }):scale(3))
  local screen = m.ScreenRectangle({ height = 6, fill_color = m.BLACK, fill_opacity = 1, stroke_color = m.BLUE,
    stroke_width = 3 })
  screen:to_edge(m.DOWN)
  local title = m.Text('Same example from before')
  title:next_to(screen, m.UP)
  local inside = m.VGroup(
    m.Tex('\\text{det}\\left(\\begin{bmatrix} 3 - ' .. C.LAMBDA .. ' & 1 \\\\ 4 & 1 - ' .. C.LAMBDA
      .. ' \\end{bmatrix}\\right) = ' .. C.LAMBDA .. '^2 - 4' .. C.LAMBDA .. ' - 1'),
    m.Tex('\\frac{4 \\pm \\sqrt{4^2 - 4(1)(-1)}}{2} = 2 \\pm \\sqrt{5}', { display = true }))
  inside:arrange(m.DOWN, m.LARGE_BUFF)
  inside:set_width(screen:get_width() - 1)
  inside:move_to(screen)
  scene:add(screen, title, inside)
  scene:wait(4)
end
