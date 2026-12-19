-- InvertNonInvertable: no function unsquishes a line into a plane.
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (_2016/eola/chapter6.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('No function does this', { source = 412 })
  scene:setup_linear_transformation()
  local det_text = m.Tex('\\det(A) = 0')
  det_text:scale(1.5)
  det_text:to_corner(m.UL)
  det_text:add_background_rectangle()
  scene:add_foreground_mobject(det_text)
  local t_matrix = { { 2, 1 }, { -2, -1 } }
  local no_func = m.TexText('No function does this')
  no_func:shift(m.UP * 2)
  no_func:set_color(m.RED)
  no_func:add_background_rectangle()
  local grid = m.VGroup(scene.plane, scene.i_hat, scene.j_hat)
  grid:save_state()
  scene:apply_transposed_matrix(t_matrix, { path_arc = 0 })
  scene:wait()
  scene:play(m.Write(no_func, { run_time = 1 }))
  scene:add_foreground_mobject(no_func)
  scene:play(m.Restore(grid), { run_time = 3 })
  scene:wait()
end
