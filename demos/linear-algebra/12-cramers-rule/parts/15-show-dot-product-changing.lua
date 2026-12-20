-- ShowDotProductChanging: two vectors with a positive dot product pulled
-- apart until it is negative.
--
-- Adapted from 3Blue1Brown's "Cramer's rule, explained geometrically"
-- (_2018/cramer.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local run = require 'parts.dot_changing'

return function(scene)
  scene:section('Dot products change', { source = 240 })
  run(scene, {
    matrix = { { 2, -5 / 3 }, { -5 / 3, 2 } }, v = { 1, 2 }, w = { 2, 1 }, v_label = 'v', w_label = 'w',
    v_color = m.YELLOW, w_color = m.MAROON_B, rhs1 = '> 0', rhs2 = '< 0',
  })
end
