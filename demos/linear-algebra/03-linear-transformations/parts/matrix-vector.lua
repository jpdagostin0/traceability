-- MatrixVectorMultiplication (and MatrixVectorMultiplicationAbstract with
-- `abstract`): where i-hat and j-hat land, packaged as the columns of a 2x2
-- matrix, and the matrix applied to a vector as the scaled sum of its
-- columns.
--
-- Adapted from 3Blue1Brown's "Linear transformations and matrices"
-- (_2016/eola/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local P = {}

function P.build_to_matrix(scene, lt, abstract)
  scene:wait()
  lt:apply_transposed_matrix({ { 3, -2 }, { 2, 1 } })
  scene:wait()
  local i_coords = m.vector_coordinate_label(lt.i_hat)
  local j_coords = m.vector_coordinate_label(lt.j_hat)
  if abstract then
    local new_i, new_j = m.Matrix({ 'a', 'c' }), m.Matrix({ 'b', 'd' })
    new_i:move_to(i_coords)
    new_j:move_to(j_coords)
    i_coords, j_coords = new_i, new_j
  end
  i_coords:set_color(m.X_COLOR)
  j_coords:set_color(m.Y_COLOR)
  local i_rect, j_rect = m.BackgroundRectangle(i_coords), m.BackgroundRectangle(j_coords)
  local ie, je = i_coords:get_mob_matrix(), j_coords:get_mob_matrix()
  local concrete_matrix = m.MobjectMatrix({ { ie[1][1]:copy(), je[1][1]:copy() }, { ie[2][1]:copy(), je[2][1]:copy() } },
    { add_background_rectangles_to_entries = true })
  concrete_matrix:to_edge(m.UP)
  local ce = concrete_matrix:get_mob_matrix()

  scene:play(m.Create(i_rect), m.Write(i_coords))
  scene:play(m.Create(j_rect), m.Write(j_coords))
  scene:wait()
  scene:remove(i_rect, j_rect)
  scene:play(
    m.Transform(m.VGroup(ie[1][1], ie[2][1], je[1][1], je[2][1]), m.VGroup(ce[1][1], ce[2][1], ce[1][2], ce[2][2])),
    m.Transform(i_coords:get_brackets(), concrete_matrix:get_brackets()),
    m.Transform(j_coords:get_brackets(), concrete_matrix:get_brackets():copy()),
    { run_time = 2 })
  local everything = m.VGroup()
  for _, mob in ipairs(scene.mobjects) do
    if mob ~= i_coords and mob ~= j_coords and mob.get_family then everything:add(mob) end
  end
  scene:remove(i_coords, j_coords)
  scene:add(concrete_matrix)
  scene:play(m.FadeOut(everything))
  return concrete_matrix
end

function P.label_matrix(scene, matrix)
  local title = m.TexText('“2x2 Matrix”')
  title:to_corner(m.UL)
  local columns = matrix:get_columns()
  local circles = {}
  for k, color in ipairs({ m.X_COLOR, m.Y_COLOR }) do
    local circle = m.Circle({ color = color })
    circle:stretch_to_fit_width(matrix:get_width() / 3)
    circle:stretch_to_fit_height(matrix:get_height())
    circle:move_to(columns[k])
    circles[k] = circle
  end
  local i_circle, j_circle = circles[1], circles[2]
  local i_message = m.TexText('Where $\\hat{\\imath}$ lands', { color = m.X_COLOR })
  local j_message = m.TexText('Where $\\hat{\\jmath}$ lands', { color = m.Y_COLOR })
  i_message:next_to(i_circle, m.DOWN, 2, m.RIGHT)
  j_message:next_to(j_circle, m.DOWN, 2, m.LEFT)
  local i_arrow = m.Arrow(i_message:get_top(), i_circle:get_bottom())
  local j_arrow = m.Arrow(j_message:get_top(), j_circle:get_bottom())

  scene:play(m.Write(title))
  scene:wait()
  scene:play(m.Create(i_circle))
  scene:play(m.Write(i_message, { run_time = 1.5 }), m.Create(i_arrow))
  scene:wait()
  scene:play(m.Create(j_circle))
  scene:play(m.Write(j_message, { run_time = 1.5 }), m.Create(j_arrow))
  scene:wait()
  scene:play(m.FadeOut(i_message), m.FadeOut(i_circle), m.FadeOut(i_arrow), m.FadeOut(j_message),
    m.FadeOut(j_circle), m.FadeOut(j_arrow))
  return title
end

--- The abstract case's label_matrix as the video shows it: instead of the
--- circles, a 16:9 inset of the concrete example's footage (i-hat landing
--- on (3, -2), j-hat on (2, 1)) under the matrix, its landing spots
--- labelled, at the video's pace.
function P.label_matrix_with_inset(scene, matrix)
  local title = m.TexText('“2x2 Matrix”')
  title:to_corner(m.UL)
  local faint = m.NumberPlane({ x_range = { -8, 8, 1 }, y_range = { -5, 5, 1 },
    background_line_style = { stroke_color = m.GREY, stroke_width = 1, stroke_opacity = 0.6 } })
  faint:get_axes():set_stroke(m.GREY, 1, 0.6)
  local plane = m.NumberPlane({ x_range = { -10, 10, 1 }, y_range = { -8, 8, 1 } })
  plane:get_axes():set_stroke(m.WHITE, 2)
  plane:apply_matrix({ { 3, 2 }, { -2, 1 } })
  local i_hat = m.Vector({ 3, -2, 0 }, { color = m.X_COLOR })
  local j_hat = m.Vector({ 2, 1, 0 }, { color = m.Y_COLOR })
  local i_coords = m.vector_coordinate_label(i_hat)
  local j_coords = m.vector_coordinate_label(j_hat)
  i_coords:set_color(m.X_COLOR)
  j_coords:set_color(m.Y_COLOR)
  -- Measured on the video: 8.9 x 5 units, centred at (0, -1.05).
  local scale, center = 5 / m.FRAME_HEIGHT, m.vec(0, -1.05, 0)
  local footage = m.VGroup(faint, plane, i_hat, j_hat)
  local labels = m.VGroup(i_coords, j_coords)
  for _, mob in ipairs({ footage, labels }) do
    mob:scale(scale, { about_point = m.ORIGIN })
    mob:shift(center)
  end
  local half_w, half_h = 8.9 / 2, 2.5
  local function mask(w, h, at)
    local r = m.Rectangle({ width = w, height = h, stroke_width = 0, fill_color = m.BLACK, fill_opacity = 1 })
    return r:move_to(at)
  end
  local masks = m.VGroup(
    mask(m.FRAME_WIDTH, 4, center + m.vec(0, half_h + 2, 0)), mask(m.FRAME_WIDTH, 4, center - m.vec(0, half_h + 2, 0)),
    mask(4, m.FRAME_HEIGHT, center - m.vec(half_w + 2, 0, 0)), mask(4, m.FRAME_HEIGHT, center + m.vec(half_w + 2, 0, 0)))
  masks:set_z_index(5)
  labels:set_z_index(6)
  -- The matrix and title stay over the margins.
  matrix:set_z_index(7)
  title:set_z_index(7)

  scene:play(m.Write(title))
  scene:wait(1.5)
  scene:play(m.FadeIn(footage), m.FadeIn(masks), { run_time = 0.5 })
  scene:wait(6.5)
  scene:play(m.Write(i_coords))
  scene:wait(1.5)
  scene:play(m.Write(j_coords))
  scene:wait()
  scene:remove(footage, masks, labels)
  return title
