-- MatrixVectorMultiplicationAbstract (from chapter 3): where i-hat and
-- j-hat land become the columns of [[a, b], [c, d]], and the matrix times
-- (x, y) is x times the first column plus y times the second.
--
-- Adapted from 3Blue1Brown's "Matrix multiplication as composition"
-- (class MatrixVectorMultiplication in _2016/eola/chapter3.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local function build_to_matrix(lt)
  local scene = lt
  lt:wait()
  lt:apply_transposed_matrix({ { 3, -2 }, { 2, 1 } })
  lt:wait()
  local i_place = m.vector_coordinate_label(lt.i_hat)
  local j_place = m.vector_coordinate_label(lt.j_hat)
  local i_coords = m.Matrix({ 'a', 'c' }):move_to(i_place)
  local j_coords = m.Matrix({ 'b', 'd' }):move_to(j_place)
  i_coords:set_color(m.X_COLOR)
  j_coords:set_color(m.Y_COLOR)
  for _, coords in ipairs({ i_coords, j_coords }) do coords.rect = m.BackgroundRectangle(coords) end

  local concrete = m.Matrix({ { 'a', 'b' }, { 'c', 'd' } }, { add_background_rectangles_to_entries = true })
  -- (manim shifted c down by half its height for 2016's centred entries;
  -- ours share a baseline, so c stays level with d.)
  concrete:to_edge(m.UP)

  scene:play(m.Create(i_coords.rect), m.Write(i_coords))
  scene:play(m.Create(j_coords.rect), m.Write(j_coords))
  scene:wait()
  scene:remove(i_coords.rect, j_coords.rect)
  local im, jm, cm = i_coords:get_mob_matrix(), j_coords:get_mob_matrix(), concrete:get_mob_matrix()
  scene:play(
    m.Transform(m.VGroup(im[1][1], jm[1][1], im[2][1], jm[2][1]),
      m.VGroup(cm[1][1], cm[1][2], cm[2][1], cm[2][2])),
    m.Transform(i_coords:get_brackets(), concrete:get_brackets()),
    m.Transform(j_coords:get_brackets(), concrete:get_brackets()),
    { run_time = 2, lag_ratio = 0 })
  local fades = C.fade_outs(C.others(scene, { i_coords, j_coords }))
  scene:remove(i_coords, j_coords)
  scene:add(concrete)
  fades[#fades + 1] = m.Wait(1)
  scene:play(unpack(fades))
  return concrete
end

local function label_matrix(scene, matrix)
  local title = m.TexText('“2x2 Matrix”')
  title:to_edge(m.UL)
  local circles = {}
  local columns = matrix:get_columns()
  for i, color in ipairs({ m.X_COLOR, m.Y_COLOR }) do
    local circle = m.Circle({ color = color })
    circle:stretch_to_fit_width(matrix:get_width() / 3)
    circle:stretch_to_fit_height(matrix:get_height())
    circle:move_to(columns[i])
    circles[i] = circle
  end
  local i_message = m.TexText('Where $\\hat{\\imath}$ lands', { color = m.X_COLOR })
  local j_message = m.TexText('Where $\\hat{\\jmath}$ lands', { color = m.Y_COLOR })
  i_message:next_to(circles[1], m.DOWN, 2, m.RIGHT)
  j_message:next_to(circles[2], m.DOWN, 2, m.LEFT)
  local i_arrow = m.Arrow(i_message:get_top(), circles[1]:get_bottom(), { color = m.YELLOW_C })  -- 2016 Arrow default
  local j_arrow = m.Arrow(j_message:get_top(), circles[2]:get_bottom(), { color = m.YELLOW_C })  -- 2016 Arrow default

  scene:play(m.Write(title))
  scene:wait()
  scene:play(m.Create(circles[1]))
  scene:play(m.Write(i_message, { run_time = 1.5 }), m.Create(i_arrow))
  scene:wait()
  scene:play(m.Create(circles[2]))
  scene:play(m.Write(j_message, { run_time = 1.5 }), m.Create(j_arrow))
  scene:wait()
  scene:play(unpack(C.fade_outs({ i_message, circles[1], i_arrow, j_message, circles[2], j_arrow })))
  return title
end

local function multiply_by_vector(scene, matrix)
  local vector = m.Matrix({ 'x', 'y' })
  vector:set_height(matrix:get_height())
  vector:next_to(matrix, m.RIGHT, 2)
  local brace = m.Brace(vector, m.DOWN)
  local words = m.TexText("Any ol' vector")
  words:next_to(brace, m.DOWN)
  scene:play(m.Write(vector), m.GrowFromCenter(brace), m.Write(words), { run_time = 1 })
  scene:wait()

  local v = vector:get_mob_matrix()
  local mm = matrix:get_mob_matrix()
  local col1 = m.MobjectMatrix({ { mm[1][1]:copy() }, { mm[2][1]:copy() } })
  local col2 = m.MobjectMatrix({ { mm[1][2]:copy() }, { mm[2][2]:copy() } })
  local formula = m.VGroup(v[1][1]:copy(), col1, m.Tex('+'), v[2][1]:copy(), col2)
  formula:arrange(m.RIGHT, 0.1)
  formula:center()
  -- Transform aligns submobject by submobject (manim): a Matrix is
  -- (entries, brackets), so each column starts as its entries plus two
  -- points for the brackets to grow from; plain entries would split into
  -- both entries and the brackets.
  local function column_start(e1, e2)
    local entries = m.VGroup(e1, e2)
    local c = entries:get_center()
    return m.VGroup(entries, m.VGroup(m.VectorizedPoint(c), m.VectorizedPoint(c)))
  end
  local start = m.VGroup(v[1][1]:copy(), column_start(mm[1][1]:copy(), mm[2][1]:copy()), m.VectorizedPoint(),
    v[2][1]:copy(), column_start(mm[1][2]:copy(), mm[2][2]:copy()))
  scene:play(m.FadeOut(brace), m.FadeOut(words), m.Transform(start, formula, { run_time = 2, lag_ratio = 0 }))
  scene:wait()

  -- show_result
  local rows = {}
  for i, parts in ipairs({ { 'a', 'x', '+', 'b', 'y' }, { 'c', 'x', '+', 'd', 'y' } }) do
    -- One Tex in parts (as chapter 3's show_result): separate terms spaced by
    -- their boxes came out loose ("a x+b y").
    local row = m.Tex(unpack(parts))
    row[1]:set_color(m.X_COLOR)
    row[4]:set_color(m.Y_COLOR)
    rows[i] = { row }
  end
  local final_sum = m.MobjectMatrix(rows)
  local equals = m.Tex('=')
  equals:next_to(formula, m.RIGHT)
  final_sum:next_to(equals, m.RIGHT)
  scene:play(m.Write(equals, { run_time = 1 }), m.Write(final_sum))
  scene:wait()
  return vector, start
end

local function reposition_matrix_and_vector(scene, matrix, vector, formula)
  local start_state = m.VGroup(matrix, vector)
  local end_state = start_state:copy()
  end_state:arrange(m.RIGHT, 0.1)
  local equals = m.Tex('=')
  equals:next_to(formula, m.LEFT)
  end_state:next_to(equals, m.LEFT)
  local brace = m.Brace(formula, m.DOWN)
  local brace_words = m.TexText('Where all the intuition is', { color = m.YELLOW })
  brace_words:next_to(brace, m.DOWN)
  scene:play(m.Transform(start_state, end_state, { lag_ratio = 0 }), m.Write(equals, { run_time = 1 }))
  scene:wait()
  scene:play(m.FadeIn(brace), m.FadeIn(brace_words))
  scene:wait()
end

return function(scene)
  scene:section('Matrix-vector multiplication', { source = 93 })
  local lt = C.lt(scene)
  -- The video cuts in once the matrix sits at the top (“2x2 Matrix”).
  scene:force_skipping()
  local matrix = build_to_matrix(lt)
  scene:revert_to_original_skipping_status()
  label_matrix(scene, matrix)
  local vector, formula = multiply_by_vector(scene, matrix)
  reposition_matrix_and_vector(scene, matrix, vector, formula)
  -- Then a clip of chapter 3's ColumnsToBasisVectors, from i-hat's landing.
  require('parts.columns').columns_to_basis_vectors(scene, { { 3, 1 }, { 1, 2 } }, { -1, 2 }, { skip_first = true })
  scene:wait(2)
end
