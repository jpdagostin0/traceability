-- RotationThenShear (the first class of that name): a quarter turn
-- counterclockwise, followed by a shear.
--
-- Adapted from 3Blue1Brown's "Matrix multiplication as composition"
-- (_2016/eola/chapter4.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('A rotation, then a shear', { source = 127 })
  local lt = C.lt(scene, { foreground_plane_kwargs = C.TALL })
  local rot_words = m.TexText('$90^\\circ$ rotation counterclockwise', { color = m.YELLOW })
  local shear_words = m.TexText('followed by a shear', { color = m.PINK })
  m.VGroup(rot_words, shear_words):arrange(m.DOWN):to_edge(m.UP)
  for _, words in ipairs({ rot_words, shear_words }) do words:add_background_rectangle() end

  scene:play(m.Write(rot_words, { run_time = 1 }))
  lt:add_foreground_mobject(rot_words)
  lt:apply_transposed_matrix(C.ROTATION)
  scene:play(m.Write(shear_words, { run_time = 1 }))
  lt:add_foreground_mobject(shear_words)
  lt:apply_transposed_matrix(C.SHEAR)
  scene:wait()
end
