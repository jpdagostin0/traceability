-- TwoDGaussianAsADistribution: a distribution in the plane: darts, and its graph.
--
-- Adapted from 3Blue1Brown's "Why pi is in the normal distribution (beyond
-- integral tricks)" (_2023/gauss_int/herschel.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
--
-- Its last beats (the radial symmetry) play later as a cutaway in
-- TwoProperties, where the video shows them; see parts/two_d_gaussian.lua.
local m = require 'manim'
local C = require 'parts.common'

local D = require 'parts.two_d_gaussian'

return function(scene)
  C.start(scene, 'A distribution in two dimensions', 795)
  D.intro(scene)
end
