-- OutstandingChannel: Tim of A Capella Science, an outstanding channel.
--
-- Adapted from 3Blue1Brown's "A quick trick for computing eigenvalues"
-- (_2021/quick_eigen.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'An outstanding channel', 281)
  local morty = m.Mortimer()
  morty:to_corner(m.DR)
  scene:add(morty)
  scene:play(m.PiCreatureSays(morty, m.TexText('Outstanding\\\\ channel'), { target_mode = 'hooray' }))
  scene:play(m.Blink(morty))
  scene:wait()
end
