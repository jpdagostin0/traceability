-- UsefulnessOfMatrices: the title over a 3D linear transformation ("Play some 3d linear transform over this").
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (_2016/eola/chapter6.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local space = require 'parts.space'

return function(scene)
  scene:section('Usefulness of matrices', { source = 51 })
  scene:clear()
  local view = space.new(scene, { scale = 0.9, center = { 0, -0.6, 0 } })
  view:add_basis()
  local title = m.TexText('Usefulness of matrices')
  title:set_color(m.YELLOW)
  title:to_edge(m.UP)
  title:add_background_rectangle()
  scene:add(view.mob, title)
  scene:wait(1)
  view:apply_matrix({ { 1, 0.5, 0 }, { 0, 1, 0 }, { 0, 0.5, 1 } }, { run_time = 3 })
  view:apply_matrix({ { 0, -1, 0 }, { 1, 0, 0 }, { 0, 0, 1 } }, { run_time = 3 })
  scene:wait(2)
end
