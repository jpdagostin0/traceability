-- ZoomInMoreAndMoreToZero: the view near 0 zoomed 10x, 100x, 1000x and
-- 10000x in turn: what counts is the limit as the zoom grows.
--
-- Adapted from 3Blue1Brown's "The other way to visualize derivatives"
-- (_2018/alt_calc.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local NT = require 'parts.numberline'
local X = require 'parts.x-squared'

return function(scene)
  scene:section('Zooming in more and more', { source = 285 })
  local s = X.setup_after_mapping(scene, { zoom_factor = 0.1, zoomed_display_width = 4 })
  local x = 0
  local color = X.middle_color(s)
  scene:add(NT.get_deriv_equation(s, x, 0, color))
  local frame = s.frame
  local display_height = s.display:get_height()
  local last_sample_dots, last_coords, last_zoom_words = m.VGroup(), m.VGroup(), nil
  for _, factor in ipairs({ 0.1, 0.01, 0.001, 0.0001 }) do
    frame:save_state()
    frame:set_height(factor * display_height)
    s.cfg.local_coordinate_num_decimal_places = math.floor(-math.log10(factor) + 0.5)
    local label = ({ [0.1] = '10', [0.01] = '100', [0.001] = '1,000', [0.0001] = '10,000' })[factor]
    local zoom_words = m.TexText('Zoomed', label .. 'x \\\\', 'near 0', { arg_separator = ' ' })
    zoom_words:next_to(s.display, m.DOWN)
    zoom_words:shift_onto_screen()
    local sample_dots = NT.get_local_sample_dots(s, x)
    local coords = NT.get_local_coordinate_values(s, x, factor)
    frame:become(frame.saved_state)
    local added = { last_sample_dots:animate():fade(1), last_coords:animate():fade(1) }
    if last_zoom_words then
      added[#added + 1] = m.ReplacementTransform(last_zoom_words, zoom_words)
    else
      added[#added + 1] = m.FadeIn(zoom_words)
    end
    NT.zoom_in_on_input(s, x, { local_sample_dots = sample_dots, local_coordinate_values = coords,
      pop_out = false, zoom_factor = factor, first_added_anims = added })
    scene:wait()
    last_sample_dots, last_coords, last_zoom_words = sample_dots, s.local_coordinates, zoom_words
  end
end
