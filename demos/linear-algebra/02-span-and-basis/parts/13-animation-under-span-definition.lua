-- AnimationUnderSpanDefinition: the span of most pairs of vectors is the
-- whole plane; the sums left behind spread over it.
--
-- Adapted from 3Blue1Brown's "Linear combinations, span, and basis vectors"
-- (_2016/eola/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local lincomb = require 'parts.lincomb'

return function(scene)
  scene:section('The span of most pairs', { source = 254 })
  scene:clear()
  -- DefineSpan stays in the lower right quarter (see 12-define-span).
  scene:add(unpack(scene.span_overlay))
  lincomb.construct(scene, {
    scalar_pairs = {
      { 1.5, 0.6 }, { 0.7, 1.3 }, { -1, -1.5 }, { 1.25, 0.5 }, { 0.8, 1.3 }, { 0.93, -1.4 }, { -2, -0.5 },
    },
    leave_sum_vector_copies = true,
    start_with_non_sum_scaling = false,
    finish_with_standard_basis_comparison = false,
    instant_setup = true, pair_run_time = 1, pair_wait = 0,
  })
end
