-- AreaUnderParabola: the area under x squared from 0 to 3, approximated by
-- thinner rectangles, the right end made a variable x, and A(x), the
-- "integral" of x squared.
--
-- Adapted from 3Blue1Brown's "The essence of calculus" (_2017/eoc/chapter1.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local P = require 'parts.parabola'

return function(scene)
  scene:section('The area under a parabola', { source = 595 })
  scene:clear()
  local p = P.new()
  P.setup_axes(scene, p)
  P.show_graph(scene, p)
  scene:section('Rectangles under x squared', { source = 600 })
  P.show_area(scene, p)
  scene:section('What is the area?', { source = 604 })
  P.ask_about_area(scene, p)
  scene:section('A hard question', { source = 612 })
  P.show_confusion(scene, p)
  scene:section('A variable right end', { source = 615 })
  P.show_variable_endpoint(scene, p)
  scene:section('The integral of x squared', { source = 635 })
  P.name_integral(scene, p)
end
