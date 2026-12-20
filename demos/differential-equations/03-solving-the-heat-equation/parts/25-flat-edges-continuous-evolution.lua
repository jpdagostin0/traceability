-- FlatEdgesContinuousEvolution (_2019/diffyq/part3/temperature_graphs.py)
-- with FlatAtBoundaryWords (wordy_scenes.py) written over it: in the
-- continuous limit the graph is flat at both ends for every t > 0.
--
-- Adapted from 3Blue1Brown's "Solving the heat equation | DE3"
-- (github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local H = require 'parts.heat'
local E = require 'parts.evolving-temp-graph'

local P = {}

P.CONFIG = { freq_amplitude_pairs = { { 1, 0.5 }, { 2, 1 }, { 3, 0.5 }, { 4, 0.3 } } }

--- FlatAtBoundaryWords.get_bc_words.
function P.bc_words()
  return m.TexText('Flat at boundary\\\\for all $\\textcolor{#FFFF00}{t} > 0$')
end

--- add_boundary_lines: short flat lines following the graph's two ends.
function P.boundary_lines(sim)
  return m.always_redraw(function()
    local t = sim.time:get_value()
    local g = m.VGroup()
    for _, x in ipairs({ sim.cfg.graph_x_min, sim.cfg.graph_x_max }) do
      local p = sim.axes:c2p(x, sim:T(x, t))
      g:add(m.Line(p - m.vec(0.75, 0, 0), p + m.vec(0.75, 0, 0), { color = m.WHITE, stroke_width = 5,
        stroke_opacity = 0.5 }))
    end
    return g
  end)
end

function P.run(scene)
  H.begin(scene, 'The continuous limit', 513)
  local sim = E.new(scene, P.CONFIG)
  sim:add_axes()
  sim:add_graph()
  sim:add_clock()
  sim:add_rod()
  local lines = P.boundary_lines(sim)
  scene:add(lines)
  sim:run_clock(3)
  -- FlatAtBoundaryWords
  local words = P.bc_words()
  words:move_to(m.vec(0, -2.6, 0))
  words:add_background_rectangle()
  sim:run_clock(6, { added_anims = { m.Write(words, { run_time = 1 }) } })
end

return setmetatable(P, { __call = function(_, scene) return P.run(scene) end })
