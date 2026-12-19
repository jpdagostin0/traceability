-- ZoomInOnXSquaredNearZero and its 100x, 1000x and 10000x variants: x^2
-- seen through ever stronger zooms around 0 (CONFIG `zoom_factor`,
-- `local_coordinate_num_decimal_places`, `scale_by_term`).
--
-- Adapted from 3Blue1Brown's "The other way to visualize derivatives"
-- (_2018/alt_calc.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local NT = require 'parts.numberline'
local X = require 'parts.x-squared'

--- Commas in thousands, as Python's "{:,}".
local function with_commas(n)
  local s = tostring(n)
  while true do
    local k
    s, k = s:gsub('^(%d+)(%d%d%d)', '%1,%2')
    if k == 0 then return s end
  end
end

return function(scene, cfg)
  local zf = cfg.zoom_factor or 0.1
  local s = X.setup_after_mapping(scene, { zoom_factor = zf, zoomed_display_width = 4,
    local_coordinate_num_decimal_places = cfg.places or 2 })
  local func = X.func
  local zoom_words = X.zoom_words(s, 'Zoomed ' .. with_commas(math.floor(1 / zf + 0.5)) .. 'x \\\\ near 0')
  local x = 0
  local local_sample_dots = NT.get_local_sample_dots(s, x, { sample_radius = 2 * s.frame:get_width() })
  local local_coordinate_values = NT.get_local_coordinate_values(s, x, zf)
  local color = X.middle_color(s)
  local ghost_copies = s.sample_dot_ghosts:copy()
  local stretch_words = NT.get_stretch_words(s, cfg.scale_by_term or '???', color, true)
  stretch_words:set_z_index(101)
  local deriv_equation = NT.get_deriv_equation(s, 0, 0, color)
  scene:add(deriv_equation)
  NT.zoom_in_on_input(s, x, { pop_out = false, local_sample_dots = local_sample_dots,
    local_coordinate_values = local_coordinate_values })
  scene:play(m.Write(zoom_words, { run_time = 1 }))
  scene:wait()
  -- MaintainPositionRelativeTo(local_coordinates, frame): they ride down
  -- with the frame.
  local shift = NT.get_output_point(s, 0) - NT.get_input_point(s, 0)
  NT.apply_function(s, func, { apply_function_to_number_line = false, sample_dots = ghost_copies,
    local_sample_dots = local_sample_dots,
    added_anims = { m.Write(stretch_words), s.local_coordinates:animate({ run_time = 3 }):shift(shift) } })
  scene:remove(ghost_copies)
  scene:wait(cfg.final_wait or 2)
end
