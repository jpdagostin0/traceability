-- ShowRotation: a quarter turn.
--
-- Adapted from 3Blue1Brown's "Matrix multiplication as composition"
-- (_2016/eola/chapter4.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local S = require 'parts.18-show-shear'

return function(scene)
  scene:section('A rotation', { source = 461 })
  S.show(scene, '$90^\\circ$ rotation', m.YELLOW, C.ROTATION)
end
