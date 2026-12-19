-- ClassicProofFrame: a VideoWrapper titled with the proof's author.
--
-- Adapted from 3Blue1Brown's "Why pi is in the normal distribution (beyond
-- integral tricks)" (_2023/gauss_int/supplements.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'A classic proof', 75)
  C.video_wrapper(scene, 'A classic proof, due to Poisson', 4)
end
