-- Rotation: a rotation about the origin, by 60 degrees.
--
-- Adapted from 3Blue1Brown's "Linear transformations and matrices"
-- (_2016/eola/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local simple = require 'parts.simple-linear'

local ANGLE = math.pi / 3

return function(scene)
  scene:section('Rotation', { source = 203 })
  scene:clear()
  simple(scene, { { math.cos(ANGLE), math.sin(ANGLE) }, { -math.sin(ANGLE), math.cos(ANGLE) } })
end
