-- WatchChapter3: "You've all watched chapter 3, right?"
--
-- Adapted from 3Blue1Brown's "Change of basis" (_2016/eola/chapter9.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local J = require 'parts.jennifer'

return function(scene)
  scene:section('Chapter 3', { source = 325 })
  local staging = J.teacher_students(scene)
  staging:teacher_says("You've all watched \\\\ chapter 3, right?")
  J.random_blink(staging)
  local s = staging:get_students()
  scene:play(s[1]:animate():look(m.LEFT),
    m.ApplyMethod(s[2], function(c) c:change_mode('happy') end),
    m.ApplyMethod(s[3], function(c) c:change_mode('happy') end))
  J.random_blink(staging, 2)
end
