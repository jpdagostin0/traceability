-- WatchManyVectorsMove: the same transformation on a grid of vectors, which
-- you could simply watch.
--
-- Adapted from 3Blue1Brown's "Linear transformations and matrices"
-- (_2016/eola/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local E = require 'parts.eola'

return function(scene)
  scene:section('Just watch it', { source = 318 })
  scene:clear()
  local lt = scene:setup_linear_transformation({ clear = false })
  local vectors = E.many_vectors()
  local dots = E.vectors_to_dots(vectors)
  scene:play(m.Create(dots, { lag_ratio = 0.5 }))
  scene:play(m.Transform(dots, vectors, { lag_ratio = 0.5, run_time = 2 }))
  scene:remove(dots)
  for _, v in ipairs(vectors.submobjects) do lt:add_vector(v, { animate = false }) end
  lt:apply_transposed_matrix({ { 1, -2 }, { 3, 0 } })
  scene:wait()
  local fades = { lt.plane:animate():fade() }
  for _, v in ipairs(vectors.submobjects) do fades[#fades + 1] = m.FadeOut(v) end
  scene:play(unpack(fades))
  scene:wait()
end
