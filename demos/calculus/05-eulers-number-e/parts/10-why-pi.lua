-- WhyPi: asking why e has this property is like asking why the
-- circumference of a circle of diameter 1 is pi.
--
-- Adapted from 3Blue1Brown's "What's so special about Euler's number e?"
-- (_2017/eoc/chapter5.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Like asking why pi', { source = 488 })
  scene:clear()
  local creature = m.Randolph({ height = 2.2 })
  creature:to_corner(m.DL)
  scene:add(creature)
  local circle = m.Circle({ radius = 1, color = m.MAROON_B })
  circle:rotate(math.pi / 2)
  circle:to_edge(m.UP)
  local ghost_circle = circle:copy()
  ghost_circle:set_stroke(nil, 1)
  local diam = m.Line(circle:get_left(), circle:get_right(), { color = m.YELLOW })
  local one = m.Tex('1')
  one:next_to(diam, m.UP)
  local circum = diam:copy()
  circum:set_color(m.MAROON_B)
  circum:scale(math.pi)
  circum:next_to(circle, m.DOWN, m.LARGE_BUFF)
  local pi = m.Tex('\\pi')
  pi:next_to(circum, m.UP)
  local why = m.TexText('Why?')
  why:next_to(creature, m.UP, m.MED_LARGE_BUFF)
  scene:add(ghost_circle, circle, diam, one)
  scene:wait()
  scene:play(m.Transform(circle, circum, { run_time = 2 }))
  scene:play(m.Write(pi), m.Write(why), creature:animate():change_mode('confused'))
  scene:wait(3)
end
