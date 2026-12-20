-- GeometricInterpretationNegative: when the projection points against v,
-- the dot product is negative.
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local G = require 'parts.geometric'

return function(scene)
  scene:section('A projection pointing the other way', { source = 106 })
  G.run(scene, { v_coords = { 3, 1 }, w_coords = { -1, -2 }, v_color = m.YELLOW, w_color = m.MAROON_B,
    -- The video cuts in once w is projected.
    skip = { symbols = true, vectors = true, line = true, lengths = true } })
end
