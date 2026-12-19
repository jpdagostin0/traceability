-- IHatShear, RankNumber2, ThreeDOntoPlane, RankNumber: a 2x2 matrix of rank 2, a 3x3 of rank 2, then rank 3.
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (_2016/eola/chapter6.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local space = require 'parts.space'

return function(scene)
  scene:section('Rank 2 is the best a 2x2 can be', { source = 508 })
  scene:setup_linear_transformation({ foreground_plane_kwargs = { faded_line_ratio = 0 } })
  local card = space.rank_card(2)
  scene:add_foreground_mobject(card)
  scene:apply_transposed_matrix({ { 1, 1 }, { 0, 1 } })
  scene:wait(5)
  scene:section('Rank 2 for a 3x3', { source = 519 })
  space.rank_shot(scene, space.PLANE, 2)
  scene:section('Rank 3', { source = 527 })
  space.rank_shot(scene, space.A, 3)
end
