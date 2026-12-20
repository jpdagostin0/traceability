-- WhyAreWeDoingThis: a student asks why (stand-in pi creatures).
--
-- Adapted from 3Blue1Brown's "Cross products in the light of linear
-- transformations" (_2016/eola/chapter8p2.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Why are we doing this?', { source = 357 })
  C.cutaway(scene, function()
    local staging = m.TeacherStudents(scene)
    scene:add(staging:get_pi_creatures())
    staging:student_says('Um...why are \\\\ we doing this?', { target_mode = 'confused' })
    staging:blink(staging:get_students()[2])
    scene:wait(2)
    scene:section('Where does this come from?', { source = 360 })
    staging:get_teacher():change_mode('erm')
    staging:play_student_changes({ 'plain', 'confused', 'raise_left_hand' })
    staging:blink()
    scene:wait(4)
    -- These sections run longer than the video's: the narration needs the
    -- time.
    scene:section('Out of the blue', { source = 364 })
    staging:play_student_changes({ 'pondering', 'confused', 'raise_left_hand' })
    staging:blink(staging:get_students()[1])
    scene:wait(3.5)
    scene:section('The key', { source = 367 })
    staging:blink()
    scene:wait(5)
  end)
end
