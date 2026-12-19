-- ExampleDeterminantAnimation: the unit square under the matrix with
-- columns (3, 0) and (1, 2) becomes a parallelogram of area 6. The video
-- plays the animation, rewinds to the unit square and plays it again; the
-- braces for the base 3 and height 2 follow the narration (not in the
-- source).
--
-- Adapted from 3Blue1Brown's (Grant Sanderson's) Khan Academy animations
-- (_2015/ka_playgrounds/jacobian_animations.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local lts = require 'parts.lts'

return function(scene)
  scene:section('The determinant scales areas', { source = 46 })
  local st = lts.setup(scene, { show_coordinates = true, unit_square = true })
  lts.save(st)
  scene:wait()

  scene:section('The matrix as a transformation', { source = 54 })
  lts.apply_transposed_matrix(st, { { 3, 0 }, { 1, 2 } })
  scene:wait(2)

  scene:section('The unit square', { source = 75 })
  lts.restore(st)
  scene:play(m.Indicate(st.square, { scale_factor = 1.1 }))

  scene:section('How much does area stretch?', { source = 89 })
  lts.apply_transposed_matrix(st, { { 3, 0 }, { 1, 2 } })
  scene:wait(2)

  scene:section('Base 3, height 2', { source = 108 })
  local base = m.Brace(m.Line({ 0, 0, 0 }, { 3, 0, 0 }), m.DOWN)
  local base_label = base:get_tex('3')
  local height = m.Brace(m.Line({ 4, 0, 0 }, { 4, 2, 0 }), m.RIGHT)
  local height_label = height:get_tex('2')
  for _, mob in ipairs({ base_label, height_label }) do mob:add_background_rectangle() end
  scene:play(m.GrowFromCenter(base), m.Write(base_label))
  scene:play(m.GrowFromCenter(height), m.Write(height_label))
  scene:wait(2)
end
