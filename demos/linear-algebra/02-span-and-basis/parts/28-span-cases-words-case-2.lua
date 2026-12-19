-- SpanCasesWords, second half: Case 2, u is not in the span of v and w.
--
-- Adapted from 3Blue1Brown's "Linear combinations, span, and basis vectors"
-- (_2016/eola/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local span3d = require 'parts.span3d'
local cases = require 'parts.26-span-cases-words'

return function(scene)
  scene:section('Case 2', { source = 462 })
  span3d.cut_to_words(scene)
  local words1 = cases.words(false)
  scene:add(words1)
  scene:play(m.Transform(words1, cases.words(true)))
  scene:wait()
end
