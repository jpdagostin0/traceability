-- BlackScholes (_2019/diffyq/part2/staging.py, an AltBrownianMotion): the
-- Black-Scholes equation, and a graph drawn over time from the height of
-- the hidden Brownian particle.
--
-- Adapted from 3Blue1Brown's "But what is a partial differential
-- equation? | DE2" (github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local B = require 'parts.brownian'

return function(scene)
  C.start(scene, 'Black-Scholes', 88)
  local duration = 9.5
  local title = m.TexText('Black-Scholes equations', { font_size = 72 })
  title:next_to(m.UP * 2, m.UP)
  local equation = m.Tex('{\\partial V \\over \\partial t} + \\frac{1}{2} \\sigma^2 S^2 '
    .. '{\\partial^2 V \\over \\partial S^2} + rS {\\partial V \\over \\partial S} - rV = 0',
    { display = true, font_size = 38 })
  equation:next_to(title, m.DOWN)

  local axes = m.Axes({ x_range = { -1, 20, 1 }, y_range = { 0, 10, 1 }, x_length = 10.5, y_length = 4 })
  axes:move_to(m.DOWN)
  local frames = B.simulate({ L = 3, duration = duration, random_seed = 2, m2 = 10, n_particles = 100 })
  local clock = m.ValueTracker(0)
  local graph = m.always_redraw(function()
    local t = clock:get_value()
    local pts = {}
    for k = 0, B.index(frames, t) do
      pts[#pts + 1] = axes:c2p(k * frames.dt, 5 + 2 * frames[k][1][2])
    end
    if #pts < 2 then pts[2] = pts[1] end
    return m.VMobject(pts, { color = m.BLUE, stroke_width = 3 })
  end)
  scene:add(title, equation, axes, graph)
  scene:play(m.ChangeValue(clock, duration, { run_time = duration, rate_func = m.linear }))
end
