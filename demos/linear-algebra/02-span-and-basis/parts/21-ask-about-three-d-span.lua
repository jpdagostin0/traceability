-- AskAboutThreeDSpan: a title card.
--
-- Adapted from 3Blue1Brown's "Linear combinations, span, and basis vectors"
-- (_2016/eola/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local C = require 'parts.common'
local span3d = require 'parts.span3d'

return function(scene)
  scene:section('The span of two 3D vectors?', { source = 364 })
  span3d.cut_to_words(scene)
  C.write_words(scene, 'What does the span of two 3d vectors look like?')
end
