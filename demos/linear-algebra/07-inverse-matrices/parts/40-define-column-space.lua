-- DefineColumnSpace: the set of all outputs is the column space.
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (_2016/eola/chapter6.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Column space', { source = 534 })
  scene:clear()
  local left_words = m.TexText('Set of all possible\\\\', 'outputs', '$A' .. C.vec('v') .. '$', { arg_separator = ' ' })
  left_words[2]:set_color(m.TEAL)
  local arrow = m.DoubleArrow(m.LEFT, m.RIGHT):set_color(m.YELLOW_C) -- 2016 default
  local right_words = m.TexText('“Column space”', 'of $A$', { arg_separator = ' ' })
  right_words[1]:set_color(m.TEAL)
  local everyone = m.VGroup(left_words, arrow, right_words)
  everyone:arrange(m.RIGHT)
  if everyone:get_width() > m.FRAME_WIDTH - 1 then everyone:set_width(m.FRAME_WIDTH - 1) end
  everyone:to_edge(m.UP)
  scene:play(m.Write(left_words))
  scene:wait()
  scene:play(m.ShowCreation(arrow), m.Write(right_words))
  scene:wait()
end
