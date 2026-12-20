-- GeometricInterpretation: v . w as (length of projected w)(length of v).
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local G = require 'parts.geometric'

return function(scene)
  scene:section('Projecting w onto v', { source = 84 })
  G.run(scene, { sections = {
    line = { 'The line through v', 90 },
    lengths = { 'Length of projection times length of v', 98 },
  } })
end
