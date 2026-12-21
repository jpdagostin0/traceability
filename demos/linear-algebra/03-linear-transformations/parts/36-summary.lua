-- The summary (9:44 to 10:41). chapter3.py has no scene class for it; the
-- video replays its own clips here, so this part replays the file's
-- SimpleLinearTransformationScene and ColumnsToBasisVectors under the recap.
--
-- Adapted from 3Blue1Brown's "Linear transformations and matrices"
-- (_2016/eola/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
-- The video sums up with clips of earlier scenes: grid lines staying
-- parallel and evenly spaced, i-hat and j-hat landing on the columns of
-- the 2x2 matrix example, then the general formula with "Where all the
-- intuition is"; the clip of a matrix moving its columns follows.
local m = require 'manim'
local C = require 'parts.columns'
local simple = require 'parts.simple-linear'

--- The general matrix-vector product with its brace, as the abstract
--- MatrixVectorMultiplication leaves it.
local function general_formula()
  local title = m.TexText('“2x2 Matrix”')
  title:to_corner(m.UL)
  local function mat(entries)
    local mt = m.Matrix(entries)
    return mt
  end
  local matrix = mat({ { 'a', 'b' }, { 'c', 'd' } })
  matrix:get_columns()[1]:set_color(m.X_COLOR)
  matrix:get_columns()[2]:set_color(m.Y_COLOR)
  local vector = mat({ { 'x' }, { 'y' } })
  local col1, col2 = mat({ { 'a' }, { 'c' } }), mat({ { 'b' }, { 'd' } })
  col1:get_entries():set_color(m.X_COLOR)
  col2:get_entries():set_color(m.Y_COLOR)
  local sum = m.VGroup(m.Tex('x'), col1, m.Tex('+'), m.Tex('y'), col2):arrange(m.RIGHT, 0.1)
  local rows = {}
  for k, letters in ipairs({ { 'a', 'b' }, { 'c', 'd' } }) do
    local entry = m.Tex(letters[1], 'x', '+', letters[2], 'y')
    entry[1]:set_color(m.X_COLOR)
    entry[4]:set_color(m.Y_COLOR)
    rows[k] = { entry }
  end
  local result = m.MobjectMatrix(rows)
  local formula = m.VGroup(matrix, vector, m.Tex('='), sum, m.Tex('='), result):arrange(m.RIGHT, 0.15)
  if formula:get_width() > m.FRAME_WIDTH - 1 then formula:set_width(m.FRAME_WIDTH - 1) end
  local brace = m.Brace(sum, m.DOWN)
  local words = m.TexText('Where all the intuition is', { color = m.YELLOW })
  words:next_to(brace, m.DOWN)
  return title, formula, m.VGroup(brace, words)
end

return function(scene)
  scene:section('To sum up', { source = 584 })
  local t0 = scene.time
  scene:clear()
  simple(scene, { { 3, 0 }, { 1, 2 } })
  local text = m.TexText('Grid lines remain', 'parallel', 'and', 'evenly spaced', { arg_separator = ' ' })
  text[2]:set_color(m.YELLOW)
  text[4]:set_color(m.GREEN)
  text:add_background_rectangle()
  text:shift(-text:get_bottom())
  scene:add(text)
  scene:wait(math.max(0, t0 + 12 - scene.time))
  scene:clear()
  local lt = scene:setup_linear_transformation({ clear = false })
  lt:apply_transposed_matrix({ { 3, -2 }, { 2, 1 } }, { run_time = 2 })
  scene:wait()

  scene:section('Matrices describe them', { source = 602 })
  scene:clear()
  local title, formula, brace = general_formula()
  scene:add(title)
  scene:play(m.FadeIn(formula))
  scene:play(m.FadeIn(brace))
  scene:wait(2)

  scene:section('Every matrix is a transformation', { source = 615 })
  scene:clear()
  lt = scene:setup_linear_transformation({ clear = false })
  C.move_matrix_columns(scene, lt, { { 1, 2 }, { 3, 1 } })
end
