-- LeaveItToComputers (first half): a random 3x3 system, and the teacher
-- shrugs that the computer can handle it. The rest of the class plays after
-- ShowComputer (parts/03).
--
-- Adapted from 3Blue1Brown's "Cramer's rule, explained geometrically"
-- (_2018/cramer.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

-- A fixed draw of LinearSystem's random integers (random_seed 1 in manim).
local MATRIX = { { 4, -8, 3 }, { 2, 0, -5 }, { 7, -1, 6 } }
local OUTPUT = { -3, 9, 2 }

return function(scene, ctx)
  scene:section('Leave it to computers', { source = 11 })
  local staging = C.teacher_students(scene)
  local system = C.LinearSystem(MATRIX, OUTPUT, { height = 3 })
  system:next_to(staging:get_pi_creatures(), m.UP)
  system:generate_target()
  system.target:scale(0.5)
  system.target:to_corner(m.UL)

  staging.teacher:change_mode('raise_right_hand')
  scene:play(m.Write(system))
  scene:wait(2)
  staging:teacher_says('Let the computer \\\\ handle it', {
    target_mode = 'shruggie', added_anims = { m.MoveToTarget(system, { path_arc = 90 * m.DEGREES }) },
  })
  staging:play_student_changes({ 'confused', 'confused', 'confused' })
  scene:wait(2)
  ctx.staging, ctx.system = staging, system
  ctx.saved = {}
  for i, mob in ipairs(scene.mobjects) do ctx.saved[i] = mob end
end
