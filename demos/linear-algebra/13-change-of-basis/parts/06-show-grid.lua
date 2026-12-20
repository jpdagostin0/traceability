-- ShowGrid: the square grid we always draw, wobbled by a wave, then i-hat
-- and j-hat.
--
-- Adapted from 3Blue1Brown's "Change of basis" (_2016/eola/chapter9.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local function plane_wave_homotopy(x, y, z, t)
  local norm = math.sqrt(x * x + y * y)
  local tau = 5 + (-5 - 5) * t + norm / m.FRAME_X_RADIUS
  local alpha = 1 / (1 + math.exp(-tau))
  return x, y + 0.5 * math.sin(2 * math.pi * alpha) - t * m.SMALL_BUFF / 2, z
end

return function(scene)
  scene:section('The square grid', { source = 203 })
  scene:setup_linear_transformation({ include_background_plane = false })
  scene:remove(scene.i_hat, scene.j_hat)
  scene:wait()
  scene.plane:prepare_for_nonlinear_transform()
  scene.plane:save_state()
  scene:play(m.Homotopy(plane_wave_homotopy, scene.plane, { run_time = 3 }))
  scene:play(m.Restore(scene.plane))
  for _, vect in ipairs({ scene.i_hat, scene.j_hat }) do scene:play(m.ShowCreation(vect)) end
  scene:wait()
end
