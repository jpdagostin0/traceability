-- Pendulum: a swinging pendulum, the height R(1 - cos theta) of its
-- weight, and cos theta replaced by 1 - theta^2/2.
--
-- Adapted from 3Blue1Brown's "Taylor series" (_2017/eoc/chapter10.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local P = require 'parts.pendulum'

return function(scene)
  scene:section('A pendulum', { source = 29 })
  scene:clear()
  local p = P.new()
  P.draw_pendulum(scene, p)
  P.show_oscillation(scene, p)
  scene:section('The height of the weight', { source = 41 })
  P.show_height(scene, p)
  scene:section('An awkward cosine', { source = 53 })
  P.get_angry_at_cosine(scene, p)
  scene:section('cos theta is about 1 - theta squared over 2', { source = 67 })
  P.substitute_approximation(scene, p)
  scene:section('Out of left field?', { source = 76 })
  P.show_confusion(scene, p)
end
