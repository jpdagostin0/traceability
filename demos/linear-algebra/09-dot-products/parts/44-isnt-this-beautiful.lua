-- IsntThisBeautiful: isn't this beautiful? It's called duality.
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section("Isn't this beautiful?", { source = 729 })
  local staging = C.teacher_students(scene)
  staging:get_teacher():look(m.DL)
  staging:teacher_says(m.TexText("Isn't this", 'beautiful', { arg_separator = ' ' }), { target_mode = 'surprised' })
  for _, student in ipairs(staging:get_students()) do
    scene:play(m.ApplyMethod(student, function(c) c:change_mode('happy') end))
  end
  staging:blink()
  local duality_words = m.TexText("It's called", 'duality', { arg_separator = ' ' })
  duality_words[2]:set_color_by_gradient(m.BLUE, m.YELLOW)
  staging:teacher_says(duality_words)
  staging:blink()
end
