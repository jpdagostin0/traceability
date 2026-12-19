-- XSquaredForNegativeInput (zoom_in_on_example): near -2, x^2 stretches
-- and flips the neighbourhood: multiplying by -4, df/dx(-2) = -4.
--
-- Adapted from 3Blue1Brown's "The other way to visualize derivatives"
-- (_2018/alt_calc.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local NT = require 'parts.numberline'
local X = require 'parts.x-squared'
local N = require 'parts.22-x-squared-for-negative-input'

return function(scene)
  scene:section('Near -2: flipped and stretched', { source = 316 })
  local s = N.setup(scene)
  scene:force_skipping()
  N.show_full_transformation(s)
  scene:revert_to_original_skipping_status()

  local x = -2
  local local_sample_dots = NT.get_local_sample_dots(s, x)
  local local_coordinate_values = NT.get_local_coordinate_values(s, x, 0.1)
  local target_coordinate_values = NT.get_local_coordinate_values(s, X.func(x), 0.1)
  local deriv_equation = NT.get_deriv_equation(s, x, 2 * x, m.BLUE)
  local ghost_copies = s.sample_dot_ghosts:copy()
  local scale_words = NT.get_stretch_words(s, -4, m.BLUE)
  scale_words:set_z_index(101)
  NT.zoom_in_on_input(s, x, { local_sample_dots = local_sample_dots,
    local_coordinate_values = local_coordinate_values })
  scene:wait()
  scene:play(m.Write(deriv_equation))
  scene:play(m.Write(scale_words))
  NT.apply_function(s, X.func, { sample_dots = ghost_copies, local_sample_dots = local_sample_dots,
    target_coordinate_values = target_coordinate_values })
  scene:wait()
end
