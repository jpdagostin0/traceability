-- ScaleAndAddAfterTransformation (with ShowVCoordinateMeaningAfterTransform
-- over it): the scaling and adding survives the transformation, so L(v) is
-- x L(i-hat) + y L(j-hat) + z L(k-hat). (The 3D class is empty in
-- footnote.py: the 2016 3D footage.)
--
-- Adapted from 3Blue1Brown's "Three-dimensional linear transformations"
-- (_2016/eola/footnote.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local S = require 'parts.space'
local V = require 'parts.v-coordinate-meaning'

return function(scene, ctx)
  scene:section('After the transformation', { source = 186 })
  local s = ctx.scale_and_add
  scene:play(m.FadeOut(s.hud))
  scene:begin_ambient_camera_rotation(0.04)
  S.apply(scene, S.EXAMPLE, { s.lattice, s.basis, s.chain, s.v }, { run_time = 4 })
  V.construct(scene, V.AFTER)
  scene:stop_ambient_camera_rotation()
end
