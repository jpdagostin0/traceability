-- ZoomInOnXSquaredNearOneFourth: near 1/4, x^2 squishes by about 1/2.
--
-- Adapted from 3Blue1Brown's "The other way to visualize derivatives"
-- (_2018/alt_calc.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local NT = require 'parts.numberline'
local X = require 'parts.x-squared'

return function(scene)
  scene:section('Near 1/4: squished by 1/2', { source = 238 })
  local s = X.setup_after_mapping(scene, { zoom_factor = 0.01, local_coordinate_num_decimal_places = 4, zoomed_display_width = 4, default_delta_x = 0.25 })
  local func = X.func
  local zoom_words = X.zoom_words(s, 'Zoomed view \\\\ near $1/4$')
  local x = 0.25
  local local_sample_dots = NT.get_local_sample_dots(s, x, { sample_radius = 2.5 * s.frame:get_width() })
  local local_coordinate_values = NT.get_local_coordinate_values(s, x, 0.01)
  local target_coordinate_values = NT.get_local_coordinate_values(s, func(x), 0.01)
  local color = m.RED
  local ghost_copies = s.sample_dot_ghosts:copy()
  local stretch_words = NT.get_stretch_words(s, '1/2', color, true)
  stretch_words:set_z_index(101)
  local deriv_equation = NT.get_deriv_equation(s, '1/4', '1/2', color)
  scene:add(deriv_equation)
  local one_fourth_point = NT.get_input_point(s, x)
  local one_fourth_arrow = m.Vector(m.UP * 0.5, { color = m.WHITE })
  one_fourth_arrow:next_to(one_fourth_point, m.DOWN, m.SMALL_BUFF)
  local one_fourth_label = m.Tex('0.25', { font_size = 36 })
  one_fourth_label:next_to(one_fourth_arrow, m.DOWN, m.SMALL_BUFF)
  local first_added_anims = { m.FadeIn(one_fourth_label), m.GrowArrow(one_fourth_arrow) }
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
