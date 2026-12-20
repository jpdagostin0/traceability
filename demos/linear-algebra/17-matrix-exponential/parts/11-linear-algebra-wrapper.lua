-- LinearAlgebraWrapper: the series on matrices as linear transformations
-- (a titled screen; the clip is not shown).
--
-- Adapted from 3Blue1Brown's "How (and why) to raise e to the power of a
-- matrix | DE6" (_2021/matrix_exp.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local C = require 'parts.common'

return function(scene)
  scene:section('Matrices as linear transformations', { source = 638 })
  scene:clear()
  C.video_wrapper(scene, 'Matrices as linear transformations', 'Essence of linear algebra')
end
