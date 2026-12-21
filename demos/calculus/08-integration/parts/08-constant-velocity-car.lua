-- ConstantVelocityCar: a car crossing the screen at constant speed.
--
-- Adapted from 3Blue1Brown's "Integration and the fundamental theorem of
-- calculus" (_2017/eoc/chapter8.py of github.com/3b1b/videos). CC BY-NC-SA
-- 4.0, see demos/LICENSE.
local m = require 'manim'
local V = require 'parts.velocity'

return function(scene)
  scene:section('Constant velocity', { source = 162 })
  scene:clear()
  local car = m.Car()
  car:move_to(V.car_spot(car, m.LEFT * 5 + m.DOWN * 3))
  scene:add(car)
  scene:wait()
  scene:play(m.MoveCar(car, V.car_spot(car, m.RIGHT * 7 + m.DOWN * 3), { run_time = 5, rate_func = m.linear }))
  scene:wait()
end
