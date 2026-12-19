-- TinyMovement: zoomed in on a wheel, between t = 0 and 0.1 s the car moves
-- (0.1) cubed = 0.001 m, an average 0.01 m/s; for smaller and smaller
-- times the ratio of metres per second approaches 0.
--
-- Adapted from 3Blue1Brown's "The paradox of the derivative"
-- (_2017/eoc/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local G = require 'parts.graph-car'

local DISTANCE, DISTANCE_LABEL, TIME_LABEL = 0.05, '(0.1)^3 = 0.001', '0.1'

local function get_ratio(power)
  local dt = '0.' .. string.rep('0', power - 1) .. '1'
  local ds_dt = '0.' .. string.rep('0', 2 * power - 1) .. '1'
  local e = m.Tex('{(', dt, ')^3\\text{ meters}', '\\over', dt, '\\text{ seconds}}', '=', ds_dt,
    '\\frac{\\text{meters}}{\\text{second}}')
  e:next_to(m.ORIGIN, m.DOWN, m.LARGE_BUFF)
  e[2]:set_color(G.DISTANCE_COLOR)
  e[5]:set_color(G.TIME_COLOR)
  e[8]:set_color(G.VELOCITY_COLOR)
  return e
end

return function(scene)
  scene:section('A tiny movement', { source = 944 })
  scene:clear()
  -- show_initial_motion
  local car = m.Car()
  car:move_to(m.ORIGIN)
  -- Thin outlines: the zoomed display magnifies strokes with the scene.
  car:set_stroke(nil, 0.2)
  local wheel = car:get_tires()[1]
  local wheel_point = wheel:get_bottom()
  local target_wheel_point = wheel_point + m.RIGHT * DISTANCE
  local dots = m.VGroup(m.Dot(wheel_point, { radius = DISTANCE / 10 }), m.Dot(target_wheel_point, { radius = DISTANCE / 10 }))
  local brace = m.Brace(m.Line(m.ORIGIN, m.RIGHT))
  local distance_label = m.Tex(DISTANCE_LABEL):set_color(G.DISTANCE_COLOR)
  distance_label:next_to(brace, m.DOWN)
  brace:add(distance_label)
  brace:scale(DISTANCE)
  brace:next_to(dots, m.DOWN, DISTANCE / 5)

  local zoom_rect = scene.zoomed_camera.frame
  zoom_rect:set_width(0.9)
  zoom_rect:set_height(0.9)
  zoom_rect:move_to(wheel_point)
  scene:activate_zooming()

  local time_label = m.TexText('Time $t = $')
  time_label:next_to(car, m.UP, m.LARGE_BUFF)
  local start_time, end_time = m.Tex('0'), m.Tex(TIME_LABEL)
  for _, t in ipairs({ start_time, end_time }) do
    t:set_color(G.TIME_COLOR)
    t:next_to(time_label, m.RIGHT)
  end
  scene:add(car, time_label, start_time)
  scene:play(zoom_rect:animate():set_width(10 * DISTANCE):set_height(10 * DISTANCE))
  scene:play(m.Create(dots[1]))
  scene:play(m.Transform(start_time, end_time))
  scene:play(m.MoveCar(car, car:get_center() + m.RIGHT * DISTANCE))
  scene:play(m.Create(dots[2]))
  scene:play(m.Write(brace, { run_time = 1 }))
  scene:play(zoom_rect:animate():scale(0.5):move_to(brace))
  scene:wait()

  -- show_ratios
  scene:section('Meters per second approach 0', { source = 959 })
  local ratios = {}
  for n = 1, 4 do ratios[n] = get_ratio(n) end
  local ratio = ratios[1]
  scene:play(m.FadeIn(ratio))
  scene:wait(2)
  for n = 2, 4 do
    scene:play(m.Transform(ratio, ratios[n]))
    scene:wait()
  end
  scene:section('Not static, just approximated', { source = 974 })
  scene:wait(4)
  scene:section('Best constant approximation for rate of change', { source = 984 })
  scene:disactivate_zooming()
  scene:play(m.FadeOut(m.VGroup(car, dots, brace, time_label, start_time)), ratio:animate():center())
  scene:wait(4)
end
