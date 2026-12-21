-- NegativeDeterminant: a determinant of -2: how can area scale by a negative number?
--
-- Adapted from 3Blue1Brown's "The determinant" (_2016/eola/chapter5.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Negative determinants', { source = 225 })
  scene:clear()
  local numerical_matrix = { { 1, 2 }, { 3, 4 } }
  local matrix = m.Matrix(numerical_matrix)
  matrix:set_column_colors(m.X_COLOR, m.Y_COLOR)
  local det_text = m.get_det_text(matrix, C.num(C.det2(numerical_matrix), true)) -- np.linalg.det: -2.0
  local words = m.TexText('How can you scale area \\\\ by a negative number?', { color = m.YELLOW })
  words:to_corner(m.UR)
  local det_num = det_text.result
  local arrow = m.Arrow(words:get_bottom(), det_num:get_top(), { color = m.YELLOW_C })  -- 2016 Arrow default

  scene:add(matrix)
  scene:play(m.Write(det_text))
  scene:wait()
  scene:play(m.Write(words, { run_time = 2 }), m.Create(arrow))
  scene:play(det_num:animate():set_color(m.YELLOW))
  scene:wait()
end
