-- Describe90DegreeRotation (and DescribeShear): play the matrix, read off
-- where i-hat and j-hat land, move those coordinates into the matrix's
-- columns, then apply it to a vector.
--
-- Adapted from 3Blue1Brown's "Linear transformations and matrices"
-- (_2016/eola/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local E = require 'parts.eola'

local function show_vector(scene, lt, matrix, transposed_matrix)
  local vector = m.Matrix({ 'x', 'y' })
  vector:get_entries():set_color(m.YELLOW)
  vector:set_height(matrix:get_height())
  vector:next_to(matrix, m.RIGHT)
  local v_background = m.BackgroundRectangle(vector)
  lt:apply_inverse_transpose(transposed_matrix, { run_time = 0.5 })
  lt:add_vector({ 1, 2 })
  scene:wait()
  lt:apply_transposed_matrix(transposed_matrix)
  scene:play(m.Create(v_background), m.Write(vector))
  scene:wait()
end

return function(scene, transposed_matrix, title_text, sources)
  local lt = scene:setup_linear_transformation({ clear = false })
  local title = m.TexText(title_text)
  title:shift(m.DOWN)
  title:add_background_rectangle()
  local matrix = m.Matrix(E.transpose(transposed_matrix))
  matrix:to_corner(m.UL)
  local matrix_background = m.BackgroundRectangle(matrix)
  local columns = matrix:get_columns()
  local col1, col2 = columns[1], columns[2]
  lt:add_foreground_mobject(matrix_background, matrix:get_brackets())

  scene:wait()
  lt:apply_transposed_matrix(transposed_matrix)
  scene:wait()
  scene:play(m.Write(title))
  lt:add_foreground_mobject(title)

  for k, t in ipairs({ { lt.i_hat, m.X_COLOR, col1 }, { lt.j_hat, m.Y_COLOR, col2 } }) do
    if sources[k] then scene:section(k == 1 and 'Where i-hat lands' or 'Where j-hat lands', { source = sources[k] }) end
    local label = m.vector_coordinate_label(t[1], { color = t[2] })
    local background = m.BackgroundRectangle(label)
    local coords = label:get_entries()
    local brackets = label:get_brackets()
    scene:play(m.Create(background), m.Write(label))
    scene:wait()
    scene:play(m.Create(background, { rate_func = function(a) return m.smooth(1 - a) end }),
      coords:animate():replace(t[3]), m.FadeOut(brackets))
    scene:remove(label, background)
    lt:add_foreground_mobject(coords)
    scene:wait()
  end
  if sources[3] then scene:section('Multiply any vector by it', { source = sources[3] }) end
  show_vector(scene, lt, matrix, transposed_matrix)
end
