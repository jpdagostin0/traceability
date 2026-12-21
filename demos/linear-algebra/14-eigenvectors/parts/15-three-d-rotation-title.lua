-- ThreeDRotationTitle: "3D Rotation", written in the corner over the cube render as in the video.
--
-- Adapted from 3Blue1Brown's "Eigenvectors and eigenvalues" (_2016/eola/chapter10.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('3D rotation', { source = 244 })
  scene:clear()
  local R = require 'parts.rotation'
  local view = R.new(scene)
  view.shown:set_value(1)
  scene.rotation_view = view
  local title = m.TexText('3D Rotation')
  title:set_width(4.7):to_corner(m.UL, 0.1)
  scene.rotation_title = title
  scene:play(m.Write(title))
  scene:wait()
end
