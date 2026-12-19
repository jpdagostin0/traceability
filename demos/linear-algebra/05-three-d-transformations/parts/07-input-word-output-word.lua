-- InputWordOutputWord: the words "Input", then "Output".
--
-- Adapted from 3Blue1Brown's "Three-dimensional linear transformations"
-- (_2016/eola/footnote.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local S = require 'parts.space'

return function(scene)
  scene:section('Input and output', { source = 81 })
  scene:clear()
  S.flat_camera(scene)
  local input = m.TexText('Input'):scale(2)
  scene:add(input)
  scene:wait(3)
  scene:clear()
  scene:add(m.TexText('Output'):scale(2))
  scene:wait(3)
end
