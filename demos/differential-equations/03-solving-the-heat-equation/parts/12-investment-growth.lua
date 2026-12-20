-- InvestmentGrowth with GrowingPileOfMoney (_2019/diffyq/part3/staging.py):
-- money growing at 0.05 times itself, its exponential graph, and a pile of
-- dollar signs growing the same way.
--
-- Adapted from 3Blue1Brown's "Solving the heat equation | DE3"
-- (github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local H = require 'parts.heat'
local IG = require 'parts.investment-growth'

local exp, floor = math.exp, math.floor

return function(scene)
  H.begin(scene, 'Investment growth', 295)
  -- GrowingPileOfMoney: 5 e^{0.05 t} dollar signs out of 5 e^3 (time
  -- running 3 times as fast as the clock), scattered in a 3-unit cube.
  local function pile(T0, now)
    local rnd = IG.random(7)
    local signs = {}
    local center = m.vec(-3.6, 0.4, 0)
    local final = floor(5 * exp(0.05 * 60))
    for i = 1, final do
      local p = m.vec(2.6 * rnd() - 1.3, 2.6 * rnd() - 1.3, 0)
      signs[i] = { p = p, d = p[1] * p[1] + p[2] * p[2] + 0.001 * i }
    end
    table.sort(signs, function(a, b) return a.d < b.d end)
    return m.always_redraw(function()
      local t = (now() - T0) * 3
      local count = 5 * exp(0.05 * t)
      local n = math.min(final, floor(count))
      local g = m.VGroup()
      for i = 1, n do
        g:add(m.Tex('\\$', { color = m.GREEN, font_size = 40 }):move_to(center + signs[i].p))
      end
      return g
    end)
  end
  IG.run(scene, {}, pile, 3)
end
