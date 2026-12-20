-- The jingle again over the thanks to Tim (JingleAnimation, parts/jingle.lua).
--
-- Adapted from 3Blue1Brown's "A quick trick for computing eigenvalues"
-- (_2021/quick_eigen.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local jingle = require 'parts.jingle'

return function(scene)
  C.start(scene, 'The jingle, once more', 752)
  jingle(scene)
  scene:wait(2)
end
