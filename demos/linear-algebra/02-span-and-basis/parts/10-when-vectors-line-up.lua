-- WhenVectorsLineUp (a LinearDependentVectors): w = v / 2, and every
-- combination stays on one line through the origin.
--
-- Adapted from 3Blue1Brown's "Linear combinations, span, and basis vectors"
-- (_2016/eola/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local lincomb = require 'parts.lincomb'

return function(scene)
  scene:section('When the vectors line up', { source = 223 })
  scene:clear()
  lincomb.construct(scene, {
    vector1 = { 3, 2 }, vector2 = { 1.5, 1 },
    scalar_pairs = { { 1.5, 0.6 }, { 0.7, 1.3 } },
    start_with_non_sum_scaling = false,
    finish_with_standard_basis_comparison = false,
    instant_setup = true,
    hide_sum = true,
  })
end
