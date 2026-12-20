-- CycleThroughManyLinearCombinations (_2019/diffyq/part4/three_d_graphs.py).
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series?" (DE4,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- The five solutions rescaled at random again and again: every choice of
-- constants gives another solution.
local m = require 'manim'
local T = require 'parts.temperature'
local CS = require 'parts.08-combine-several-solutions'

return function(scene)
  scene:section('Many linear combinations', { source = 268 })
  scene:clear()
  local n = 5
  local top, low = CS.add_all_axes(scene, n)
  local trackers, freqs = {}, {}
  for i = 1, n do trackers[i], freqs[i] = m.ValueTracker(1), i end
  scene:add(T.graph(low, T.graph_func(low, freqs, trackers)))
  for i = 1, n do
    scene:add(T.graph(top[i], T.graph_func(top[i], { i }, { trackers[i] }), { resolution = { 10, 10 } }))
  end
  scene:add(CS.get_decimals(top, trackers))
  -- Fixed pseudo-random draws in [-1.5, 1.5] (the video's np.random).
  local seed = 11
  local function rnd()
    seed = (seed * 1103515245 + 12345) % 2147483648
    return seed / 2147483648
  end
  for _ = 1, 2 do
    local anims = {}
    for i = 1, n do anims[i] = m.ChangeValue(trackers[i], 3 * rnd() - 1.5) end
    anims[#anims + 1] = { lag_ratio = 0.05 }
    scene:play(m.LaggedStart(unpack(anims)), { run_time = 2 })
    scene:wait()
  end
end
