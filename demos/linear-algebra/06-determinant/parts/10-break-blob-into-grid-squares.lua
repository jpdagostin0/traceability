-- BreakBlobIntoGridSquares (with its Granular and MoreGranular variants): a blob approximated by ever smaller grid squares, all scaled alike.
--
-- Adapted from 3Blue1Brown's "The determinant" (_2016/eola/chapter5.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('A blob in grid squares', { source = 128 })
  C.break_blob(scene, { square_size = 0.5 })
  scene:section('Smaller squares', { source = 135 })
  C.break_blob(scene, { square_size = 0.25 })
  scene:section('Smaller still', { source = 141 })
  C.break_blob(scene, { square_size = 0.15 })
end
