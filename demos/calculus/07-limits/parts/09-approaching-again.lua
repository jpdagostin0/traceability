-- DiscussLowercaseDs, end of h_is_finite: back on the graph, dx swings
-- out to 3, back to 0.01, out to -2 and back: a finite nudge, and what
-- happens as it approaches 0.
--
-- Adapted from 3Blue1Brown's "Limits, L'Hopital's rule, and epsilon delta
-- definitions" (_2017/eoc/chapter7.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local S = require 'parts.resume'

return function(scene, ctx)
  scene:section('Back to the graph', { source = 246 })
  local r, l = ctx.refresh, ctx.lowercase
  S.resume(scene, l.saved)
  -- A second longer than the video, for the narration's dense lines here.
  scene:wait(7)

  scene:section('Ask what happens as dx approaches 0', { source = 252 })
  -- Last approaching reference
  for _, target_dx in ipairs({ 3, 0.01, -2, 0.01 }) do
    r.axes:animate_secant_slope_group_change(scene, r.ss_group, { target_dx = target_dx, run_time = 4 })
    scene:wait()
  end
end
