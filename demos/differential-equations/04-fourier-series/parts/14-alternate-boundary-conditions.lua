-- AlternateBoundaryConditions (_2019/diffyq/part4/staging.py).
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series?" (DE4,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- With the ends held fixed instead, the available waves are sines.
local W = require 'parts.13-which-waves-are-available'

return function(scene)
  W.run(scene, {
    trig = math.sin, trig_tex = '\\sin', bc_words = 'Alternate\\\\boundary condition',
    section = 'Other boundary conditions, other waves', source = 336,
  })
end
