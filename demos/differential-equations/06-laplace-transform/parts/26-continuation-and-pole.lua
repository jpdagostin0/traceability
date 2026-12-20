-- IntegrateComplexExponential (end): back to 1/s, the analytic continuation
-- of the integral, as s circles; then the pole above s = 0, a circus tent.
--
-- Adapted from 3Blue1Brown's "But what is a Laplace Transform?" (_2025/laplace/integration.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local L = require 'parts.laplace'
local ctx = require 'parts.ctx'

return function(scene)
  scene:section('Back to the integral', { source = 1360 })
  scene:clear()
  local C = ctx.complex
  scene:add(unpack(C.stash))
  scene:remove(C.red)
  local ct = C.ct
  L.reorient(scene, -17, 62, { 3.29, -1.4, 3.75 }, 13.87, 2)
  scene:section('The full extended version', { source = 1375 })
  local a0, b0 = ct.get()
  local r0, th0 = L.cabs(a0, b0), math.atan2(b0, a0)
  for k = 1, 12 do
    local th = th0 + k * L.TAU / 12
    scene:play(ct.to(r0 * math.cos(th), r0 * math.sin(th), { run_time = 2.5, rate_func = m.linear }))
  end
  -- The pole.
  scene:section('A pole above s = 0', { source = 1412 })
  L.reorient(scene, -36, 83, { 3.84, -2.06, 3.19 }, 10.63, 9, { ct.to(0.1, 0.1, { run_time = 9 }) })
  L.reorient(scene, 0, 0, { -0.05, -0.05, 0 }, 15.34, 5, { ct.to(0.001, 0, { run_time = 5 }) })
  scene:section('Where the name comes from', { source = 1426 })
  scene:wait(2.4)
  scene:section('A circus tent', { source = 1427.8 })
  L.reorient(scene, 0, 83, { 3.18, 3.04, 3.15 }, 14.5, 4)
end
