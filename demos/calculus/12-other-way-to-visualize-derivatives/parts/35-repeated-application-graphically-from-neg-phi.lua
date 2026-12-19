-- RepeatedApplicationGraphicallyFromNegPhi: the cobweb from -0.61 spirals
-- away from -1/phi and in towards phi.
--
-- Adapted from 3Blue1Brown's "The other way to visualize derivatives"
-- (_2018/alt_calc.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Away from one fixed point, towards the other', { source = 597 })
  require('parts.spider-web')(scene, { starting_value = -0.61, n_jumps = 13, n_times_to_show_identity_property = 0,
    -- Without the scene's 1 s pauses, as the video hurries through it.
    line_wait = 0 })
  local _ = m
end