end

function P.show_result(scene, formula, abstract)
  local row1, row2
  if abstract then
    row1, row2 = { 'a', 'x', '+', 'b', 'y' }, { 'c', 'x', '+', 'd', 'y' }
  else
    row1, row2 = { '3', '(5)', '+', '2', '(7)' }, { '-2', '(5)', '+', '1', '(7)' }
  end
  local rows = {}
  for k, parts in ipairs({ row1, row2 }) do
    local row = m.Tex(unpack(parts))
    row[1]:set_color(m.X_COLOR)
    row[4]:set_color(m.Y_COLOR)
    rows[k] = { row }
  end
  local final_sum = m.MobjectMatrix(rows)
  local equals = m.Tex('=')
  equals:next_to(formula, m.RIGHT)
  final_sum:next_to(equals, m.RIGHT)
  scene:play(m.Write(equals, { run_time = 1 }), m.Write(final_sum))
  scene:wait()
end

function P.multiply_by_vector(scene, matrix, abstract)
  local vector = abstract and m.Matrix({ 'x', 'y' }) or m.Matrix({ 5, 7 })
  vector:set_height(matrix:get_height())
  vector:next_to(matrix, m.RIGHT, 2)
  local brace = m.Brace(vector, m.DOWN)
  local words = m.TexText('Any ol’ vector')
  words:next_to(brace, m.DOWN)
  scene:play(m.Write(vector), m.GrowFromCenter(brace), m.Write(words), { run_time = 1 })
  scene:wait()

  local ve = vector:get_mob_matrix()
  local v1, v2 = ve[1][1], ve[2][1]
  local mob_matrix = matrix:copy():get_mob_matrix()
  local col1 = m.MobjectMatrix({ { mob_matrix[1][1] }, { mob_matrix[2][1] } })
  local col2 = m.MobjectMatrix({ { mob_matrix[1][2] }, { mob_matrix[2][2] } })
  local formula = m.VGroup(v1:copy(), col1, m.Tex('+'), v2:copy(), col2)
  formula:arrange(m.RIGHT, 0.1)
  formula:center()
  local copy = matrix:copy():get_mob_matrix()
  -- Transform aligns submobject by submobject (manim): a Matrix is
  -- (entries, brackets), so each column starts as its entries plus two
  -- points for the brackets to grow from; plain entries would split into
  -- both entries and the brackets.
  local function column_start(e1, e2)
    local entries = m.VGroup(e1, e2)
    local c = entries:get_center()
    return m.VGroup(entries, m.VGroup(m.VectorizedPoint(c), m.VectorizedPoint(c)))
  end
  local formula_start = m.VGroup(v1:copy(), column_start(copy[1][1], copy[2][1]), m.VectorizedPoint(),
    v2:copy(), column_start(copy[1][2], copy[2][2]))
  scene:play(m.FadeOut(brace), m.FadeOut(words), m.Transform(formula_start, formula, { run_time = 2 }))
  scene:wait()
  return vector, formula_start
