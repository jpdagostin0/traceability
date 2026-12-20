-- VectorFieldExample (flow): dots dropped on the field flow along it, the
-- fluid-flow picture the next video takes up.
--
-- Adapted from 3Blue1Brown's _2015/ka_playgrounds/fluid_flow.py
-- (github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- Change: the original flows for 30 s (virtual time 3); the video ends
-- after ~15 s, so the flow runs 12 s at the same speed.
local m = require 'manim'
local F = require 'parts.fluid_flow'

return function(scene)
  scene:section('Fluid flow', { source = 290 })
  scene:clear()
  local flow = F.new(scene, F.EXAMPLE)
  F.use_function(flow, F.example_function)
  F.add_axes(flow)
  F.add_vectors(flow)
  F.add_dots(flow, true)
  F.flow(flow, { run_time = 12, virtual_time = 1.2 })
end
