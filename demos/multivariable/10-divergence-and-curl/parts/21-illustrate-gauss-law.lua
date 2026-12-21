-- IllustrateGaussLaw: a proton and an electron with the field they make;
-- the view zooms in and the imagined fluid springs from the positive charge
-- and drains into the negative one. The video shows it zoomed in, in a framed
-- inset beside the equations (parts/maxwell.lua `X.inset`).
--
-- Adapted from 3Blue1Brown's "Divergence and curl" (_2018/div_curl.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local D = require 'parts.div_curl'
local X = require 'parts.maxwell'

return function(scene)
  scene:section('Charges as sources and sinks', { source = 378 })
  local particles = m.VGroup(D.get_proton(0.1), D.get_electron(0.1))
  particles:arrange(m.RIGHT, 2.25)
  particles:move_to(X.at(m.UP * 0.25))
  local pairs_ = { { particles[1]:get_center(), 1 }, { particles[2]:get_center(), -1 } }
  local func = D.get_force_field_func(pairs_)
  local o = X.INSET_ORIGIN
  local field = m.VectorField(func, { x_min = -8, x_max = 8, y_min = o[2] - 4, y_max = o[2] + 4,
    length_func = function() return 0.3 end, min_magnitude = 0, max_magnitude = 1 })
  scene:add(field, particles)
  local camera, display = X.inset(scene, m.FRAME_WIDTH)
  scene:play(m.FadeIn(display))
  scene:wait(2)
  -- zoom_in: the inset's frame shrinks to 4 units wide.
  scene:play(camera.frame:animate():scale(4 / m.FRAME_WIDTH), { run_time = 2 })
  scene:remove(camera.frame)
  -- show_flow
  local lines = m.StreamLines(func, {
    start_points_generator_config = { x_min = -2, x_max = 2, y_min = o[2] - 1.5, y_max = o[2] + 1.5, delta_x = 0.15, delta_y = 0.15 },
    colors = { m.BLUE_E, m.BLUE_D, m.BLUE_C }, stroke_width = 3, virtual_time = 5, min_magnitude = 0, max_magnitude = 1,
  })
  scene:add(m.AnimatedStreamLines(lines, { line_anim_class = 'ShowPassingFlashWithThinningStrokeWidth' }))
  scene:wait(7)
end
