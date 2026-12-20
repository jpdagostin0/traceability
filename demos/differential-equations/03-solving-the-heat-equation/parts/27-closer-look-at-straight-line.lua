-- CloserLookAtStraightLine (_2019/diffyq/part3/temperature_graphs.py): at
-- t = 0 the straight line's ends are circled; a tenth of a second later the
-- ends are already flat (t > 0), and the evolution goes on.
--
-- Adapted from 3Blue1Brown's "Solving the heat equation | DE3"
-- (github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local H = require 'parts.heat'
local L = require 'parts.22-simulate-linear-graph'

local TAU = 2 * math.pi

return function(scene)
  H.begin(scene, 'A closer look at the straight line', 543)
  local sim = L.setup(scene)
  local axes = sim.axes
  local function ends(t)
    return axes:c2p(0, sim:T(0, t)), axes:c2p(TAU, sim:T(TAU, t))
  end

  -- show_t_eq_0_state
  local t_eq = m.Tex('t', '=', '0')
  t_eq:next_to(sim.clock, m.DOWN, 0.9)
  local p0, p1 = ends(0)
  local circles = m.VGroup(m.Circle({ radius = 0.25, color = m.YELLOW }):move_to(p0),
    m.Circle({ radius = 0.25, color = m.YELLOW }):move_to(p1))
  scene:play(m.Write(t_eq))
  scene:play(m.Create(circles))
  scene:wait()
  scene:play(m.FadeOut(circles))

  -- show_t_gt_0_state
  local t_ineq = m.Tex('t', '>', '0')
  t_ineq:move_to(t_eq)
  scene:remove(t_eq)
  scene:add(t_ineq)
  sim:run_clock(0.1)
  scene:wait()
  local slope_lines = m.always_redraw(function()
    local a, b = ends(sim.time:get_value())
    return m.VGroup(m.Line(a + m.LEFT, a + m.RIGHT, { stroke_opacity = 0.5 }),
      m.Line(b + m.LEFT, b + m.RIGHT, { stroke_opacity = 0.5 }))
  end)
  scene:play(m.Create(slope_lines))
  sim:run_clock(7.9)
end
