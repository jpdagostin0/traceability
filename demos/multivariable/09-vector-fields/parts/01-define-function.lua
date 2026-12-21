-- DefineFunction: the example function f(x, y) = (y^3 - 9y, x^3 - 9x),
-- written in the top right corner of the board.
--
-- Built from the Khan Academy video "Vector fields, introduction" (Grant
-- Sanderson), which writes this on a blackboard; no 3b1b/videos scene exists
-- for it. The function is the one VectorFieldExample
-- (_2015/ka_playgrounds/fluid_flow.py) draws. CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local B = require 'parts.board'

return function(scene, ctx)
  scene:section('Same dimensions in and out', { source = 16 })
  local lhs = m.Tex('f(x, y) =', { color = B.WHITE })
  local column = B.column({ 'y^3 - 9y', 'x^3 - 9x' }, B.WHITE, 0.75)
  local formula = m.VGroup(lhs, column)
  formula:arrange(m.RIGHT, 0.1)
  formula:set_width(3.72)
  formula:move_to({ 4.93, 2.79, 0 })
  local brackets, entries = column:get_brackets(), column:get_entries()
  B.at(scene, 18)
  B.write(scene, 5, lhs)

  scene:section('A function of x and y', { source = 25 })
  B.at(scene, 29)
  B.write(scene, 1, brackets[1])
  B.at(scene, 34)
  B.write(scene, 5, entries[1])
  B.at(scene, 41)
  B.write(scene, 5, entries[2])

  scene:section('Symmetric', { source = 47 })
  B.write(scene, 1, brackets[2])
  ctx.formula = formula
end
