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
  car:move_to(6 * m.LEFT + m.UP)
  local screens = require('parts.opening').side_screens()
  scene:add(car, screens)
  scene:play(m.MoveCar(car, 2 * m.LEFT + m.UP), { run_time = 10 })
  scene:wait()
  -- "Pop open the hood": the series' three levels, as LevelsOfUnderstanding.
  scene:section('Pop the hood', { source = 45 })
  -- The video shows the machine's inner workings here: the s-plane in 3D,
  -- e^{st} spiralling, the transform's graph rising over the plane.
  scene:clear()
  local B = require 'parts.breakdown'
  local st = B.core({ F = L.COS, func_tex = '\\cos({t})', s0 = { 0.2, 1 }, places = 2, t_max = 60 })
  B.add(scene, st)
  L.reorient(scene, 20, 60, { -0.4, 0.2, 0.8 }, 8.5)
  L.reorient(scene, -20, 75, { -0.3, 0.3, 1.0 }, 8.8, 7, { st.ct.to(0.05, -1, { run_time = 7 }) })
  scene:wait(1)
end
