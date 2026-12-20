-- ShowQualitativeDotProductValuesCopy: do the vectors point the same way?
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local Q = require 'parts.qualitative'

return function(scene)
  scene:section('Pointing the same way?', { source = 773 })
  Q.run(scene)
end
