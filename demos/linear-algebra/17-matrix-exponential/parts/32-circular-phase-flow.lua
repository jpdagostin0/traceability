-- CircularPhaseFlow with CircularFlowEvaluation: the rotation field of
-- the main example, its flow carrying a square around, and e^{Mt} beside it.
--
-- Adapted from 3Blue1Brown's "How (and why) to raise e to the power of a
-- matrix | DE6" (_2021/matrix_exp.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local F = require 'parts.phase_flow_scene'

return function(scene)
  scene:section('The rotation field', { source = 1413 })
  F.play(scene, { { 0, -1 }, { 1, 0 } }, 11, { magnitude_range = { 0.5, 8 } })
end
