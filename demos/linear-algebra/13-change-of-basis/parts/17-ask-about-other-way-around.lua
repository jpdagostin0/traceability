-- AskAboutOtherWayAround: "What about the other way around?"
--
-- Adapted from 3Blue1Brown's "Change of basis" (_2016/eola/chapter9.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local J = require 'parts.jennifer'

return function(scene)
  scene:section('The other way around', { source = 434 })
  local staging = J.teacher_students(scene)
  staging:student_says('What about the \\\\ other way around?')
  J.random_blink(staging, 3)
end
