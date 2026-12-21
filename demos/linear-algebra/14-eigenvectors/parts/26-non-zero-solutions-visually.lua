-- NonZeroSolutionsVisually, recalled: the video holds TweakLambda's det = 0 and
-- crossfades to a short replay of A - I squishing (2, -1) to zero, then back
-- (the full class plays after "We need a zero determinant", parts/24).
--
-- Adapted from 3Blue1Brown's "Eigenvectors and eigenvalues" (_2016/eola/chapter10.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local C = require 'parts.common'

return function(scene)
  scene:section('Squished onto a line', { source = 502 })
  scene:sync(510.5)
  local saved = {}
  for i, mob in ipairs(scene.mobjects) do saved[i] = mob end
  local fg = scene.foreground_mobjects
  C.nonzero_solutions(scene, { det = false, lead = 1.5 })
  scene:sync(518.5)
  scene:clear()
  scene:add(unpack(saved))
  scene.tweak_saved = { mobjects = saved, foreground = fg }
end
