-- DiscreteGraphStillImage1, ...Fourth, ...Tenth, ...Hundredth
-- (_2019/diffyq/part2/heat_equation.py): the discrete graph with samples
-- every 1, 1/4, 1/10 and finer, the dots shrinking and the lines fading,
-- until it looks continuous.
--
-- Adapted from 3Blue1Brown's "But what is a partial differential
-- equation? | DE2" (github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
--
-- The finest still samples every 1/20 rather than 1/100 (a thousand dashed
-- lines per frame for two seconds).
local m = require 'manim'
local C = require 'parts.common'
local H = require 'parts.heat'

return function(scene)
  C.start(scene, 'Smaller and smaller steps', 689)
  local h = H.new({
    kind = 'sines', alpha = 0.1, shift = m.LEFT * m.MED_SMALL_BUFF,
    freq_amplitude_pairs = { { 1, 0.5 }, { 2, 1 }, { 3, 0.5 }, { 4, 0.3 }, { 5, 0.3 }, { 7, 0.2 }, { 21, 0.1 } },
  })
  scene:add(h.axes_group)
  local function still(step, radius, opacity)
    local g = m.VGroup()
    local n = math.floor(10 / step + 0.5)
    for k = 0, n do
      local x = k * step
      local p = h:P(x, h:T(x, 0))
      g:add(m.Line(h:P(x, 0), p, { stroke_width = 2, stroke_opacity = opacity }))
      g:add(m.Dot(p, { radius = radius, color = h:y_to_color(h:T(x, 0)) }))
    end
    return g
  end
  local current = still(1, 0.08, 1)
  scene:add(current)
  scene:wait(2)
  for _, cfg in ipairs({ { 0.25, 0.06, 1 }, { 0.1, 0.04, 0.25 }, { 0.05, 0.02, 0.1 } }) do
    local nxt = still(cfg[1], cfg[2], cfg[3])
    scene:play(m.FadeOut(current), m.FadeIn(nxt), { run_time = 0.5 })
    scene:wait(1.5)
    current = nxt
  end
end
