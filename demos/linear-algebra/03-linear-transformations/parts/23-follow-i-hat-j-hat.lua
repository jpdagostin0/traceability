-- FollowIHatJHat: record only where i-hat and j-hat land.
--
-- Adapted from 3Blue1Brown's "Linear transformations and matrices"
-- (_2016/eola/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
return function(scene)
  scene:section('Follow i-hat and j-hat', { source = 228 })
  scene:clear()
  local lt = scene:setup_linear_transformation({ clear = false, show_basis_vectors = false })
  local i_hat = lt:add_vector({ 1, 0 }, { color = m.X_COLOR })
  local i_label = lt:label_vector(i_hat, '\\hat{\\imath}', { color = m.X_COLOR, label_scale_factor = 1 })
  local j_hat = lt:add_vector({ 0, 1 }, { color = m.Y_COLOR })
  local j_label = lt:label_vector(j_hat, '\\hat{\\jmath}', { color = m.Y_COLOR, label_scale_factor = 1 })
  scene:wait()
  scene:play(m.FadeOut(i_label), m.FadeOut(j_label))
  lt:apply_transposed_matrix({ { -1, 1 }, { -2, -1 } })
  scene:wait()
end