end

function P.reposition_matrix_and_vector(scene, matrix, vector, formula, sources)
  local start_state = m.VGroup(matrix, vector)
  local end_state = start_state:copy()
  end_state:arrange(m.RIGHT, 0.1)
  local equals = m.Tex('=')
  equals:next_to(formula, m.LEFT)
  end_state:next_to(equals, m.LEFT)
  local brace = m.Brace(formula, m.DOWN)
  local brace_words = m.TexText('Where all the intuition is', { color = m.YELLOW })
  brace_words:next_to(brace, m.DOWN)
  scene:section('Matrix-vector multiplication', { source = sources[1] })
  scene:play(m.Transform(start_state, end_state), m.Write(equals, { run_time = 1 }))
  scene:wait()
  scene:section('Where all the intuition is', { source = sources[2] })
  scene:play(m.FadeIn(brace), m.FadeIn(brace_words))
  scene:wait()
end

--- The whole scene; `s` holds the video times of its beats.
function P.play(scene, abstract, s)
  local lt = scene:setup_linear_transformation({ clear = false })
  local matrix = P.build_to_matrix(scene, lt, abstract)
  scene:section(abstract and 'Columns are where the basis lands' or 'A 2x2 matrix', { source = s.label })
  if abstract then P.label_matrix_with_inset(scene, matrix) else P.label_matrix(scene, matrix) end
  scene:section(abstract and 'Apply it to (x, y)' or 'Apply it to a vector', { source = s.multiply })
  local vector, formula = P.multiply_by_vector(scene, matrix, abstract)
  scene:section(abstract and '(ax + by, cx + dy)' or 'Scale the columns and add', { source = s.result })
  P.show_result(scene, formula, abstract)
  if s.reposition then P.reposition_matrix_and_vector(scene, matrix, vector, formula, s.reposition) end
end

return P
