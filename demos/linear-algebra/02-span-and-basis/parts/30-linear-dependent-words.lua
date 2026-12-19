-- LinearDependentWords: v and w, then v, w and u, are "linearly dependent".
--
-- Adapted from 3Blue1Brown's "Linear combinations, span, and basis vectors"
-- (_2016/eola/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local span3d = require 'parts.span3d'

return function(scene)
  scene:section('Linearly dependent', { source = 498 })
  span3d.cut_to_words(scene)
  local words1 = m.TexText('$' .. C.v .. '$', ' and', ' $' .. C.w .. '$', ' are', ' “Linearly dependent”')
  words1[1]:set_color(C.V_COLOR)
  words1[3]:set_color(C.W_COLOR)
  words1[5]:set_color(m.YELLOW)
  local words2 = m.TexText('$' .. C.v .. '$,', ' $' .. C.w .. '$', ' and', ' $' .. C.u .. '$', ' are',
    ' “Linearly dependent”')
  words2[1]:set_color(C.V_COLOR)
  words2[2]:set_color(C.W_COLOR)
  words2[4]:set_color(C.U_COLOR)
  words2[6]:set_color(m.YELLOW)
  for _, words in ipairs({ words1, words2 }) do words:set_width(m.FRAME_WIDTH - 1) end
  scene:play(m.Write(words1))
  scene:wait()
  scene:section('One is a combination of the others', { source = 510 })
  scene:play(m.Transform(words1, words2))
  scene:wait()
end
