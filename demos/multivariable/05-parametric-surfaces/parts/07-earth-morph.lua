-- The finished torus turning while the video sums up: a fancy way to draw a
-- torus, more in another video, and the red and the blue circle it came
-- from. The video ends on this screen (the checkerboard torus in the
-- grapher, the board on the right); it shows no globe.
--
-- Built from the video and its captions; continues part 06's screen.
-- Adapted from Grant Sanderson's "Parametric surfaces" (Multivariable
-- calculus, Khan Academy). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  local st = scene.state
  scene:section('A fancy way of drawing a torus', { source = 344 })
  scene:play(m.FadeOut(st.word), m.FadeOut(st.both))
  scene:wait(5)
  scene:section('Another video', { source = 350 })
  scene:wait(10.5)

  scene:section('The red circle and the blue circle', { source = 359 })
  scene:play(m.Indicate(st.t_circle, { color = m.RED, scale_factor = 1.05, run_time = 2 }))
  scene:wait(3)

  scene:section('Parametric surfaces', { source = 369 })
  scene:play(m.Indicate(st.formula, { color = m.YELLOW, scale_factor = 1.03, run_time = 2 }))
  scene:wait(16)
end
