-- Define2dCrossProduct's methods, with its CONFIG (`v_coords`, `w_coords`)
-- in a state table (TwoDCrossProductExample subclasses it).
--
-- Adapted from 3Blue1Brown's "Cross products" (_2016/eola/chapter8.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local D = {}

local V_TEX, W_TEX = C.vect_tex('v', 'w')

--- The scene set up as the class's LinearTransformationScene (no basis
--- vectors). Returns the state table.
function D.new(scene, cfg)
  C.flat(scene)
  scene:setup_linear_transformation({ show_basis_vectors = false })
  return { scene = scene, v_coords = cfg.v_coords, w_coords = cfg.w_coords }
end

--- The matrix whose columns are v and w.
function D.matrix_of(st)
  local v, w = st.v_coords, st.w_coords
  return m.Matrix({ { v[1], w[1] }, { v[2], w[2] } })
end

function D.initial_definition(st)
  local scene = st.scene
  st.plane_saved = scene.plane:copy()
  scene.plane:fade()
  local v = scene:add_vector(st.v_coords, { color = C.V_COLOR })
  local w = scene:add_vector(st.w_coords, { color = C.W_COLOR })
  scene:forget(v, w)
  for _, entry in ipairs({ { v, 'v', 'left' }, { w, 'w', 'right' } }) do
    local vect = entry[1]
    local color = vect:get_color()
    vect.label = scene:label_vector(vect, entry[2], { color = color, direction = entry[3] })
    vect.coord_array = m.vector_coordinate_label(vect, { color = color })
  end
  for _, vect in ipairs({ v, w }) do
    scene:play(m.Write(vect.coord_array, { run_time = 1 }))
  end
  local times = m.Tex('\\times')
  local v_target, w_target = v.label:copy(), w.label:copy()
  local cross_product = m.VGroup(v_target, times, w_target)
  cross_product:arrange(m.RIGHT)
  local matrix = D.matrix_of(st)
  matrix:set_column_colors(C.V_COLOR, C.W_COLOR)
  local det_text = m.get_det_text(matrix, nil, { background_rect = true })
  local full_det = m.VGroup(det_text, matrix)
  local equals = m.Tex('=')
  local equation = m.VGroup(cross_product, equals, full_det)
  equation:arrange(m.RIGHT)
  equation:to_corner(m.UL)

  local matrix_background = m.BackgroundRectangle(matrix)
  local cross_background = m.BackgroundRectangle(cross_product)
  -- Backings on the "det" word and the equals sign only: one over the
  -- whole det(...) would hide the matrix drawn under it.
  equals:add_background_rectangle()

  local disclaimer = m.TexText('$^*$ See “Note on conventions” in description')
  disclaimer:scale(0.7)
  disclaimer:set_color(m.RED)
  disclaimer:next_to(det_text:get_corner(m.UR), m.RIGHT, 0)
  disclaimer:add_background_rectangle()

  scene:play(m.FadeIn(cross_background), m.TransformFromCopy(v.label, v_target),
    m.TransformFromCopy(w.label, w_target), m.Write(times))
  scene:wait()
  scene:play(m.Create(matrix_background), m.Write(matrix:get_brackets()), { run_time = 1 })
  local columns = matrix:get_columns()
  scene:play(m.TransformFromCopy(v.coord_array:get_entries(), columns[1]))
  scene:play(m.TransformFromCopy(w.coord_array:get_entries(), columns[2]))
  scene:remove(matrix:get_brackets(), columns[1], columns[2])
  matrix:add_to_back(matrix_background)
  scene:add(matrix)
  scene:wait()
  scene:play(m.Write(equals), m.Write(det_text))
  scene:wait()
  scene:play(m.FadeIn(disclaimer))
  scene:wait()
  scene:play(m.FadeOut(disclaimer))
  scene:wait()

  cross_product:add_to_back(cross_background)
  cross_product:add(equals)
  st.cross_product, st.matrix, st.det_text, st.v, st.w = cross_product, matrix, det_text, v, w
end

