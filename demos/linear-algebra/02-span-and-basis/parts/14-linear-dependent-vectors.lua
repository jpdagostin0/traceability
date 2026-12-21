-- LinearDependentVectors: w = v / 2, so every combination stays on v's line.
--
-- Adapted from 3Blue1Brown's "Linear combinations, span, and basis vectors"
-- (_2016/eola/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local lincomb = require 'parts.lincomb'

return function(scene)
  scene:section('When they line up: a line', { source = 262 })
  scene:clear()
  -- DefineSpan stays in the lower right quarter (see 12-define-span).
  scene:add(unpack(scene.span_overlay))
  lincomb.construct(scene, {
    vector1 = { 1, 2 }, vector2 = { 0.5, 1 },
    scalar_pairs = {
      { 1.5, 0.6 }, { 0.7, 1.3 }, { -1, -1.5 }, { 1.25, 0.5 }, { -0.8, 1.3 }, { -0.9, 1.4 }, { 0.9, 2 },
    },
    start_with_non_sum_scaling = false,
    finish_with_standard_basis_comparison = false,
    instant_setup = true,
    hide_sum = true,
  })
end
