-- ExamplesStart: where the worked examples begin.
--
-- Adapted from 3Blue1Brown's "A quick trick for computing eigenvalues"
-- (_2021/quick_eigen.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'Examples start at 4:53', 14)
  local words = m.TexText('Examples start\\\\ at', ' 4:53', { arg_separator = ' ' })
  words:set_width(8)
  words[2]:set_color(m.YELLOW)
  scene:play(m.Write(words, { run_time = 1 }))
  scene:play(m.FlashAround(words[2], { stroke_width = 8 }))
  scene:wait()
end
