-- ShowSpeedometer: the drive again, with a speedometer whose needle rises
-- and falls; the speed is high where the distance graph is steep.
--
-- Adapted from 3Blue1Brown's "The paradox of the derivative"
-- (_2017/eoc/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.introduce-car'

return function(scene)
  scene:section('The speedometer', { source = 188 })
  scene:clear()
  local speedometer, title = C.speedometer()
  C.play(scene, {
    should_transition_to_graph = false, show_distance = false,
    introduce_added = function(sc, car)
      speedometer:save_state()
      speedometer:stretch(0.05, 1)
      speedometer:set_height(car:get_height() / 4)
      speedometer:move_to(car)
      speedometer:shift(m.RIGHT * (car:get_width() / 4))
      sc:play(m.Restore(speedometer, { run_time = 2 }))
      sc:play(m.Write(title, { run_time = 1 }))
    end,
    added_movement_anims = function() return { C.speedometer_anim(speedometer) } end,
  })
  scene:wait(2)
end
