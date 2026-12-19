-- VectorFieldExample: drawn at their true size, the vectors at many points
-- make a mess; the usual picture shrinks them all to one length
-- (FluidFlow.add_vectors with vector_length 0.3).
--
-- Adapted from 3Blue1Brown's _2015/ka_playgrounds/fluid_flow.py
-- (github.com/3b1b/videos), the field Grant shows in the Khan Academy video.
-- The true-size mess before it is built from the video's captions (drawn on
-- a blackboard there). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local F = require 'parts.fluid_flow'

local function f(p)
  local x, y = p[1], p[2]
  return m.vec(y ^ 3 - 9 * y, x ^ 3 - 9 * x, 0)
end

return function(scene, ctx)
  scene:section('A vector at every point', { source = 181 })
  local mess = m.VectorField(f, {
    x_range = { -6, 6, 1 }, y_range = { -3, 3, 1 },
    length_func = function(n) return n end, colors = { m.WHITE },
    vector_config = { stroke_width = 2, tip_length = 0.25, max_tip_length_to_length_ratio = 0.1 },
  })
  scene:play(m.FadeOut(ctx.evaluation), m.FadeOut(ctx.guides), m.FadeOut(ctx.point_label))
  scene:play(m.LaggedStartMap(m.GrowArrow, mess, { run_time = 6, lag_ratio = 0.1 }))
  scene:wait(12)

  scene:section('Scale them down', { source = 204 })
  scene:play(m.FadeOut(mess), m.FadeOut(ctx.big_vector), m.FadeOut(ctx.dot), m.FadeOut(ctx.axes),
    m.FadeOut(ctx.labels), m.FadeOut(ctx.formula))
  scene:clear()
  local flow = F.new(scene, F.EXAMPLE)
  F.use_function(flow, F.example_function)
  F.add_axes(flow, true)
  F.add_vectors(flow, false, true)
  scene:wait(12)

  scene:section('All the same length', { source = 222 })
  local sample = m.VGroup()
  for _, k in ipairs({ 40, 120, 200 }) do sample:add(flow.vectors[k]) end
  scene:play(m.LaggedStartMap(m.Indicate, sample, { run_time = 3, lag_ratio = 0.5 }))
  scene:wait(15)
end
