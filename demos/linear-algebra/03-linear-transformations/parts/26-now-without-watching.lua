-- NowWithoutWatching: now deduce it without watching.
--
-- Adapted from 3Blue1Brown's "Linear transformations and matrices"
-- (_2016/eola/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
return function(scene)
  scene:section('Now without watching', { source = 333 })
  scene:clear()
  local text = m.TexText('Now without watching...')
  text:to_edge(m.UP)
  local randy = m.Randolph()
  randy:change_mode('pondering')
  scene:add(randy)
  scene:play(m.Write(text, { run_time = 1 }))
  scene:play(m.Blink(randy))
  scene:wait(2)
end
