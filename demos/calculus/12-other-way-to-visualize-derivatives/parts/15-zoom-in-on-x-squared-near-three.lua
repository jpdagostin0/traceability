-- ZoomInOnXSquaredNearThree: near 3, x^2 stretches by about 6: df/dx(3) = 6.
--
-- Adapted from 3Blue1Brown's "The other way to visualize derivatives"
-- (_2018/alt_calc.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local NT = require 'parts.numberline'
local X = require 'parts.x-squared'

return function(scene)
  scene:section('Near 3: stretched by 6', { source = 226 })
  local s = X.setup_after_mapping(scene, { zoomed_display_width = 4 })
  local func = X.func
  local zoom_words = X.zoom_words(s, 'Zoomed view \\\\ near 3')
  local x = 3
  local local_sample_dots = NT.get_local_sample_dots(s, x)
  local local_coordinate_values = NT.get_local_coordinate_values(s, x, 0.1)
  local target_coordinate_values = NT.get_local_coordinate_values(s, func(x), 0.1)
  local color = X.middle_color(s)
  local ghost_copies = s.sample_dot_ghosts:copy()
  local stretch_words = NT.get_stretch_words(s, 6, color, false)
  stretch_words:set_z_index(101)
  local deriv_equation = NT.get_deriv_equation(s, 3, 6, color)
  scene:add(deriv_equation)
  local first_added_anims = nil
  NT.zoom_in_on_input(s, x, { pop_out = false, local_sample_dots = local_sample_dots,
    local_coordinate_values = local_coordinate_values, first_added_anims = first_added_anims })
  scene:play(m.Write(zoom_words, { run_time = 1 }))
  scene:wait()
  NT.apply_function(s, func, { apply_function_to_number_line = false, sample_dots = ghost_copies,
    local_sample_dots = local_sample_dots, target_coordinate_values = target_coordinate_values,
    added_anims = { m.Write(stretch_words) } })
  scene:remove(ghost_copies)
  scene:wait(2)
end
