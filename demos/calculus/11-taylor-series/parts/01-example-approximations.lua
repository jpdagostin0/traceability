-- ExampleApproximation, ExampleApproximationWithSine and
-- ExampleApproximationWithExp: polynomials of rising order hugging e^(-x^2),
-- sin(x) and e^x near x = 0.
--
-- Adapted from 3Blue1Brown's "Taylor series" (_2017/eoc/chapter10.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local G = require 'parts.graph'

return function(scene)
  scene:section('Approximating e to the minus x squared', { source = 14 })
  scene:clear()
  G.example_approximation(scene, G.new('ExampleApproximation'))
  scene:section('Approximating sine', { source = 19 })
  scene:clear()
  G.example_approximation(scene, G.new('ExampleApproximationWithSine'))
  scene:section('Approximating e to the x', { source = 24 })
  scene:clear()
  G.example_approximation(scene, G.new('ExampleApproximationWithExp'))
end
