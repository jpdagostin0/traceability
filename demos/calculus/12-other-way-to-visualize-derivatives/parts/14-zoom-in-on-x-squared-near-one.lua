-- ZoomInOnXSquaredNearOne: a zoomed view of the points near 1 under x^2,
-- stretched out by about 2; zooming in further makes it look exactly like
-- multiplying by 2, which is what df/dx(1) = 2 means.
--
-- Adapted from 3Blue1Brown's "The other way to visualize derivatives"
-- (_2018/alt_calc.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local NT = require 'parts.numberline'
local X = require 'parts.x-squared'

return function(scene)
  scene:section('Zoom in near 1', { source = 192 })
  local s = X.setup_after_mapping(scene)
  local func = X.func
  local zoom_words = X.zoom_words(s, 'Zoomed view \\\\ near 1')
  local x = 1
  local local_sample_dots = NT.get_local_sample_dots(s, x)
  local local_coords = NT.get_local_coordinate_values(s, x, 0.1)
  local frame = s.frame
  local ghost_copies = s.sample_dot_ghosts:copy()

  NT.zoom_in_on_input(s, x, { local_sample_dots = local_sample_dots, local_coordinate_values = local_coords })
  scene:play(m.FadeIn(zoom_words))
  scene:wait()
  local_sample_dots:save_state()
  frame:save_state()
  s.zcbr:save_state()
  s.mini_line:save_state()
  NT.apply_function(s, func, { apply_function_to_number_line = false, sample_dots = ghost_copies,
    local_sample_dots = local_sample_dots, target_coordinate_values = local_coords })
  scene:remove(ghost_copies)
  scene:wait()

  -- Go back
  scene:play(m.Restore(frame), m.Restore(s.zcbr), m.Restore(s.mini_line), m.Restore(local_sample_dots))
  scene:wait()

  -- Zoom in even more
  scene:section('Zoom in closer', { source = 209 })
  local extra = 0.3
  local coords = s.local_coordinates
  local one_group = m.VGroup(coords.tick_marks[2], coords.numbers[2])
  local all_other = m.VGroup(coords.tick_marks[1], coords.tick_marks[3], coords.numbers[1], coords.numbers[3],
    s.local_target_coordinates)
  scene:play(frame:animate():scale(extra), s.zcbr:animate():scale(extra))
  local new_local_sample_dots = NT.get_local_sample_dots(s, x, { delta_x = 0.005 })
  new_local_sample_dots:set_z_index(51)
  local new_values = NT.get_local_coordinate_values(s, x, 0.02)
  local new_coords = NT.get_local_coordinates(s, s.input_line, new_values)
  local shrink = {}
  for _, dot in ipairs(local_sample_dots.submobjects) do shrink[#shrink + 1] = dot:animate():scale(extra) end
  scene:play(m.Write(new_coords), m.Write(new_local_sample_dots),
    one_group:animate():scale(extra, { about_point = NT.get_input_point(s, 1) }), m.FadeOut(all_other), unpack(shrink))
  NT.zcbr_remove(s, one_group, local_sample_dots, coords, s.local_target_coordinates)
  s.zcbr_group[#s.zcbr_group + 1] = new_coords
  s.zcbr_group[#s.zcbr_group + 1] = new_local_sample_dots

  -- Transform new zoomed view
  local stretch_by_two_words = NT.get_stretch_words(s, 2)
  stretch_by_two_words:set_z_index(101)
  local ghost_copies2 = s.sample_dot_ghosts:copy()
  NT.apply_function(s, func, { apply_function_to_number_line = false, sample_dots = ghost_copies2,
    local_sample_dots = new_local_sample_dots, target_coordinate_values = new_values,
    added_anims = { m.FadeIn(stretch_by_two_words) } })
  scene:remove(ghost_copies2)
  scene:wait()

  -- Write derivative
  local deriv_equation = NT.get_deriv_equation(s, 1, 2, m.RED)
  scene:play(m.Write(deriv_equation))
  scene:wait()
end
