-- DefineDivergence (second half): back on the field of charges, the probe
-- visits the sinks, where the divergence is negative.
--
-- Adapted from 3Blue1Brown's "Divergence and curl" (_2018/div_curl.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local D = require 'parts.div_curl'

return function(scene, ctx)
  scene:section('Negative divergence at sinks', { source = 200 })
  scene:clear()
  local state = ctx.divergence
  scene:add(unpack(state.mobjects))
  for _, point in ipairs(state.negative) do
    scene:play(state.probe:animate():move_to(point))
    scene:wait(2)
  end
  scene:wait(4)
end
