-- LinearCombinationsDrawLines: fix one scalar and let the other change,
-- and the tip of the sum draws a straight line.
--
-- Adapted from 3Blue1Brown's "Linear combinations, span, and basis vectors"
-- (_2016/eola/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local lincomb = require 'parts.lincomb'

return function(scene)
  scene:section('Why "linear"?', { source = 191 })
  scene:clear()
  -- NameLinearCombinations stays in the corner (see 07).
  scene:add(unpack(scene.name_overlay))
  lincomb.construct(scene, {
    scalar_pairs = { { 1.5, 0.6 }, { 0.7, 1.3 }, { 1, 1 } },
    start_with_non_sum_scaling = false,
    finish_with_standard_basis_comparison = false,
    finish_by_drawing_lines = true,
    instant_setup = true, pair_run_time = 1.5, pair_wait = 0.5,
    sources = { lines = 198 },
  })
end
