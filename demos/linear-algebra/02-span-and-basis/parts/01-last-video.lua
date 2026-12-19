-- Recap of chapter 1 (footage from the previous video, not in this file):
-- a pair of numbers becomes a vector and a vector its pair of numbers, with
-- VectorScene's coords_to_vector and vector_to_coords.
--
-- Adapted from 3Blue1Brown's "Linear combinations, span, and basis vectors"
-- (_2016/eola/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Last video: coordinates', { source = 11 })
  scene:clear()
  scene:lock_in_faded_grid()
  scene:coords_to_vector({ -2, 3 }, { coords_start = { -4.5, 2.5, 0 } })
  local v = scene:add_vector({ 4, 1 })
  scene:vector_to_coords(v)
end
