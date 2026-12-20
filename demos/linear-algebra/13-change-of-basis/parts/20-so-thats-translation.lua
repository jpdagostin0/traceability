-- SoThatsTranslation: "So that's translation."
--
-- Adapted from 3Blue1Brown's "Change of basis" (_2016/eola/chapter9.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local J = require 'parts.jennifer'

return function(scene)
  scene:section("So that's translation", { source = 507 })
  local staging = J.teacher_students(scene)
  staging:teacher_says("So that's translation")
  J.random_blink(staging, 3)
end
