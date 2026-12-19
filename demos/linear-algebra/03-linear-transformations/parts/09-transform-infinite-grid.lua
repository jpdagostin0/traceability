-- TransformInfiniteGrid: a whole grid of points (drawn as lines) moving
-- under [2 1; 1 2], no background.
--
-- Adapted from 3Blue1Brown's "Linear transformations and matrices"
-- (_2016/eola/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
return function(scene)
  scene:section('An infinite grid', { source = 117 })
  scene:clear()
  local lt = scene:setup_linear_transformation({
    clear = false,
    include_background_plane = false,
    foreground_plane_kwargs = { x_range = { -14, 14, 1 }, y_range = { -8, 8, 1 }, faded_line_ratio = 1 },
    show_basis_vectors = false,
  })
  scene:play(m.Create(lt.plane, { run_time = 3, lag_ratio = 0.5 }))
  scene:wait()
  lt:apply_transposed_matrix({ { 2, 1 }, { 1, 2 } })
  scene:wait()
end
