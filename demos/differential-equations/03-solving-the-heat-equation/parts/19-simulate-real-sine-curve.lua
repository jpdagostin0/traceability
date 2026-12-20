-- SimulateRealSineCurve (_2019/diffyq/part3/temperature_graphs.py): a rod
-- whose temperature starts as sin(x), evolving with no heat in or out: the
-- left end warms and the right end cools at first, instead of the whole
-- wave shrinking.
--
-- Adapted from 3Blue1Brown's "Solving the heat equation | DE3"
-- (github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local H = require 'parts.heat'
local E = require 'parts.evolving-temp-graph'

local TAU = 2 * math.pi
local sin = math.sin

local P = {}

P.CONFIG = {
  axes_config = {
    x_min = 0, x_max = TAU, x_unit = 1.5, x_tick = math.pi / 4, include_x_tip = false,
    y_min = -1.5, y_max = 1.5, y_tick = 0.5, y_unit = 2,
  },
  y_labels = {},
  graph_x_min = 0, graph_x_max = TAU,
  rod_opacity = 0.5,
  alpha = 0.5,
  initial_function = function(_, x) return sin(x) end,
  y_to_color = function(_, y) return m.temperature_to_color(0.8 * y) end,
}

function P.arrow_xs()
  local xs = {}
  for i = 0, 12 do xs[#xs + 1] = TAU * i / 12 end
  return xs
end

-- add_labels_to_axes: tau / 4 ... tau under the x axis.
function P.add_tau_labels(sim)
  local g = m.VGroup()
  for _, tv in ipairs({ { '\\frac{\\tau}{4}', TAU / 4 }, { '\\frac{\\tau}{2}', TAU / 2 }, { '\\frac{3\\tau}{4}', 3 * TAU / 4 },
    { '\\tau', TAU } }) do
    g:add(m.Tex(tv[1], { font_size = 24 }):next_to(sim.axes:c2p(tv[2], 0), m.DOWN, m.MED_SMALL_BUFF))
  end
  sim.axes:add(g)
end

function P.run(scene)
  H.begin(scene, 'What would really happen', 420)
  local sim = E.new(scene, P.CONFIG)
  sim:add_axes()
  P.add_tau_labels(sim)
  sim:add_graph()
  sim:add_clock()
  sim:add_rod({ stroke_width = 0 })
  sim.arrow_xs = P.arrow_xs()
  sim:add_arrows()
  sim:run_clock(11.5)
end

return setmetatable(P, { __call = function(_, scene) return P.run(scene) end })
