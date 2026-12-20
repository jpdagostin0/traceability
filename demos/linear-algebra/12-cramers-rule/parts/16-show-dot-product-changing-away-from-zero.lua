-- ShowDotProductChangingAwayFromZero: the perpendicular basis vectors stop
-- being perpendicular.
--
-- Adapted from 3Blue1Brown's "Cramer's rule, explained geometrically"
-- (_2018/cramer.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local run = require 'parts.dot_changing'

return function(scene)
  scene:section('Perpendicular no more', { source = 252 })
  run(scene, {
    matrix = { { 2, 2 }, { 0, -1 } }, v = { 1, 0 }, w = { 0, 1 }, v_label = 'x', w_label = 'y',
    v_color = C.X_COLOR, w_color = C.Y_COLOR, rhs1 = '= 0', rhs2 = '\\ne 0',
  })
end
