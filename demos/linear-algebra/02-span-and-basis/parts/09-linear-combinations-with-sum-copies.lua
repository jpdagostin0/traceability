-- LinearCombinationsWithSumCopies: both scalars range freely, and the sums
-- left behind start to cover the plane.
--
-- Adapted from 3Blue1Brown's "Linear combinations, span, and basis vectors"
-- (_2016/eola/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local lincomb = require 'parts.lincomb'

return function(scene)
  scene:section('Both scalars free', { source = 209 })
  scene:clear()
  lincomb.construct(scene, {
    scalar_pairs = {
      { 1.5, 0.6 }, { 0.7, 1.3 }, { -1, -1.5 }, { 1, -1.13 }, { 1.25, 0.5 }, { -0.8, 1.3 },
      { -0.9, 1.4 }, { 0.9, 2 },
    },
    leave_sum_vector_copies = true,
    start_with_non_sum_scaling = false,
    finish_with_standard_basis_comparison = false,
    instant_setup = true, pair_run_time = 1.2, pair_wait = 0.3,
  })
end
