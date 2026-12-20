-- IllustrateGaussLaw: a proton and an electron with the field they make;
-- the view zooms in and the imagined fluid springs from the positive charge
-- and drains into the negative one.
--
-- Adapted from 3Blue1Brown's "Divergence and curl" (_2018/div_curl.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local D = require 'parts.div_curl'

return function(scene)
  scene:section('Charges as sources and sinks', { source = 378 })
  scene:clear()
  local particles = m.VGroup(D.get_proton(0.1), D.get_electron(0.1))
  particles:arrange(m.RIGHT, 2.25)
  particles:shift(m.UP * 0.25)
  local pairs_ = { { particles[1]:get_center(), 1 }, { particles[2]:get_center(), -1 } }
  local func = D.get_force_field_func(pairs_)
  local field = m.VectorField(func, { length_func = function() return 0.3 end, min_magnitude = 0, max_magnitude = 1 })
  scene:add_foreground_mobjects(field, particles)
  -- zoom_in: the frame shrinks to 4 units wide.
  scene:move_camera({ zoom = m.FRAME_WIDTH / 4, focus = m.ORIGIN, run_time = 2 })
  -- show_flow
  local lines = m.StreamLines(func, {
    start_points_generator_config = { x_min = -2, x_max = 2, y_min = -1.5, y_max = 1.5, delta_x = 0.15, delta_y = 0.15 },
    colors = { m.BLUE_E, m.BLUE_D, m.BLUE_C }, stroke_width = 3, virtual_time = 5, min_magnitude = 0, max_magnitude = 1,
  })
  scene:add(m.AnimatedStreamLines(lines, { line_anim_class = 'ShowPassingFlashWithThinningStrokeWidth' }))
  scene:wait(10)
  scene:set_camera_orientation({ zoom = 1, focus = m.ORIGIN })
end
