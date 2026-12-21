-- PiecewiseConstantCar: a car jumping between constant speeds, jolting its
-- driver at every jump.
--
-- Adapted from 3Blue1Brown's "Integration and the fundamental theorem of
-- calculus" (_2017/eoc/chapter8.py of github.com/3b1b/videos). CC BY-NC-SA
-- 4.0, see demos/LICENSE.
local m = require 'manim'
local V = require 'parts.velocity'

return function(scene)
  scene:section('Jumps in speed', { source = 228 })
  scene:clear()
  local car = m.Car()
  local start_point = m.LEFT * 5
  car:move_to(V.car_spot(car, start_point))
  local randy = m.Randolph({ height = 0.5 }):move_to(car[2])
  local cargo = m.VGroup(car, randy)
  scene:add(cargo)
  scene:wait()
  local last = 0
  for _, shift in ipairs({ 2, 6, 12 }) do
    scene:play(m.MoveCar(cargo, cargo:get_center() + m.RIGHT * (shift - last), { rate_func = m.linear }),
      randy:animate({ rate_func = m.there_and_back }):rotate(math.pi / 8))
    last = shift
  end
  scene:wait()
end
