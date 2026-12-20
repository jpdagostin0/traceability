-- The next and final video: abstract vector spaces (the end card is not in the source file).
--
-- Adapted from 3Blue1Brown's "Eigenvectors and eigenvalues" (_2016/eola/chapter10.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Next: abstract vector spaces', { source = 1000 })
  scene:clear()
  local title = m.TexText('Next video: Abstract vector spaces')
  title:to_edge(m.UP)
  local rect = m.Rectangle({ width = 16, height = 9, color = m.BLUE })
  rect:set_height(5)
  rect:next_to(title, m.DOWN, m.MED_SMALL_BUFF)
  scene:play(m.Write(title), m.Create(rect))
  scene:wait(4)
end
