-- CircuitDiagram (voltages in a circuit) is in chapter6.py, but the video does not use it:
-- while the narration lists voltages in a circuit, it keeps UsefulnessOfMatrices' framed
-- 3D transformation on screen (part 04), so this part only marks the time.
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (_2016/eola/chapter6.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.

return function(scene)
  scene:section('Voltages', { source = 61 })
  -- The port's old visuals here ran 4 s; the timeline keeps that length.
  scene:wait(4)
end
