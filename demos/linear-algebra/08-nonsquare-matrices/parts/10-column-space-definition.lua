-- WriteColumnSpaceDefinition: the span of the columns is the column space.
--
-- Adapted from 3Blue1Brown's "Nonsquare matrices as transformations between
-- dimensions" (_2016/eola/footnote2.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Column space', { source = 117 })
  scene:clear()
  C.flat(scene)
  local matrix = m.Matrix(C.M32)
  matrix:set_column_colors(C.X_COLOR, C.Y_COLOR)
  local brace = m.Brace(matrix)
  local words = m.VGroup(
    m.TexText('Span', ' of columns'),
    m.Tex('\\Updownarrow'),
    m.TexText('“Column space”')
  )
  words:arrange(m.DOWN, 0.1)
  words:next_to(brace, m.DOWN)
  words[1][1]:set_color(m.PINK)
  words[3]:set_color(m.TEAL)
  words[1]:add_background_rectangle()
  words[3]:add_background_rectangle()
  m.VGroup(matrix, brace, words):center()

  scene:add(matrix)
  scene:play(m.GrowFromCenter(brace), m.Write(words, { run_time = 2 }))
  scene:wait()
end