function D.show_transformation(st)
  local scene = st.scene
  local matrix = st.matrix:copy()
  local fades = {}
  for _, mob in ipairs(scene.mobjects) do
    if mob ~= scene.plane and mob ~= scene.background_plane then fades[#fades + 1] = m.FadeOut(mob) end
  end
  scene:add(matrix)
  fades[#fades + 1] = m.Transform(scene.plane, st.plane_saved)
  scene:play(unpack(fades))
  scene:add(matrix)
  local basis = scene:get_basis_vectors()
  local i_hat, j_hat = basis[1], basis[2]
  st.i_saved, st.j_saved = i_hat:copy(), j_hat:copy()
  local basis_labels = scene:get_basis_vector_labels()
  scene:play(m.Create(i_hat), m.Create(j_hat), m.Write(basis_labels))
  scene:wait()

  local side_brace = m.Brace(matrix, m.RIGHT)
  local transform_words = side_brace:get_text('Linear transformation')
  transform_words:add_background_rectangle()
  local columns = matrix:get_columns()
  local both_words = {}
  for k, entry in ipairs({ { 'i', m.X_COLOR }, { 'j', m.Y_COLOR } }) do
    local col = columns[k]
    local words = m.TexText('Where $\\hat\\' .. entry[1] .. 'math$ lands')
    words:set_color(entry[2])
    words:add_background_rectangle()
    words:next_to(col, m.DOWN, m.LARGE_BUFF)
    words.arrow = m.Arrow(words:get_top(), col:get_bottom(), { color = entry[2] })
    both_words[k] = words
  end
  local i_words, j_words = both_words[1], both_words[2]

  scene:play(m.GrowFromCenter(side_brace), m.Write(transform_words))
  scene:play(m.Write(i_words), m.Create(i_words.arrow), columns[1]:animate():set_color(m.X_COLOR))
  scene:wait()
  scene:play(m.Transform(i_words, j_words), m.Transform(i_words.arrow, j_words.arrow),
    columns[2]:animate():set_color(m.Y_COLOR))
  scene:wait()
  scene:play(m.FadeOut(i_words), m.FadeOut(i_words.arrow), m.FadeOut(basis_labels))

  scene:add_vector(i_hat, { animate = false })
  scene:add_vector(j_hat, { animate = false })
  scene:play(m.FadeOut(side_brace), m.FadeOut(transform_words))
  scene:add_foreground_mobject(matrix)
  scene:apply_transposed_matrix({ st.v_coords, st.w_coords })
  scene:wait()
  scene:play(m.FadeOut(scene.plane))
  local v, w = st.v, st.w
  scene:play(m.Create(v), m.Create(w), m.FadeIn(v.label), m.FadeIn(w.label),
    m.FadeIn(v.coord_array), m.FadeIn(w.coord_array),
    m.ApplyMethod(matrix, function(mx) mx:set_column_colors(C.V_COLOR, C.W_COLOR) end))
  scene:wait()
  st.i_hat, st.j_hat, st.matrix = i_hat, j_hat, matrix
end

function D.transform_square(st)
  local scene, v, w = st.scene, st.v, st.w
  local det_text = st.det_text
  scene:play(m.Write(det_text))
  scene:add_foreground_mobject(det_text)

  local vect_stuffs = m.VGroup(v, v.label, v.coord_array, w, w.label, w.coord_array)
  scene:play(m.FadeOut(vect_stuffs))
  -- The plane and the basis vectors come back untransformed (manim faded
  -- them out completely and restored their saved states).
  local plane = scene.plane
  plane:become(st.plane_saved:copy():fade(1))
  st.i_hat:become(st.i_saved:copy():fade(1))
  st.j_hat:become(st.j_saved:copy():fade(1))
  scene:add(plane, st.i_hat, st.j_hat)
  scene:play(m.Transform(plane, st.plane_saved:copy()), m.Transform(st.i_hat, st.i_saved:copy()),
    m.Transform(st.j_hat, st.j_saved:copy()))
  scene:add_unit_square({ animate = true, opacity = 0.2 })
  scene:wait()
  scene:apply_transposed_matrix({ st.v_coords, st.w_coords })
  scene:wait()
  scene:play(m.FadeOut(plane), m.FadeIn(vect_stuffs))
  scene:add_foreground_mobject(st.cross_product)
  scene:play(m.Write(st.cross_product))

  local det_text_brace = m.Brace(det_text)
  local area_words = det_text_brace:get_text('Area of this parallelogram')
  area_words:add_background_rectangle()
  local area_arrow = m.Arrow(area_words:get_bottom(), scene.square:get_center(), { color = m.WHITE })
  scene:play(m.GrowFromCenter(det_text_brace), m.Write(area_words), m.Create(area_arrow))
  scene:wait()

  local pm = m.VGroup(m.Tex('+'), m.Tex('-'))
  pm:set_color_by_gradient(m.GREEN, m.RED)
  pm:arrange(m.DOWN, m.SMALL_BUFF)
  pm:add_to_back(m.BackgroundRectangle(pm))
  pm:next_to(area_words, m.LEFT, nil, m.DOWN)
  scene:play(m.GrowFromPoint(pm, scene.square:get_center(), { path_arc = -math.pi / 2 }))
  scene:wait()
  scene:play(m.FadeOut(area_arrow), m.FadeOut(v.coord_array), m.FadeOut(w.coord_array))
  st.area_words, st.det_text_brace, st.pm = area_words, det_text_brace, pm
end

--- The vector `vect` turned by `angle` about the origin and its label
--- rebuilt beside it on `direction`.
local function turned(scene, vect, angle, name, direction)
  local target = vect:copy():rotate(angle, { about_point = m.ORIGIN })
  local label = scene:get_vector_label(target, name, { color = vect:get_color(), direction = direction })
  return target, label
end

function D.show_orientation_rule(st)
  local scene, v, w, square = st.scene, st.v, st.w, st.square or st.scene.square
  scene:remove(st.i_hat, st.j_hat)
  -- Clear the area words so the orientation words above the square read.
  scene:play(m.FadeOut(st.area_words), m.FadeOut(st.det_text_brace), m.FadeOut(st.pm))
  local angle = math.pi / 3
  local saved = { square:copy(), v:copy(), w:copy(), v.label:copy(), w.label:copy() }
  local v_t, v_label_t = turned(scene, v, -angle, 'v', 'left')
  local w_t, w_label_t = turned(scene, w, angle, 'w', 'right')
  local square_t = scene:get_unit_square({ opacity = 0.2 })
  local a, b = v_t:get_end(), w_t:get_end()
  square_t:apply_function(scene:get_transposed_matrix_transformation({ { a[1], a[2] }, { b[1], b[2] } }))
  scene:play(m.Transform(square, square_t), m.Transform(v, v_t), m.Transform(w, w_t),
    m.Transform(v.label, v_label_t), m.Transform(w.label, w_label_t))
  scene:wait()

  local words_list = {}
  for k, word in ipairs({ '\\text{positive}', '\\text{negative}' }) do
    local words = m.Tex(V_TEX, '\\times', W_TEX, '\\text{ is }', word)
    words:set_color_by_tex(V_TEX, C.V_COLOR)
    words:set_color_by_tex(W_TEX, C.W_COLOR)
    words:set_color_by_tex('\\text{positive}', m.GREEN)
    words:set_color_by_tex('\\text{negative}', m.RED)
    words:add_background_rectangle()
    words:next_to(square, m.UP)
    words_list[k] = words
  end
  local positive_words, negative_words = words_list[1], words_list[2]
  local arc = C.get_arc(v, w)
  arc:set_color(m.GREEN)
  scene:play(m.Write(positive_words), m.Create(arc))
  scene:wait()
  scene:remove(arc)
  scene:play(m.Transform(square, saved[1]), m.Transform(v, saved[2]), m.Transform(w, saved[3]),
    m.Transform(v.label, saved[4]), m.Transform(w.label, saved[5]))
  arc = C.get_arc(v, w)
  arc:set_color(m.RED)
  negative_words:next_to(square, m.UP)
  scene:play(m.Transform(positive_words, negative_words), m.Create(arc))
  scene:wait()

  local anticommute = m.Tex(V_TEX, '\\times', W_TEX, '=-', W_TEX, '\\times', V_TEX)
  anticommute:shift(m.RIGHT * m.FRAME_WIDTH / 4)
  anticommute:to_edge(m.UP)
  anticommute:set_color_by_tex(V_TEX, C.V_COLOR)
  anticommute:set_color_by_tex(W_TEX, C.W_COLOR)
  anticommute:add_background_rectangle()
  -- Each vector swings onto the other (length and direction) and back.
  local v_t2 = w:copy():set_color(C.V_COLOR)
  local w_t2 = v:copy():set_color(C.W_COLOR)
  local v_label_t2 = v.label:copy():move_to(w.label)
  local w_label_t2 = w.label:copy():move_to(v.label)
  scene:play(m.FadeOut(arc), m.Transform(positive_words, anticommute))
  scene:play(m.Transform(v, v_t2), m.Transform(w, w_t2), m.Transform(v.label, v_label_t2),
    m.Transform(w.label, w_label_t2), { rate_func = m.there_and_back, run_time = 2 })
  scene:wait()
end

return D
