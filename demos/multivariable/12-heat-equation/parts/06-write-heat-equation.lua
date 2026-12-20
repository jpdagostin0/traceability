-- WriteHeatEquation (_2019/diffyq/part2/wordy_scenes.py), see
-- parts/write_heat_equation.lua.
--
-- Adapted from 3Blue1Brown's "But what is a partial differential
-- equation? | DE2" (github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local write = require 'parts.write_heat_equation'

return function(scene) write(scene, 'The heat equation, written', 71, false) end
