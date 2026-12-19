-- TranslationOfInformation, up to the general formula: cos's derivatives
-- at 0 cycle through 1, 0, -1, 0 and become the Taylor polynomial's
-- coefficients over n!; then any f, its derivatives at 0 in their place.
--
-- Adapted from 3Blue1Brown's "Taylor series" (_2017/eoc/chapter10.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local T = require 'parts.translation'

return function(scene)
  scene:section('Derivative information at a point', { source = 626 })
  scene:clear()
  local p = T.new()
  T.add_background(scene, p)
  T.mention_information_exchange(scene, p)
  scene:section("Cosine's derivatives cycle", { source = 641 })
  T.show_derivative_pattern(scene, p)
  scene:section('Coefficients from derivatives', { source = 674 })
  T.show_polynomial(scene, p)
  scene:section('Taylor polynomials', { source = 707 })
  T.name_taylor_polynomial(scene, p)
  scene:section('Any function', { source = 713 })
  T.draw_new_function_graph(scene, p)
  T.write_general_function_derivative(scene, p)
  scene:section('The general formula', { source = 727 })
  T.replace_coefficients_in_generality(scene, p)
  T.last = p
end
