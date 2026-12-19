-- SnapshotOfACar: a car rushes in, a camera flash freezes it, and the
-- question: how fast is this car going?
--
-- Adapted from 3Blue1Brown's "The paradox of the derivative"
-- (_2017/eoc/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('A snapshot of a car', { source = 211 })
  scene:clear()
  local car = m.Car()
  car:scale(1.5)
  car:move_to(m.LEFT * 3 + m.DOWN)
  local flash_box = m.Rectangle({ width = m.FRAME_WIDTH, height = m.FRAME_HEIGHT, stroke_width = 0,
    fill_color = m.WHITE, fill_opacity = 1 })
  local speed_lines = m.VGroup()
  for _, p in ipairs({ m.UP * 0.5 + m.RIGHT * 0.25, m.ORIGIN, m.DOWN * 0.5 + m.RIGHT * 0.25 }) do
    speed_lines:add(m.Line(p, p + m.LEFT * 0.5))
  end
  local question = m.TexText('How fast is \\\\ this car going?')

  scene:add(car)
  scene:play(m.MoveCar(car, m.RIGHT + m.DOWN, { run_time = 2, rate_func = m.rush_into }))
  car:get_tires():set_color(m.GREY)
  speed_lines:next_to(car, m.LEFT)
  scene:add(speed_lines, flash_box)
  scene:play(flash_box:animate():set_fill(nil, 0), { rate_func = m.rush_from })
  scene:remove(flash_box)
  question:next_to(car, m.UP, m.LARGE_BUFF)
  scene:play(m.Write(question, { run_time = 2 }))
  scene:wait(2)
end
