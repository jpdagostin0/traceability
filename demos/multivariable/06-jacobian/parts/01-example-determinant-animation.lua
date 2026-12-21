-- ExampleDeterminantAnimation: the unit square under the matrix with
-- columns (3, 0) and (1, 2) becomes a parallelogram of area 6. The video
-- plays the animation, cuts back to the unit square and plays it again; the
-- board underlines the 6 and checks the 3 and the 2 (base and height).
--
-- Adapted from 3Blue1Brown's (Grant Sanderson's) Khan Academy animations
-- (_2015/ka_playgrounds/jacobian_animations.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local B = require 'parts.board'
local lts = require 'parts.lts'

return function(scene)
  local st = B.ctx.lts
  scene:section('The determinant scales areas', { source = 46 })

  scene:section('The matrix as a transformation', { source = 54 })
  B.till(scene, 68.5)
  scene:apply_transposed_matrix({ { 3, 0 }, { 1, 2 } })

  scene:section('The unit square', { source = 75 })
  B.till(scene, 78)
  lts.restore(st)

  scene:section('How much does area stretch?', { source = 89 })
  B.till(scene, 91)
  scene:apply_transposed_matrix({ { 3, 0 }, { 1, 2 } })

  scene:section('Base 3, height 2', { source = 108 })
  local six = B.ctx.six
  local line = m.Line(m.vec(six:get_center()[1] - 0.05, six:get_bottom()[2] - 0.08, 0),
    m.vec(six:get_right()[1] + 0.05, six:get_bottom()[2] - 0.08, 0))
  line:set_stroke(B.YELLOW, 3)
  B.hud(line)
  B.till(scene, 111)
  B.draw(scene, 0.5, line)
  local terms = B.ctx.terms
  local p = terms[2]
  local c1 = B.check(p:get_left()[1] + 0.12, p:get_top()[2] + 0.25)
  local c2 = B.check(p:get_right()[1] - 0.1, p:get_top()[2] + 0.25)
  B.till(scene, 117)
  B.draw(scene, 0.4, c1)
  B.draw(scene, 0.4, c2)
end
