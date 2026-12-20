-- AskIfThatsBetter: "Is that better?"
--
-- Adapted from 3Blue1Brown's "A quick trick for computing eigenvalues"
-- (_2021/quick_eigen.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'Is that better?', 270)
  local randy = m.Randolph({ height = 2 })
  randy:to_edge(m.DOWN)
  randy:change('pondering', m.UL)
  scene:add(m.BackgroundRectangle(randy, { fill_opacity = 1 }), randy)
  scene:play(m.PiCreatureSays(randy, 'Is that better?', { target_mode = 'sassy', look_at = m.UL }))
  scene:play(m.Blink(randy))
  scene:wait()
  scene:play(m.RemovePiCreatureBubble(randy, { target_mode = 'thinking' }))
  scene:wait(2)
  scene:play(randy:animate():change('pondering', m.UL))
  scene:play(m.Blink(randy))
  scene:wait(7)
end
