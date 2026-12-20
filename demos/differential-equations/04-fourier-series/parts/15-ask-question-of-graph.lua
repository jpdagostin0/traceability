-- AskQuestionOfGraph (_2019/diffyq/part4/staging.py).
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series?" (DE4,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- A pi creature asks a graph: what sine waves are you made of?
local m = require 'manim'

return function(scene)
  scene:section('Asking a new question', { source = 349 })
  scene:clear()
  local randy = m.Randolph():to_corner(m.DL)
  scene:add(randy)
  scene:play(m.PiCreatureSays(randy, 'What sine waves\\\\are you made of?', { target_mode = 'sassy' }))
  scene:wait(2)
  randy:change_mode('pondering')
  scene:play(randy:animate():look_at(randy.bubble:get_right()))
  scene:wait(2)
end
