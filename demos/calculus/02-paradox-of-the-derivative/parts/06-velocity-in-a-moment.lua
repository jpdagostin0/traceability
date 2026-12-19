-- VelocityInAMomentMakesNoSense: Randolph, confused by "velocity in a
-- moment".
--
-- Adapted from 3Blue1Brown's "The paradox of the derivative"
-- (_2017/eoc/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Velocity in a moment?', { source = 206 })
  scene:clear()
  local randy = m.Randolph()
  randy:next_to(m.ORIGIN, m.DL)
  local words = m.TexText('Velocity in \\\\ a moment')
  words:next_to(randy, m.UR)
  randy:look_at(words)
  local q_marks = m.TexText('???'):next_to(randy, m.UP)
  scene:add(randy)
  scene:play(randy:animate():change_mode('confused'), m.Write(words))
  scene:play(m.Blink(randy))
  scene:play(m.Write(q_marks))
  scene:play(m.Blink(randy))
  scene:wait()
end
