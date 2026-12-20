-- ThatsAWrap: that's all for the series.
--
-- Adapted from 3Blue1Brown's "Abstract vector spaces"
-- (_2016/eola/chapter11.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local unpack = unpack or table.unpack

return function(scene)
  scene:section("That's a wrap", { source = 931 })
  local staging = C.teacher_students(scene)
  local cast = C.cast(staging)
  staging:teacher_says("That's all for now!")
  C.random_blink(scene, cast, 2)
end
