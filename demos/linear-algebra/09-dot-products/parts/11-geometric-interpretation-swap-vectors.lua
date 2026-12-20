-- GeometricInterpretationSwapVectors: project v onto w instead.
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local G = require 'parts.geometric'

return function(scene)
  scene:section('Projecting v onto w instead', { source = 141 })
  -- The video cuts in with the vectors drawn.
  G.run(scene, { project_onto_v = false, skip = { symbols = true, vectors = true } })
end
