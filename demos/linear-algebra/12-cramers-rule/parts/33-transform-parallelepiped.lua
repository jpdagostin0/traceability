-- TransformParallelepipedWithoutGrid and TransformParallelepipedWithGrid:
-- the matrix moves the parallelepiped of i-hat, j-hat and the input; its
-- volume, z, gets scaled by det(A).
--
-- Adapted from 3Blue1Brown's "Cramer's rule, explained geometrically"
-- (_2018/cramer.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local View = require 'parts.space'

-- A gentler stand-in for the system's matrix (its entries reach 7) so the
-- moved parallelepiped stays in view.
local MATRIX = { { 1, 0.4, -0.6 }, { 0.3, 1.1, -0.4 }, { 0.5, 0, 0.9 } }

return function(scene)
  scene:section('Transform the parallelepiped', { source = 669 })
  scene:clear()
  local view = View.new(scene, { center = { 0, -0.8, 0 }, scale = 1.2 })
  view.pp[3]:set_value(1)
  view:turn(1.5)
  view:turn(3, unpack(view:transform_anims(MATRIX, 3)))
  view:turn(2)
  -- Back to the start, and the same again with the grid.
  local reset = { view:set(view.grid, 0.8) }
  for i = 1, 3 do
    for j = 1, 3 do reset[#reset + 1] = m.ChangeValue(view.entries[i][j], i == j and 1 or 0) end
  end
  reset[#reset + 1] = { run_time = 1.5 }
  scene:play(unpack(reset))
  view:turn(3, unpack(view:transform_anims(MATRIX, 3)))
  view:turn(4)
end
