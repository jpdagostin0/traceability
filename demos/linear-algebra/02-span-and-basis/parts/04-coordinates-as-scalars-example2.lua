-- CoordinatesAsScalarsExample2: i-hat and j-hat are the basis vectors of
-- the xy coordinate system; then the same reading of (-5, 2).
--
-- Adapted from 3Blue1Brown's "Linear combinations, span, and basis vectors"
-- (_2016/eola/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local scalars = require 'parts.scalars'

return function(scene)
  scene:section('The basis vectors', { source = 87 })
  scene:clear()
  scene:lock_in_faded_grid()
  local basis = scene:get_basis_vectors()
  local labels = scene:get_basis_vector_labels()
  scene:add(basis, labels)
  local text = m.TexText('$\\hat{\\imath}$', ' and ', '$\\hat{\\jmath}$',
    ' are the “basis vectors” \\\\ of the $xy$ coordinate system')
  text[1]:set_color(m.X_COLOR)
  text[3]:set_color(m.Y_COLOR)
  text:set_width(m.FRAME_X_RADIUS - 1)
  text:to_corner(m.UR)
  scene:play(m.Write(text))
  scene:wait(2)
  scene:remove(basis, labels)
  scalars.construct(scene, { -5, 2 }, { idea = 97 })
end
