-- HyperbolicPhaseFlow with HyperbolicFlowEvaluation: the flow of
-- [[0, 1], [1, 0]] squishes along one diagonal and stretches along the
-- other, more and more as t grows.
--
-- Adapted from 3Blue1Brown's "How (and why) to raise e to the power of a
-- matrix | DE6" (_2021/matrix_exp.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local F = require 'parts.phase_flow_scene'

return function(scene)
  scene:section('Squish one diagonal, stretch the other', { source = 1478 })
  F.play(scene, { { 0, 1 }, { 1, 0 } }, 21)
end
