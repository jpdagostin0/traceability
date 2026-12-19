-- ThreeDOntoLine, RankNumber1, ThreeDOntoPlane, RankNumber2: outputs on a line: rank 1; on a plane: rank 2.
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (_2016/eola/chapter6.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local space = require 'parts.space'

return function(scene)
  scene:section('Rank 1', { source = 486 })
  space.rank_shot(scene, space.LINE, 1)
  scene:section('Rank 2', { source = 495 })
  space.rank_shot(scene, space.PLANE, 2)
end
