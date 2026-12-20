-- RecapSPlane (SPlane): e^{st} for a complex s. The s-plane on the left; on
-- the right e^{st} traced in its own complex plane, and above, the graph of its
-- real part, as time runs.
--
-- Adapted from 3Blue1Brown's "But what is a Laplace Transform?" (_2025/laplace/exponentials.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local L = require 'parts.laplace'
local S = require 'parts.splane'

return function(scene)
  scene:section('Recap: e to the s t', { source = 90 })
  scene:clear()
  L.flat(scene)
  local st = S.build({ s0 = { -0.3, 0 } })
  S.add(scene, st)
  local ct, clock = st.ct, st.clock
  scene:play(ct.to(-0.3, 1.5, { run_time = 4 }))
  scene:play(m.ChangeValue(clock, L.TAU / 1.5, { rate_func = m.linear }), { run_time = 5 })
  scene:play(ct.to(0, 1.5, { run_time = 3 }))
  clock:set_value(0)
  ct.set(0, 0)
  S.tick(scene, st, 4, { ct.to(0, 1.5, { run_time = 4 }) })
  scene:section('Real part: decay or growth', { source = 120 })
  S.tick(scene, st, 4.5)
  S.tick(scene, st, 1, { ct.to(-0.2, 1.5) })
  S.tick(scene, st, 2)
  local re = -0.2
  for _, step in ipairs({ -0.8, 1.2, -0.4 }) do
    re = re + step
    S.tick(scene, st, 3, { ct.to(re, 1.5, { run_time = 3 }) })
  end
  S.tick(scene, st, 1)
end
