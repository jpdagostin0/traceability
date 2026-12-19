-- DampenedSpring: a spring whose length is a combination of simple
-- functions, 2 + e^(-4t) cos(20t), bouncing and settling.
--
-- Adapted from 3Blue1Brown's "Visualizing the chain rule and product rule"
-- (_2017/eoc/chapter4.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

--- The spring stretched so that its coils advance `1 / denom` per radian,
--- set up as `construct` sets both springs up.
local function spring(denom)
  local s = m.ParametricCurve(function(t)
    return { t / denom, math.sin(t), math.cos(t) }
  end, { t_range = { 0, 12 * math.pi }, samples = 480, color = m.GREY })
  s:scale(0.5)
  s:rotate(math.pi / 6, { axis = m.UP })
  s:set_color(m.GREY)
  s:shift(-s:get_start() + m.LEFT * 3)
  return s
end

return function(scene)
  scene:section('Modeling the world', { source = 26 })
  scene:clear()
  local moving_spring = spring(12)
  local equation = m.Tex('\\text{Length} = 2 + e^{-4t}\\cos(20t)'):to_edge(m.UP)
  scene:add(moving_spring, equation)
  -- interpolate(compact, extended, alpha): only x depends on the spring,
  -- linearly in 1 / denom, so the blend is the spring of the blended 1 / denom.
  local function update_spring(c, a)
    local alpha = 0.5 * (math.exp(-4 * a) * math.cos(40 * a) + 1)
    c:become(spring(1 / (1 / 12 + alpha * (1 / 2 - 1 / 12))))
  end
  scene:play(m.UpdateFromAlphaFunc(moving_spring, update_spring, { run_time = 10, rate_func = m.linear }))
  scene:wait()
end
