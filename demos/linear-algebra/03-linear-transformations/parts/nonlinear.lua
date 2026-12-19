-- SimpleNonlinearTransformationScene and its subclasses: a transformation
-- that is not linear, then a red note saying why.
--
-- Adapted from 3Blue1Brown's "Linear transformations and matrices"
-- (_2016/eola/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local N = {}

--- curvy_squish from the top of chapter3.py.
function N.curvy_squish(p)
  return m.vec(p[1] + math.cos(p[2]), p[2] + math.sin(p[1]), 0)
end

--- Plays `func` on a fresh plane (after `setup(lt)`, if given), then writes
--- `words` in the top right corner.
function N.play(scene, func, words, setup)
  local lt = scene:setup_linear_transformation({ clear = false, show_basis_vectors = false })
  if setup then setup(lt) end
  scene:wait()
  lt:apply_nonlinear_transformation(func)
  local label = m.TexText(words, { color = m.RED })
  label:to_corner(m.UR)
  label:add_background_rectangle()
  scene:play(m.Write(label))
  scene:wait()
  return lt
end

return N
