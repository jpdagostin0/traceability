-- SimulateLinearGraph and EmphasizeBoundaryPoints
-- (_2019/diffyq/part3/temperature_graphs.py): the straight line in the
-- simulator does change, its ends bending flat at once and the whole rod
-- settling at the mean; then, restarted, the boundary points are picked out:
-- "Different rules at the boundary".
--
-- Adapted from 3Blue1Brown's "Solving the heat equation | DE3"
-- (github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local H = require 'parts.heat'
local E = require 'parts.evolving-temp-graph'
local R = require 'parts.19-simulate-real-sine-curve'

local TAU = 2 * math.pi

local P = {}

P.CONFIG = E.merge(R.CONFIG, {
  axes_config = { y_min = 0, y_max = 3, y_tick = 0.5, y_unit = 2 },
  arrow_scale_factor = 2,
  alpha = 1,
  initial_function = function(_, x) return 3 / TAU * x end,
  y_to_color = function(_, y) return m.temperature_to_color(0.8 * (y - 1.5)) end,
})

--- The simulation set up as SimulateLinearGraph's construct does.
function P.setup(scene)
  local sim = E.new(scene, P.CONFIG)
  sim:add_axes()
  sim:add_graph()
  sim:add_clock()
  sim:add_rod({ stroke_width = 0 })
  sim.arrow_xs = R.arrow_xs()
  return sim
end

function P.run(scene)
  H.begin(scene, 'The straight line in the simulator', 456)
  local sim = P.setup(scene)
  sim:add_arrows()
  sim:run_clock(8)

  -- EmphasizeBoundaryPoints: the same simulation from the start.
  H.begin(scene, 'Different rules at the boundary', 464)
  sim = P.setup(scene)
  sim:add_arrows()
  sim.time:set_value(0.01)
  local rod_left, rod_right = sim.axes:c2p(0, 0), sim.axes:c2p(TAU, 0)
  local dots = m.VGroup(m.Dot(rod_left, { color = m.YELLOW }), m.Dot(rod_right, { color = m.YELLOW }))
  for _, d in ipairs(dots.submobjects) do d:set_height(0.2) end
  local words = m.TexText('Different rules\\\\at the boundary')
  words:next_to(m.VGroup(dots), m.UP)
  words:shift(m.DOWN * 0.2)
  local arrows = m.VGroup(
    m.CurvedArrow(words:get_corner(m.LEFT), dots[1]:get_top(), { angle = 60 * H.DEG }),
    m.CurvedArrow(words:get_corner(m.RIGHT), dots[2]:get_top(), { angle = -60 * H.DEG })
  )
  scene:add(words)
  scene:play(m.LaggedStart(m.FadeIn(dots[1], { scale = 5 }), m.FadeIn(dots[2], { scale = 5 }), { lag_ratio = 0.4 }),
    m.LaggedStartMap(m.Create, arrows, { lag_ratio = 0.4 }))
  scene:wait()
  sim:run_clock(7)
end

return setmetatable(P, { __call = function(_, scene) return P.run(scene) end })
