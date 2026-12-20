-- ThreeDRotationTitle: "3D Rotation".
--
-- Adapted from 3Blue1Brown's "Eigenvectors and eigenvalues" (_2016/eola/chapter10.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('3D rotation', { source = 244 })
  scene:clear()
  local title = m.TexText('3D Rotation')
  title:scale(2)
  scene:play(m.Write(title))
  scene:wait()
  scene:play(m.FadeOut(title, { run_time = 0.5 }))
end
