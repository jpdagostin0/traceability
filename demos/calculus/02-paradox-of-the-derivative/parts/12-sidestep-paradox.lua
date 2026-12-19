-- SidestepParadox: a real speedometer measures the rate of change not in an
-- instant but over a small time.
--
-- Adapted from 3Blue1Brown's "The paradox of the derivative"
-- (_2017/eoc/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.introduce-car'
local G = require 'parts.graph-car'

return function(scene)
  scene:section('Over a small time', { source = 302 })
  scene:clear()
  local car = m.Car()
  car:shift(m.DOWN)
  local speedometer = C.speedometer()
  speedometer:next_to(car, m.UP)
  local title = m.TexText('Instantaneous', ' rate of change', { arg_separator = '' })
  title:to_edge(m.UP)
  local cross = m.Tex('\\times')
  cross:replace(title[1], nil, true)
  cross:set_fill(m.RED, 0.8)
  cross:set_stroke(m.RED, 0)
  local new_words = m.TexText('over a small time')
  new_words:next_to(title[2], m.DOWN)
  new_words:set_color(G.TIME_COLOR)
  scene:add(title, car)
  scene:play(m.Write(speedometer))
  scene:wait()
  scene:play(m.Write(cross))
  scene:wait()
  scene:play(m.Write(new_words))
  scene:wait()
end
