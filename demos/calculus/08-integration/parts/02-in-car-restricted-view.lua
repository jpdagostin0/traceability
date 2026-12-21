-- InCarRestrictedView: sitting in a car whose windows are blacked out,
-- only the speedometer to go on, for an eight-second trip; how far did it
-- go? The car and Randolph are stand-ins (manim/creatures.lua).
--
-- Adapted from 3Blue1Brown's "Integration and the fundamental theorem of
-- calculus" (_2017/eoc/chapter8.py of github.com/3b1b/videos). CC BY-NC-SA
-- 4.0, see demos/LICENSE.
local m = require 'manim'
local V = require 'parts.velocity'

-- IntroduceCar's points (chapter 2); the 2017 Car.move_to put the car up
-- and left of a point (its lower right corner on it).
local point_A, point_B = m.LEFT * 4 + m.DOWN, m.RIGHT * 5 + m.DOWN

return function(scene)
  scene:section('Only the speedometer', { source = 55 })
  scene:clear()
  local car = m.Car()
  car:next_to(point_A, m.UL, 0)
  local randy = m.Randolph({ height = 1.2 })
  randy:next_to(car, m.RIGHT, m.MED_LARGE_BUFF)
  randy:look_at(car)

  local window = car[2]:copy()
  window:set_fill(m.BLACK, 0.75)
  window:set_stroke(nil, 0)

  -- ShowSpeedometer.setup
  local speedometer = m.Speedometer()
  local speedometer_title = m.TexText('Your view')
  speedometer_title:to_corner(m.UL)
  speedometer:next_to(speedometer_title, m.DOWN)

  -- manim keeps half the square (pointwise_become_partial 0.25..0.75 of
  -- UL, UR, DR, DL): its right and bottom sides frame the corner view.
  local box = m.Square({ stroke_color = m.WHITE })
  box:replace(m.VGroup(speedometer, speedometer_title))
  box:scale(1.5)
  local square = m.VMobject({ box:get_corner(m.UR), box:get_corner(m.DR), box:get_corner(m.DL) },
    { stroke_color = m.WHITE })

  local time_label = m.TexText('Time (in seconds):', '0', { arg_separator = ' ' })
  time_label:shift(m.UP * 2)

  local dots = m.VGroup(m.Dot(point_A), m.Dot(point_B))
  local line = m.Line(point_A, point_B, { color = V.DISTANCE_COLOR })
  local brace = m.Brace(line, m.DOWN)
  local brace_text = brace:get_text('Distance traveled?')

  -- Sit in car
  scene:add(car, randy)
  scene:play(m.Blink(randy))
  scene:play(randy:animate():move_to(car[2]):scale(0.3):look_at(m.RIGHT * 10), { run_time = 1 })
  scene:play(m.Create(window, { run_time = 2 }))
  scene:wait()

  -- Show speedometer (introduce_added_mobjects)
  scene:section('A view of the speedometer', { source = 58 })
  speedometer:save_state()
  speedometer:stretch(0.05, 1)
  speedometer:set_height(car:get_height() / 4)
  speedometer:move_to(car)
  speedometer:shift(m.RIGHT * (car:get_width() / 4))
  scene:play(m.Restore(speedometer, { run_time = 2 }))
  scene:play(m.Write(speedometer_title, { run_time = 1 }))
  scene:play(m.Create(square))
  scene:wait()

  -- Travel
  scene:section('Eight seconds of driving', { source = 62 })
  local cargo = m.VGroup(car, window, randy)
  scene:play(m.FadeIn(time_label))
  local to_B = point_B + (car:get_center() - car:get_corner(m.DR)) + (cargo:get_center() - car:get_center())
  scene:play(m.MoveCar(cargo, to_B, { rate_func = V.s_rate_func }),
    m.IncrementNumber(time_label[2], { run_time = 8 }),
    m.RotateNeedle(speedometer, -(16 / 70) * 4 * math.pi / 3, { rate_func = V.v_rate_func }),
    { run_time = 8 })
  local eight = m.Tex('8'):move_to(time_label[2])
  scene:play(m.Transform(time_label[2], eight, { rate_func = m.squish_rate_func(m.smooth, 0, 0.5) }))
  scene:wait()

  -- Ask about distance
  scene:section('How far?', { source = 71 })
  scene:play(m.Create(dots[1]), m.Create(dots[2]))
  scene:play(m.Create(line))
  scene:play(m.GrowFromCenter(brace), m.Write(brace_text))
  scene:wait(2)
  scene:section('A distance function', { source = 79 })
  local s_of_t = m.TexText('$s(t)$ = distance after $t$ seconds')
  s_of_t:set_color(V.DISTANCE_COLOR)
  s_of_t:next_to(brace_text, m.DOWN)
  scene:play(m.Write(s_of_t))
  scene:wait(2)
end
