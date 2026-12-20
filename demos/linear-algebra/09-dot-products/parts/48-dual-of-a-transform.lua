-- DualOfATransform (a copy of TwoDOneDTransformationSeparateSpace): the dual
-- of a transformation to one dimension is a vector.
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local part = require 'parts.43-two-d-one-d-transformation-separate-space'

return function(scene)
  part(scene, { name = 'The dual of a transformation', source = 758 })
end
