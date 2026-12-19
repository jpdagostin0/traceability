-- NoComputations: no computations here; search Gaussian elimination and row echelon form.
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (_2016/eola/chapter6.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('No computations', { source = 27 })
  local staging = C.teacher_students(scene)
  staging:student_says('Will you cover \\\\ computations?', { target_mode = 'raise_left_hand' })
  staging:blink()
  staging:teacher_says('Well...uh...no', { target_mode = 'guilty' })
  staging:play_student_changes({ 'dejected', 'confused', 'angry' })
  staging:blink()
  scene:wait()
  local bubble = staging.bubbles[staging.teacher]
  local new_words = m.TexText('Search', '“Gaussian elimination” \\\\', 'and', '“Row echelon form”', { arg_separator = ' ' })
  new_words[2]:set_color(m.YELLOW)
  new_words[4]:set_color(m.GREEN)
  new_words:move_to(bubble.content)
  if new_words:get_width() > bubble.shape:get_width() * 0.8 then
    new_words:set_width(bubble.shape:get_width() * 0.8)
  end
  scene:play(m.Transform(bubble.content, new_words))
  staging:play_student_changes({ 'pondering', 'pondering', 'pondering' })
  staging:blink()
  scene:wait(3)
end
