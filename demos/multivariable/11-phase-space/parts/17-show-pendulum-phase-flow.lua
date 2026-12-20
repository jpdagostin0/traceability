-- IntroduceVectorField.show_trajectory and ShowPendulumPhaseFlow
-- (phase_space.py): the state flows along the field, then stream
-- lines everywhere: the phase flow of the pendulum.
--
-- Adapted from 3Blue1Brown's "Differential equations, a tourist's guide"
-- (_2019/diffyq/part1/ of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local P = require 'parts.phase'

return function(scene)
  -- IntroduceVectorField.show_trajectory: back to the field.
  scene:section('Following the field', { source = 925 })
  local ph = scene.phase
  C.resume(scene, ph.saved)
  scene:wait(2)
  local seg = ph.driver:flow(40)
  scene:add(P.trajectory(scene, ph.plane, seg, { color = m.WHITE, stroke_width = 3 }), ph.dot)
  scene:wait(12)
  ph.state.pendulum:unfollow(scene)

  -- ShowPendulumPhaseFlow: a wider plane (0.8 per unit of theta, -9..9).
  scene:section('Phase flow', { source = 957 })
  C.reset(scene)
  local plane = P.plane({ x_max = 9 * 0.8 / 0.8, x_unit = 0.8 })
  local field = m.VectorField(P.field_func(plane, P.BIG), { max_magnitude = 3 })
  scene:add(plane, field)
  local lines = m.StreamLines(P.fast_field_func(P.BIG, nil, 0.8, 1), { delta_x = 0.7, delta_y = 0.7, x_min = -7.5,
    x_max = 7.5, max_magnitude = 3, stroke_width = 2 })
  scene:add(m.AnimatedStreamLines(lines, {
    line_anim_class = 'ShowPassingFlashWithThinningStrokeWidth', line_anim_config = { run_time = 3, n_segments = 3 } }))
  scene:wait(12)
end
