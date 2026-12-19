-- ComplicatedSystem: equations can get very complicated.
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (_2016/eola/chapter6.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Complicated systems', { source = 78 })
  scene:clear()
  local system = m.VGroup(
    m.Tex('\\dfrac{1}{1-e^{2x-3y+4z}} = 1', { display = true }),
    m.Tex('\\sin(xy) + z^2 = \\sqrt{y}'),
    m.Tex('x^2 + y^2 = e^{-z}')
  )
  system:arrange(m.DOWN, 0.6)
  system:to_edge(m.UP)
  local randy = m.Randolph():to_corner(m.DL)
  scene:add(randy)
  scene:play(m.Write(system, { run_time = 1 }))
  scene:play(m.ApplyMethod(randy, function(r) r:change_mode('sassy') end))
  scene:play(m.Blink(randy))
  scene:wait()
end
