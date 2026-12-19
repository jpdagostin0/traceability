-- SpanCasesWords, first half: Case 1, u is in the span of v and w.
--
-- Adapted from 3Blue1Brown's "Linear combinations, span, and basis vectors"
-- (_2016/eola/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local span3d = require 'parts.span3d'

local W = {}

--- The two captions (the source's second "u" is a typo for w).
function W.words(case2)
  local words = m.TexText(case2 and 'Case 2:' or 'Case 1:', ' $' .. C.u .. '$', ' is', case2 and ' not' or '',
    ' in the span of', ' $' .. C.v .. '$', ' and', ' $' .. C.w .. '$')
  words[2]:set_color(C.U_COLOR)
  words[6]:set_color(C.V_COLOR)
  words[8]:set_color(C.W_COLOR)
  if case2 then words[4]:set_color(m.RED) end
  words:set_width(m.FRAME_WIDTH - 1)
  return words
end

W.run = function(scene)
  scene:section('Two cases', { source = 444 })
  span3d.cut_to_words(scene)
  local words1 = W.words(false)
  scene:play(m.Write(words1))
  scene:wait()
end

return setmetatable(W, { __call = function(self, scene) return self.run(scene) end })
