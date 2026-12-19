-- VectorsOnALine: vectors whose tips sit on a line become dots, then the
-- line itself.
--
-- Adapted from 3Blue1Brown's "Linear combinations, span, and basis vectors"
-- (_2016/eola/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local dots = require 'parts.dots'

return function(scene)
  scene:section('Vectors on a line as points', { source = 288 })
  scene:clear()
  dots.on_a_line(scene)
end
