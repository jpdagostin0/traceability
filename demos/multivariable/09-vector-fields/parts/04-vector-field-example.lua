-- VectorFieldExample: drawn at their true size the vectors would cover the
-- board, so the video erases the long one and lays the usual picture over
-- the board: at every point an arrow shrunk to one length
-- (FluidFlow.add_vectors with vector_length 0.3), then boxes a few of them.
--
-- Adapted from 3Blue1Brown's _2015/ka_playgrounds/fluid_flow.py
-- (github.com/3b1b/videos), the field Grant shows in the Khan Academy video;
-- the video spreads it over the whole board (points_width 7.5 here, 4 in the
-- source). The boxes are the video's handwriting. CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local B = require 'parts.board'
local F = require 'parts.fluid_flow'

return function(scene, ctx)
  scene:section('A vector at every point', { source = 181 })

  scene:section('Scale them down', { source = 204 })
  B.at(scene, 205.5)
  scene:play(m.FadeOut(ctx.big_vector), { run_time = 4 })
  local flow = F.new(scene, {
    points_height = 4, points_width = 7.5, vector_spacing = 0.5, vector_length = 0.3,
  })
  F.use_function(flow, F.example_function)
  B.at(scene, 214.5)
  F.add_vectors(flow)

  scene:section('All the same length', { source = 222 })
  local boxes = m.VGroup()
  for _, xy in ipairs({ { 0, -0.5 }, { 0.5, -0.5 }, { 0, -1 } }) do
    local box = m.Rectangle({ width = 0.32, height = 0.32 })
    box:set_stroke(B.WHITE, 2)
    local v = F.example_function(m.vec(xy[1], xy[2], 0))
    local n = math.sqrt(v[1] * v[1] + v[2] * v[2])
    box:move_to(m.vec(xy[1] + 0.15 * v[1] / n, xy[2] + 0.15 * v[2] / n, 0))
    boxes:add(box)
  end
  B.at(scene, 226)
  for i = 1, 3 do
    scene:play(m.ShowCreation(boxes[i]), { run_time = 1.5 })
    scene:wait(1.5)
  end
  ctx.flow = flow
end
