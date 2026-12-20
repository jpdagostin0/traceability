-- ScaleUpUHat: dotting with 3 u-hat projects, then multiplies by 3.
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local S = require 'parts.scale-up'

return function(scene)
  scene:section('Scaling u-hat by three', { source = 637 })
  local s = S.setup(scene)
  S.scale_u_hat(scene, s)
  S.show_matrix(scene, s)
  S.transform_basis_vectors(scene, s)
  scene:section('Project, then scale', { source = 655 })
  S.transform_some_vector(scene, s)
end
