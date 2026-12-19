-- PutTogetherRotationMatrix: those three sets of coordinates become the
-- columns of the rotation's matrix (PutTogether3x3Matrix with other
-- columns), written over the turned basis.
--
-- Adapted from 3Blue1Brown's "Three-dimensional linear transformations"
-- (_2016/eola/footnote.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local P = require 'parts.put-together'

local CONFIG = {
  col1 = { 0, 0, -1 },
  col2 = { 0, 1, 0 },
  col3 = { 1, 0, 0 },
}

return function(scene, ctx)
  scene:section('The rotation matrix', { source = 160 })
  -- Lift the 3D picture above the columns written at the bottom.
  scene:move_camera({ focus = { 0, 0, -1.2 }, run_time = 1, added_anims = { m.FadeOut(ctx.landings) } })
  P.construct(scene, CONFIG)
end
