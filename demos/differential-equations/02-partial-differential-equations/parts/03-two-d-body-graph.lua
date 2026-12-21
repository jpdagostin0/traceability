-- TwoDBodyWithManyTemperaturesGraph (_2019/diffyq/part2/heat_equation.py, an
-- ExternallyAnimatedScene, so there is no manim code): the plate's colours
-- on the left and the graph of its temperature on the right, both evolving
-- as the heat spreads out. Built here from two_d_temp_func at growing time.
--
-- Adapted from 3Blue1Brown's "But what is a partial differential
-- equation? | DE2" (github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local P = require 'parts.plate'

local S = {}

--- Plate and graph following `time`; returns the group.
function S.build(time)
  local p = P.new(m.vec(-3.6, -0.3, 0), 5)
  local plate = m.always_redraw(function() return P.plate(p, time:get_value(), 30) end)
  local graph = m.always_redraw(function()
    return P.graph(p, time:get_value(), m.vec(3.3, -0.9, 0), { size = 4.6, resolution = 28, z_scale = 2.4 })
  end)
  return m.VGroup(plate, graph)
end

function S.run(scene, name, source, duration)
  C.start(scene, name, source)
  local time = m.ValueTracker(0)
  local group = S.build(time)
  scene:play(m.FadeIn(group))
  -- Slowly: the video's plate and graph are still clearly uneven at the end
  -- (the sin 3x and sin 2y terms barely decayed: time runs to ~0.15).
  scene:play(m.ChangeValue(time, 0.02 * duration, { run_time = duration - 1, rate_func = m.linear }))
end

return setmetatable(S, { __call = function(_, scene) S.run(scene, 'Colour and graph', 31, 8) end })
