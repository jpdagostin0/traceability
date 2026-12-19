-- DescribeColumnsInSpecificTransformation: the columns of the 3x2 matrix are
-- where i-hat and j-hat land.
--
-- Adapted from 3Blue1Brown's "Nonsquare matrices as transformations between
-- dimensions" (_2016/eola/footnote2.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Columns: where the basis vectors land', { source = 84 })
  scene:clear()
  C.flat(scene)
  local matrix = m.Matrix(C.M32)
  matrix:set_column_colors(m.X_COLOR, m.Y_COLOR)
  local columns = matrix:get_columns()
  local pieces = {}
  for k, spec in ipairs({ { 'i', m.UP }, { 'j', m.DOWN } }) do
    local col, vect = columns[k], spec[2]
    local color = k == 1 and m.X_COLOR or m.Y_COLOR
    local words = m.TexText('Where $\\hat\\' .. spec[1] .. 'math$ lands', { color = color })
    words:next_to(matrix, vect, m.LARGE_BUFF)
    local arrow = m.Arrow(words:get_critical_point(-vect), col:get_critical_point(vect), { color = color })
    pieces[k] = { col = col, words = words, arrow = arrow }
  end

  scene:play(m.Write(matrix:get_brackets()))
  scene:wait()
  for _, p in ipairs(pieces) do
    scene:play(m.Write(p.col), m.Create(p.arrow), m.Write(p.words, { run_time = 1 }))
    scene:wait()
  end
end
