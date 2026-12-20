-- DrivingACar: learning to drive versus learning how the engine works.
--
-- Adapted from 3Blue1Brown's "But what is a Laplace Transform?" (_2025/laplace/main_supplements.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local L = require 'parts.laplace'

return function(scene)
  scene:section('Driving a car', { source = 26 })
  scene:clear()
  local car = m.Car()
  car:move_to(4 * m.LEFT)
  scene:add(car)
  scene:play(m.MoveCar(car, 4 * m.RIGHT), { run_time = 10 })
  scene:wait()
  -- "Pop open the hood": the series' three levels, as LevelsOfUnderstanding.
  scene:section('Pop the hood', { source = 45 })
  local items = m.VGroup(m.Text('1) Use'), m.Text('2) Dissect'), m.Text('3) Reinvent'))
  items:scale(1.2)
  items:arrange(m.DOWN, 0.8, { aligned_edge = m.LEFT })
  items:to_edge(m.LEFT, m.LARGE_BUFF)
  items:shift(m.UP * 0.5)
  scene:play(m.FadeOut(car), m.LaggedStartMap(m.FadeIn, items, { lag_ratio = 0.35 }), { run_time = 2 })
  scene:play(m.Indicate(items[2]))
  scene:wait(5)
end
