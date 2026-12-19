-- TransformManyVectors (and TransformManyVectorsAsPoints with `use_dots`):
-- a vector at every half-integer point, all moving at once under
-- [2 1; 1 2], optionally seen as the dots at their tips.
--
-- Adapted from 3Blue1Brown's "Linear transformations and matrices"
-- (_2016/eola/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local E = require 'parts.eola'

local TRANSPOSED_MATRIX = { { 2, 1 }, { 1, 2 } }

return function(scene, use_dots)
  local vs = scene:setup_vector_scene()
  vs:lock_in_faded_grid()
  local vectors = E.many_vectors()
  local moved = {}
  for i, v in ipairs(vectors.submobjects) do
    local e = v:get_end()
    moved[i] = m.Vector(E.apply_transposed(TRANSPOSED_MATRIX, { e[1], e[2] }), { color = v:get_color() })
  end
  local transformed_vectors = m.VGroup(unpack(moved))

  scene:play(m.Create(vectors, { lag_ratio = 0.5 }))
  scene:wait()
  if use_dots then
    scene:play(m.Transform(vectors, E.vectors_to_dots(vectors), { run_time = 3, lag_ratio = 0.5 }))
    transformed_vectors = E.vectors_to_dots(transformed_vectors)
    scene:wait()
  end
  scene:play(m.Transform(vectors, transformed_vectors, { run_time = 3, path_arc = -math.pi / 2 }))
  scene:wait()
  if use_dots then
    scene:play(m.Transform(vectors, E.dots_to_vectors(vectors), { run_time = 2, lag_ratio = 0.5 }))
    scene:wait()
  end
end
