-- IntroduceProductAsArea: sin(x) x squared as the area of a box with
-- adjustable sides, the three strips a nudge dx adds, df = sin(x) d(x^2) +
-- x^2 d(sin(x)), the product rule, its form for any g and h, and the
-- mnemonic. WriteDXSquared, a short insert in the video, is shown inside
-- ignore_corner (see parts/product.lua).
--
-- Adapted from 3Blue1Brown's "Visualizing the chain rule and product rule"
-- (_2017/eoc/chapter4.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local P = require 'parts.product'

return function(scene)
  scene:section('A product as an area', { source = 263 })
  scene:clear()
  local s = P.new(scene)
  P.introduce_box(s)
  scene:section('The top side changes as sin(x)', { source = 293 })
  P.talk_though_sine(s)
  scene:section('f(x) is the area of the box', { source = 313 })
  P.define_f_of_x(s)
  scene:section('Nudge x by dx', { source = 327 })
  P.nudge_x(s)
  P.write_df(s)
  scene:section('Beefy changes, small in principle', { source = 383 })
  P.show_thinner_dx(s)
  scene:section('Expand the derivative', { source = 405 })
  P.expand_derivative(s)
  scene:section('Any two functions g and h', { source = 437 })
  P.write_derivative_abstractly(s)
  scene:section('A mnemonic', { source = 447 })
  P.write_mneumonic(s)
end
