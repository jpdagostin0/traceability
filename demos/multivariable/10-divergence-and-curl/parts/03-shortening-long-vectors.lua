-- ShorteningLongVectors: the four-swirl field with its arrows drawn at
-- their true lengths (white, cluttered), then shortened again and coloured
-- by length.
--
-- Adapted from 3Blue1Brown's "Divergence and curl" (_2018/div_curl.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local D = require 'parts.div_curl'

return function(scene)
  scene:section('Shortening long vectors', { source = 34 })
  scene:clear()
  D.add_plane(scene)
  D.add_title(scene)
  local func = D.four_swirls_function
  local unadjusted = m.VectorField(func, { length_func = function(n) return n end, colors = { m.WHITE } })
  local adjusted = m.VectorField(func)
  for i, v in ipairs(adjusted.submobjects) do
    v:save_state()
    v.target = unadjusted.submobjects[i]
  end
  scene:add(adjusted)
  scene:wait()
  scene:play(m.LaggedStartMap(m.MoveToTarget, adjusted, { run_time = 3 }))
  scene:wait()
  scene:play(m.LaggedStartMap(m.Restore, adjusted, { run_time = 3 }))
  scene:wait()
end
