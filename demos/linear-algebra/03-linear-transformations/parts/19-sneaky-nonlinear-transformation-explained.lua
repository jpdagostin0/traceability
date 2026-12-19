-- SneakyNonlinearTransformationExplained: ...but a diagonal line comes out
-- curved.
--
-- Adapted from 3Blue1Brown's "Linear transformations and matrices"
-- (_2016/eola/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local N = require 'parts.nonlinear'
local sneaky = require 'parts.sneaky'

return function(scene)
  scene:section('Diagonal lines curve', { source = 189 })
  scene:clear()
  N.play(scene, sneaky, 'Not linear: diagonal lines get curved', function(lt)
    local r = m.FRAME_Y_RADIUS
    local diag = m.Line(m.vec(-r, -r, 0), m.vec(r, r, 0), { color = m.YELLOW })
    diag:prepare_for_nonlinear_transform(20)
    scene:play(m.Create(diag))
    lt:add_transformable_mobject(diag)
  end)
end
