-- MoreTopics: calculus leading on to multivariable calculus, complex
-- analysis and differential geometry.
--
-- Adapted from 3Blue1Brown's "The other way to visualize derivatives"
-- (_2018/alt_calc.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local W = require 'parts.wrapper'

return function(scene)
  scene:section('Beyond functions of numbers', { source = 60 })
  scene:clear()
  W.more_topics(scene)
  scene:wait(8)
end
