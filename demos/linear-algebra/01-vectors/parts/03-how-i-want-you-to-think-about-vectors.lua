-- HowIWantYouToThinkAboutVectors: an arrow in the xy-plane with its tail at
-- the origin; moved away it comes back home, as every vector does. Ends
-- in parts/04 (ListsOfNumbersAddOn is written over its last frames).
--
-- Adapted from 3Blue1Brown's "Vectors" (_2016/eola/chapter1.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Arrows rooted at the origin', { source = 124 })
  scene:clear()
  local vector = m.Vector({ -2, 3 }, { color = m.YELLOW })
  local plane = m.NumberPlane({ x_range = { -10, 10, 1 }, y_range = { -8, 8, 1 } })
  local axis_labels = plane:get_axis_labels()
  local other_vectors = m.VGroup()
  for i, coords in ipairs({ { 1, 2 }, { 2, -1 }, { 4, 0 } }) do
    other_vectors:add(m.Vector(coords, { color = ({ m.GREEN_B, m.MAROON_B, m.PINK })[i] }))
  end
  local shift_val = m.RIGHT * 4 + m.DOWN

  local dot = m.Dot(m.ORIGIN, { radius = 0.1, color = m.RED })
  local tail_word = m.TexText('Tail')
  tail_word:shift(m.DOWN * 0.5 + m.LEFT * 2.5)
  local line = m.Line(tail_word:get_right(), dot:get_center(), { buff = 0.1 })

  scene:play(m.ShowCreation(vector))
  scene:wait(2)
  -- The plane goes under the vector (manim's Animation(vector)).
  C.add_to_back(scene, plane)
  scene:play(m.ShowCreation(plane, { lag_ratio = 0.5 }))
  scene:play(m.Write(axis_labels, { run_time = 1 }))
  scene:wait()
  scene:section('Tail at the origin', { source = 136 })
  scene:play(m.GrowFromCenter(dot), m.ShowCreation(line), m.Write(tail_word, { run_time = 1 }))
  scene:wait()
  scene:play(m.FadeOut(tail_word), m.VGroup(dot, line):animate():scale(0.01))
  scene:remove(tail_word, line, dot)
  scene:wait()

  scene:section('Free arrows', { source = 140 })
  scene:play(vector:animate({ path_arc = 3 * math.pi / 2, run_time = 3 }):shift(shift_val))
  scene:play(vector:animate({ rate_func = m.rush_into, run_time = 0.5 }):shift(-shift_val))
  scene:wait(3)

  scene:section('Every vector from the origin', { source = 150 })
  scene:play(m.ShowCreation(other_vectors, { run_time = 3 }))
  scene:wait(3)

  -- The fade to the x-axis follows ListsOfNumbersAddOn, written over this.
  scene.plane, scene.axis_labels = plane, axis_labels
end
