-- WriteZeroDeterminant: determinant 0: the columns must be linearly dependent.
--
-- Adapted from 3Blue1Brown's "The determinant" (_2016/eola/chapter5.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Linearly dependent columns', { source = 403 })
  scene:clear()
  local matrix = m.Matrix({ { 1, 0, 1 }, { 0.5, 1, 1.5 }, { 1, 0, 1 } })
  matrix:shift(m.LEFT * 2)
  matrix:set_column_colors(C.X_COLOR, C.Y_COLOR, C.Z_COLOR)
  local det_text = m.get_det_text(matrix, 0)
  local brace = m.Brace(matrix, m.DOWN)
  local words = m.TexText('Columns must be \\\\ linearly dependent', { color = m.YELLOW })
  words:next_to(brace, m.DOWN)
  scene:play(m.Write(matrix))
  scene:wait()
  scene:play(m.Write(det_text))
  scene:wait()
  scene:play(m.GrowFromCenter(brace), m.Write(words, { run_time = 2 }))
  scene:wait()
end
