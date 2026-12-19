-- CountRowsAndColumns: three rows and two columns make a 3x2 matrix.
--
-- Adapted from 3Blue1Brown's "Nonsquare matrices as transformations between
-- dimensions" (_2016/eola/footnote2.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Three rows, two columns', { source = 107 })
  scene:clear()
  C.flat(scene)
  local matrix = m.Matrix(C.M32)
  matrix:set_column_colors(m.X_COLOR, m.Y_COLOR)
  local rows_brace = m.Brace(matrix, m.LEFT)
  local rows_words = m.TexText('3', ' rows', { color = m.PINK })
  rows_words:next_to(rows_brace, m.LEFT, m.SMALL_BUFF)
  local cols_brace = m.Brace(matrix, m.UP)
  local cols_words = m.TexText('2', ' columns', { color = m.TEAL })
  cols_words:next_to(cols_brace, m.UP, m.SMALL_BUFF)
  local title = m.Tex('3', '\\times', '2', '\\text{ matrix}')
  title:to_edge(m.UP)

  scene:add(matrix)
  scene:play(m.GrowFromCenter(rows_brace), m.Write(rows_words, { run_time = 2 }))
  scene:play(m.GrowFromCenter(cols_brace), m.Write(cols_words, { run_time = 2 }))
  scene:wait()
  scene:play(
    m.Transform(rows_words[1]:copy(), title[1]),
    m.Transform(cols_words[1]:copy(), title[3]),
    m.Write(m.VGroup(title[2], title[4]))
  )
  scene:wait()
end
