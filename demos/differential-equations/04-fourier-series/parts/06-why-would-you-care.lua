-- WhyWouldYouCare (_2019/diffyq/part4/pi_creature_scenes.py).
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series?" (DE4,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- "Who cares!": a student objects, the teacher points at the screen, where
-- the video plays a clip of a temperature graph on a rod (drawn here).
local m = require 'manim'
local R = require 'parts.rods'

return function(scene)
  scene:section('Who cares?', { source = 144 })
  scene:clear()
  local s = m.TeacherStudents(scene)
  scene:add(s.creatures)
  local screen = s:get_screen()
  s:student_says('Who cares!', { target_mode = 'sassy', index = 3 })
  s.teacher:change_mode('guilty')
  scene:wait()
  local clip = m.Screen({
    height = screen:get_height(),
    content = function()
      local axes = R.axes({ x_length = 6, y_length = 3 })
      local function f(x) return 0.7 * math.cos(2 * math.pi * x) + 0.3 * math.cos(5 * math.pi * x) end
      return m.VGroup(axes, R.temp_graph(axes, f), R.rod(axes, 0, 1, f, 20))
    end,
  })
  clip:move_to(screen)
  s:remove_bubbles()
  s.teacher:change_mode('raise_right_hand')
  scene:play(m.FadeIn(clip, { shift = m.DOWN }))
  s:play_student_changes({ 'pondering', 'erm', 'thinking' }, { look_at = screen })
  s:look_at(screen)
  scene:wait(1)
end
