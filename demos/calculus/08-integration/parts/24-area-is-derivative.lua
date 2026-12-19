-- AreaIsDerivative, first stretch: the area from 0 to a variable right
-- end T, the integral of v from 0 to T, and that it is the distance s(T).
--
-- Adapted from 3Blue1Brown's "Integration and the fundamental theorem of
-- calculus" (_2017/eoc/chapter8.py of github.com/3b1b/videos). CC BY-NC-SA
-- 4.0, see demos/LICENSE.
local m = require 'manim'
local D = require 'parts.variable-area'

return function(scene)
  scene:section('A variable right end T', { source = 574 })
  scene:clear()
  D.setup(scene)
  D.introduce_variable_area(scene)
  scene:section('The integral up to T is s(T)', { source = 581 })
  D.write_integral(scene)
  D.pause(scene)
end
