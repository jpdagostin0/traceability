-- ThreeDNullSpaceIsLine, ThreeDNullSpaceIsPlane: onto a plane, a line of vectors lands on zero; onto a line, a whole plane does.
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (_2016/eola/chapter6.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local space = require 'parts.space'

return function(scene)
  scene:section('A line lands on the origin', { source = 611 })
  scene:clear()
  local view = space.new(scene)
  view:add_basis()
  -- PLANE sends (1, 1, 1) to zero.
  for k = -4, 4 do
    if k ~= 0 then view:add_vector({ 0.5 * k, 0.5 * k, 0.5 * k }, { color = m.YELLOW, stroke_width = 3 }) end
  end
  scene:add(view.mob, space.caption('Onto a plane'))
  scene:wait()
  view:apply_matrix(space.PLANE)
  scene:wait(4)

  scene:section('A plane lands on the origin', { source = 620 })
  scene:clear()
  view = space.new(scene)
  view:add_basis()
  -- LINE sends the plane x + y = 0 to zero.
  for a = -2, 2 do
    for c = -2, 2 do
      if a ~= 0 or c ~= 0 then
        view:add_vector({ 0.6 * a, -0.6 * a, 0.6 * c }, { color = m.YELLOW, stroke_width = 3 })
      end
    end
  end
  scene:add(view.mob, space.caption('Onto a line'))
  scene:wait()
  view:apply_matrix(space.LINE)
  scene:wait(6)
end
