-- UsefulnessOfMatrices: the title over a 3D linear transformation ("Play
-- some 3d linear transform over this"). The video shows the 3D footage in a
-- framed screen under the title, and keeps it there while the narration
-- lists circuits, stock prices and machine learning (parts 05-07).
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (_2016/eola/chapter6.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local space = require 'parts.space'

return function(scene)
  scene:section('Usefulness of matrices', { source = 51 })
  scene:clear()
  local title = m.TexText('Usefulness of matrices')
  title:set_color(m.YELLOW)
  title:to_edge(m.UP)
  local screen = m.ScreenRectangle({ height = 4.6, color = m.BLUE_A, stroke_width = 2 })
  screen:next_to(title, m.DOWN)
  local c = screen:get_center()
  local view = space.new(scene, { center = { c[1], c[2] + 0.15, 0 }, scale = 0.5, rate = 0.06 })
  view:add_basis()
  scene:add(title)
  scene:wait(1)
  scene:add(view.mob)
  scene:play(m.Create(screen))
  view:apply_matrix({ { 1, 0.5, 0 }, { 0, 1, 0 }, { 0, 0.5, 1 } }, { run_time = 3 })
  view:apply_matrix({ { 0, -1, 0 }, { 1, 0, 0 }, { 0, 0, 1 } }, { run_time = 3 })
  scene:wait(1)
end
