-- TransformingAreasYCoord (and TransformingAreasXCoord, its CONFIG with
-- index 0) as a helper: the parallelogram on a basis vector and the mystery
-- input, whose signed area is one coordinate; the matrix scales it by
-- det(A); solving for the coordinate gives Cramer's rule. The video cuts
-- the classes into pieces (the 3D shots come between), so each method is a
-- function the parts call, and a later piece replays the earlier ones
-- (skipping) to start where they end.
--
-- Adapted from 3Blue1Brown's "Cramer's rule, explained geometrically"
-- (_2018/cramer.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local A = {}

--- `index` is the coordinate the class computes: 1 for x, 2 for y.
function A.new(scene, index, sources)
  return {
    scene = scene, index = index, non_index = 3 - index,
    matrix = { { 2, -1 }, { 0, 1 } }, input_vect = { 3, 2 }, array_scale_factor = 0.7,
    sources = sources or {},
  }
end

local function section(st, key, name)
  local s = st.sources[key]
  if s then st.scene:section(name, { source = s }) end
end

--- setup + init_matrix + init_plane.
function A.setup(st)
  local scene = st.scene
  scene:setup_linear_transformation()
  scene.plane:set_stroke(nil, 2)
  for _, v in ipairs(scene.basis_vectors.submobjects) do v:set_z_index(1) end
end

--- get_input_parallelogram: the unit square with its `index` side swapped
--- for the input vector ending at `input_end`; gold when the signed area is
--- negative.
function A.get_input_parallelogram(st, input_end)
  local e = { m.vec(1, 0, 0), m.vec(0, 1, 0) }
  e[st.index] = m.vec(input_end[1], input_end[2], 0)
  local color = input_end[st.index] < 0 and m.GOLD or m.YELLOW
  return m.Polygon(m.ORIGIN, e[1], e[1] + e[2], e[2],
    { color = color, stroke_width = 3, fill_color = color, fill_opacity = 0.3 })
end

--- get_parallelogram_braces: braces under and right of the parallelogram,
--- labelled x and y.
function A.get_parallelogram_braces(ip)
  local braces = m.VGroup()
  for k, dir in ipairs({ m.DOWN, m.RIGHT }) do
    local brace = m.Brace(ip, dir)
    local label = brace:get_tex(({ 'x', 'y' })[k])
    label:add_background_rectangle()
    label:set_color(({ C.X_COLOR, C.Y_COLOR })[k])
    brace.label = label
    braces:add(brace)
  end
  return braces
end

local function sign(x) if x > 0 then return 1 elseif x < 0 then return -1 end return 0 end

--- set_input_vect_label_position: beside the tip, away from the origin.
function A.set_input_vect_label_position(vector_mob, label)
  local v = vector_mob:get_end() - vector_mob:get_start()
  label:next_to(vector_mob:get_end(), m.vec(sign(v[1]), sign(v[2]), 0), m.SMALL_BUFF)
  return label
end

local function wiggle_vector(scene, vector_mob)
  scene:play(m.Rotate(vector_mob, 15 * m.DEGREES, { about_point = m.ORIGIN, rate_func = m.wiggle }))
end

--- A row of separate TeX pieces (each its own box), bottoms aligned.
local function row(strings)
  local g = m.VGroup()
  for _, s in ipairs(strings) do g:add(m.Tex(s)) end
  g:arrange(m.RIGHT, m.SMALL_BUFF, { aligned_edge = m.DOWN })
  for i, s in ipairs(strings) do
    if s == '=' or s == '\\times' then g[i]:shift(m.UP * 0.06) end
  end
  return g
end

--- show_coord_parallelogram. `opts.short` stops before "Run with me"
--- (where the video cuts TransformingAreasXCoord off).
function A.show_coord_parallelogram(st, opts)
  opts = opts or {}
  local scene, index, non_index = st.scene, st.index, st.non_index
  local basis_vectors = scene.basis_vectors

  local input_vect_mob = scene:get_vector(st.input_vect, { color = C.INPUT_COLOR })
  input_vect_mob:set_z_index(1)
  local input_vect_label = m.Matrix({ 'x', 'y' })
  input_vect_label:add_background_rectangle()
  input_vect_label:scale(st.array_scale_factor)
  A.set_input_vect_label_position(input_vect_mob, input_vect_label)
  input_vect_label:set_z_index(2)

  local basis_labels = m.VGroup()
  for k, entry in ipairs({ { '\\imath', 'right' }, { '\\jmath', 'left' } }) do
    basis_labels:add(scene:get_vector_label(basis_vectors[k], '\\mathbf{\\hat{' .. entry[1] .. '}}',
      { direction = entry[2] }))
  end
  basis_labels:set_z_index(2)

  local ip = A.get_input_parallelogram(st, input_vect_mob:get_end())
  local arrow_dir = index == 1 and (m.DOWN * 1.5 + m.RIGHT) or m.DR
  local area_arrow = m.Vector(arrow_dir, { color = m.WHITE, stroke_width = 2.5, tip_length = 0.2 })
  area_arrow:shift(ip:get_center() - area_arrow:get_end() + m.DL * m.SMALL_BUFF)
  area_arrow:set_z_index(2)
  local area_words = row({ '\\text{Area}', '=', '1', '\\times', ({ 'x', 'y' })[index] })
  area_words[1]:set_color(m.YELLOW)
  area_words[5]:set_color(({ C.X_COLOR, C.Y_COLOR })[index])
  -- "Area" just up and left of the arrow's start.
  area_words:shift(area_arrow:get_start() + m.vec(-m.SMALL_BUFF, m.SMALL_BUFF, 0) - area_words[1]:get_corner(m.DR))
  area_words.rect = m.BackgroundRectangle(area_words)
  area_words:set_z_index(3)
  area_words.rect:set_z_index(2)

  local basis_end = basis_vectors[non_index]:get_end()
  local unit_brace = m.Brace(m.Line(m.ORIGIN, basis_end), ({ m.DOWN, m.LEFT })[non_index])
  local one = unit_brace:get_tex('1')
  one:add_background_rectangle()
  local coord_brace = A.get_parallelogram_braces(ip)[index]
  for _, mob in ipairs({ unit_brace, one, coord_brace, coord_brace.label }) do mob:set_z_index(2) end

  scene:add(input_vect_mob, input_vect_label, basis_labels)
  scene:play(m.FadeIn(ip))
  scene:play(
    m.ShowCreationThenDestruction(m.SurroundingRectangle(basis_labels[non_index])),
    m.GrowArrow(basis_vectors[non_index]:copy(), { remover = true })
  )
  scene:play(
    m.ShowCreationThenDestruction(m.SurroundingRectangle(input_vect_label)),
    m.GrowArrow(input_vect_mob:copy(), { remover = true })
  )
  scene:wait()
  section(st, 'area', 'Area')
  scene:play(m.FadeIn(area_words.rect), m.Write(m.VGroup(area_words[1], area_words[2])), m.GrowArrow(area_arrow))
  scene:wait()
  scene:play(m.FadeOut(basis_labels), m.GrowFromCenter(unit_brace), m.FadeIn(one), m.FadeIn(area_words[3]))
  scene:wait()
  scene:play(m.GrowFromCenter(coord_brace), m.FadeIn(coord_brace.label),
    m.FadeIn(m.VGroup(area_words[4], area_words[5])))
  scene:wait()
  local left = area_words.rect:get_left()
  local new_width = m.VGroup(area_words[1], area_words[2], area_words[3]):get_width() + m.SMALL_BUFF
  local shift = m.RIGHT * (area_words[3]:get_left()[1] - area_words[5]:get_left()[1])
  scene:play(
    m.ApplyMethod(area_words.rect, function(r)
      r:stretch_to_fit_width(new_width)
      r:move_to(left, m.LEFT)
    end),
    m.FadeOut(m.VGroup(area_words[3], area_words[4])),
    area_words[5]:animate():shift(shift)
  )
  local three, times = area_words[3], area_words[4]
  area_words:remove(three, times)
  scene:wait()

  st.input_parallelogram, st.area_words, st.area_arrow = ip, area_words, area_arrow
  st.input_vect_mob, st.input_vect_label = input_vect_mob, input_vect_label
  if opts.short then return end

  -- Run with me
  section(st, 'run', 'Run with me')
  local morty = m.Mortimer({ height = 2, flip = false })
  morty:to_corner(m.DL)
  local randy = m.Randolph({ height = 2, color = m.BLUE_C, flip = true })
  randy:move_to(m.RIGHT * 4)
  randy:to_edge(m.DOWN)
  scene:play(m.FadeIn(randy))
  randy:change_mode('confused')
  scene:play(randy:animate():look_at(ip))
  scene:play(m.Blink(randy), m.FadeIn(morty))
  scene:play(m.PiCreatureSays(morty, 'Run with \\\\ me here...', { look_at = randy.eyes }),
    randy:animate():look_at(morty.eyes))
  scene:play(m.Blink(morty))
  scene:play(m.FadeOut(m.VGroup(morty, morty.bubble, randy)))

  -- Signed area
  section(st, 'signed', 'Signed area')
  local signed = m.TexText('Signed')
  signed:set_color(m.YELLOW)
  signed:next_to(area_words, m.LEFT)
  signed:set_z_index(3)
  area_words:add_to_back(signed)
  local right = area_words.rect:get_right()
  local width = area_words:get_width() + m.SMALL_BUFF
  scene:play(
    m.ApplyMethod(area_words.rect, function(r)
      r:stretch_to_fit_width(width)
      r:move_to(right, m.RIGHT)
    end),
    m.Write(signed)
  )

  -- The input swings half a turn and back: the parallelogram flips and
  -- its signed area turns negative.
  local brace_group = m.VGroup(coord_brace, coord_brace.label)
  local start_end = input_vect_mob:get_end()
  local ip_center = ip:get_center()
  local moving = m.VGroup(ip, input_vect_mob, brace_group, input_vect_label, area_arrow, area_words.rect, area_words)
  scene:play(m.UpdateFromAlphaFunc(moving, function(g, a)
    local angle = math.pi * a
    local c, s = math.cos(angle), math.sin(angle)
    local e = m.vec(c * start_end[1] - s * start_end[2], s * start_end[1] + c * start_end[2], 0)
    local new_ip = A.get_input_parallelogram(st, e)
    g[1]:become(new_ip)
    g[2]:become(m.Vector(e, { color = C.INPUT_COLOR }))
    local nb = A.get_parallelogram_braces(new_ip)[index]
    g[3][1]:become(nb)
    g[3][2]:become(nb.label)
    A.set_input_vect_label_position(g[2], g[4])
    local delta = new_ip:get_center() - ip_center
    for k = 5, 7 do g[k]:shift(delta) end
  end, { run_time = 9, rate_func = m.there_and_back_with_pause }))

  scene:play(m.LaggedStartMap(m.FadeOut, m.VGroup(unit_brace, one, coord_brace, coord_brace.label)))
end

--- transform_space: apply A; every area scales by det(A), this
--- parallelogram's too.
function A.transform_space(st)
  local scene, index, non_index = st.scene, st.index, st.non_index
  local matrix = st.matrix
  local ip, area_words, area_arrow = st.input_parallelogram, st.area_words, st.area_arrow
  local input_vect_mob, input_vect_label = st.input_vect_mob, st.input_vect_label
  local basis_vectors = scene.basis_vectors

  local apply_words = m.TexText('Apply')
  apply_words:add_background_rectangle()
  local matrix_mobject = m.IntegerMatrix(matrix)
  matrix_mobject:set_column_colors(C.X_COLOR, C.Y_COLOR)
  matrix_mobject:add_background_rectangle()
  matrix_mobject:next_to(apply_words, m.RIGHT)
  local matrix_brace = m.Brace(matrix_mobject, m.DOWN)
  local matrix_label = matrix_brace:get_tex('A')
  matrix_label:add_background_rectangle()
  local apply_group = m.VGroup(apply_words, matrix_mobject, matrix_brace, matrix_label)
  apply_group:to_corner(m.UL, m.MED_SMALL_BUFF)
  apply_group:set_z_index(101)

  local area_scale_words = m.VGroup(m.TexText('All areas get scaled by'), m.Tex('\\det(A)'))
  area_scale_words:arrange(m.RIGHT, m.MED_SMALL_BUFF)
  area_scale_words:scale(1.5)
  area_scale_words:move_to(m.DOWN * 2)
  area_scale_words:add_background_rectangle()
  area_scale_words:set_z_index(101)
  local det_part = area_scale_words[3]

  local blobs = m.VGroup(
    m.Circle({ radius = 0.5 }):move_to(m.LEFT * 2 + m.UP),
    m.Square({ side_length = 1 }):rotate(2 * math.pi / 12):move_to(m.UP * 2 + m.RIGHT * 0.5),
    m.Tex('\\pi'):scale(3):move_to(m.RIGHT * 3)
  )
  blobs:set_stroke(m.YELLOW, 3)
  blobs:set_fill(m.YELLOW, 0.3)
  blobs[3]:set_fill(m.YELLOW, 0.6)

  scene:add_transformable_mobject(ip)
  scene:add_vector(input_vect_mob, { animate = false })
  scene:play(m.Write(apply_words), m.FadeIn(matrix_mobject), m.GrowFromCenter(matrix_brace), m.Write(matrix_label))
  scene:add_foreground_mobjects(apply_group)
  scene:play(m.FadeOut(area_words.rect), m.FadeOut(area_words), m.FadeOut(area_arrow), m.FadeOut(input_vect_label))
  scene:apply_matrix(matrix)
  scene:wait(2)
  scene:apply_inverse(matrix, { run_time = 0 })

  scene:play(m.LaggedStartMap(m.DrawBorderThenFill, blobs), m.Write(area_scale_words))
  scene:add_transformable_mobject(blobs)
  scene:add_foreground_mobject(area_scale_words)
  scene:apply_matrix(matrix)

  -- Ask about parallelogram
  section(st, 'ask', 'This parallelogram')
  local ip_copy = ip:copy()
  ip_copy:set_stroke(m.BLACK, 4)
  ip_copy:set_fill(m.BLACK, 0)
  local q_marks = m.Tex('???')
  q_marks:scale(1.5)
  local q_rect = m.BackgroundRectangle(q_marks)
  local q_group = m.VGroup(q_rect, q_marks)
  q_group:rotate(input_vect_mob:get_angle())
  q_group:move_to(ip)
  q_group:set_z_index(3)

  local column_mobs = m.VGroup()
  for i, dir in ipairs({ m.DOWN, m.LEFT }) do
    local entries = {}
    for r, e in ipairs(C.column(matrix_mobject, i).submobjects) do entries[r] = { e:copy() } end
    local column_mob = m.MobjectMatrix(entries)
    column_mob:scale(st.array_scale_factor)
    column_mob:next_to(basis_vectors[i]:get_end(), dir)
    column_mob:add_background_rectangle()
    column_mob:set_z_index(3)
    column_mobs:add(column_mob)
  end
  local column_mob = column_mobs[non_index]

  local transformed_label = m.VGroup(matrix_label:copy(), input_vect_label:copy())
  transformed_label:arrange(m.RIGHT, m.SMALL_BUFF)
  transformed_label:next_to(input_vect_mob:get_end(), m.UP)
  transformed_label:set_z_index(3)

  scene:play(
    m.ShowPassingFlash(ip_copy),
    m.FadeIn(q_rect),
    m.Write(q_marks),
    m.LaggedStartMap(m.FadeOut, blobs)
  )
  scene:forget(blobs)
  scene:play(
    m.FadeIn(column_mob.background_rectangle),
    m.ReplacementTransform(matrix_mobject.brackets:copy(), column_mob.brackets),
    m.ReplacementTransform(C.column(matrix_mobject, non_index):copy(), column_mob.elements)
  )
  scene:wait()
  scene:play(
    m.ReplacementTransform(matrix_label:copy(), transformed_label[1]),
    m.FadeIn(transformed_label[2])
  )
  scene:wait(2)

  -- Back to input state
  scene:remove(q_rect)
  scene:apply_inverse(matrix, { added_anims = {
    m.FadeOut(q_marks),
    m.FadeOut(transformed_label),
    m.FadeOut(column_mob),
    m.FadeIn(area_words.rect),
    m.FadeIn(area_words),
    m.FadeIn(area_arrow),
  } })
  scene:wait(2)

  -- Show how parallelogram scales by det(A)
  section(st, 'scales', 'Scaled by det(A)')
  local arrow_start = area_arrow:get_start()
  local c0 = ip:get_center()
  local f = scene:get_matrix_transformation(matrix)
  local c1 = f(c0)
  scene:apply_matrix(matrix, { added_anims = {
    m.UpdateFromAlphaFunc(area_arrow, function(a, alpha)
      local goal = c0 + (c1 - c0) * alpha + m.DL * m.SMALL_BUFF
      a:become(m.Arrow(arrow_start, goal, { buff = 0, color = m.WHITE, stroke_width = 2.5, tip_length = 0.2 }))
    end),
  } })

  -- det(A) joins the area words: Signed Area = det(A) coord.
  local n = #area_words.submobjects
  local coord = area_words[n]
  local det_A = m.Tex('\\det(A)')
  det_A:next_to(m.VGroup(area_words[n - 2], area_words[n - 1]), m.RIGHT, m.SMALL_BUFF, m.DOWN)
  det_A:set_z_index(3)
  coord:generate_target()
  coord.target:next_to(det_A, m.RIGHT, m.SMALL_BUFF)
  local left = area_words.rect:get_left()
  local width = m.VGroup(area_words, coord.target):get_width() + m.SMALL_BUFF
  scene:play(
    m.ApplyMethod(area_words.rect, function(r)
      r:stretch_to_fit_width(width)
      r:move_to(left, m.LEFT)
    end),
    m.TransformFromCopy(det_part, det_A),
    m.MoveToTarget(coord)
  )
  scene:wait(2)
  table.insert(area_words.submobjects, n, det_A)

  st.area_scale_words, st.apply_group = area_scale_words, apply_group
end

--- solve_for_coord: coord = area / det(A), and the area as the
--- determinant of A with one column swapped for the output.
function A.solve_for_coord(st)
  local scene, index, non_index = st.scene, st.index, st.non_index
  local apply_group = st.apply_group
  local area_words = st.area_words:copy()
  local signed, area, equals, det, coord = area_words[1], area_words[2], area_words[3], area_words[4], area_words[5]
  for _, part in ipairs(area_words.submobjects) do
    part:add_background_rectangle()
    part:generate_target()
  end
  local apply_word, matrix_mobject, matrix_brace, matrix_label = apply_group[1], apply_group[2], apply_group[3],
    apply_group[4]

  local h_line = m.Line(m.LEFT, m.RIGHT)
  h_line:set_width(det:get_width())
  local frac = m.VGroup(area.target, h_line, det.target)
  frac:arrange(m.DOWN)
  local coord_equation = m.VGroup(coord.target, equals.target, frac)
  equals.target:next_to(coord.target, m.RIGHT)
  frac:next_to(equals.target, m.RIGHT)
  frac:shift(m.UP * (equals.target:get_center()[2] - h_line:get_center()[2]))
  coord_equation:next_to(m.ORIGIN, m.DOWN, 1.2)
  coord_equation:to_edge(m.LEFT)

  local output_vect = C.mul(st.matrix, st.input_vect)
  local new_matrix = { { st.matrix[1][1], st.matrix[1][2] }, { st.matrix[2][1], st.matrix[2][2] } }
  new_matrix[1][index], new_matrix[2][index] = output_vect[1], output_vect[2]

  local frac_matrix_height = 1.5
  local matrix_mobject_copy = matrix_mobject:copy()
  matrix_mobject_copy:set_height(frac_matrix_height)
  local denom_det_text = m.get_det_text(matrix_mobject_copy)
  local top_matrix_mobject = m.IntegerMatrix(new_matrix)
  top_matrix_mobject:set_height(frac_matrix_height)
  top_matrix_mobject:set_column_colors(C.X_COLOR, C.Y_COLOR)
  C.column(top_matrix_mobject, index):set_color(m.MAROON_B)
  top_matrix_mobject:add_background_rectangle()
  local num_det_text = m.get_det_text(top_matrix_mobject)
  local rhs_h_line = m.Line(m.LEFT, m.RIGHT)
  rhs_h_line:set_width(m.VGroup(num_det_text, top_matrix_mobject):get_width())
  local rhs = m.VGroup(m.VGroup(num_det_text, top_matrix_mobject), rhs_h_line, m.VGroup(matrix_mobject_copy,
    denom_det_text))
  rhs:arrange(m.DOWN, m.SMALL_BUFF)
  local rhs_equals = m.Tex('=')
  rhs_equals:next_to(h_line, m.RIGHT)
  rhs:next_to(rhs_equals, m.RIGHT)
  rhs:shift(m.UP * (rhs_equals:get_center()[2] - rhs_h_line:get_center()[2]))

  local output_vect_label = m.IntegerMatrix(output_vect)
  output_vect_label.elements:set_color(C.INPUT_COLOR)
  output_vect_label:scale(st.array_scale_factor)
  output_vect_label:add_background_rectangle()
  A.set_input_vect_label_position(st.input_vect_mob, output_vect_label)

  matrix_mobject:generate_target()
  local system_input = m.Matrix({ 'x', 'y' })
  system_input:add_background_rectangle()
  local system_output = output_vect_label:copy()
  system_output:generate_target()
  local system_eq = m.Tex('=')
  for _, array in ipairs({ system_input, system_output.target }) do array:match_height(matrix_mobject.target) end
  local system = m.VGroup(matrix_mobject.target, system_input, system_eq, system_output.target)
  system:arrange(m.RIGHT, m.SMALL_BUFF)
  system:to_corner(m.UL)

  for _, mob in ipairs({ area_words, h_line, rhs_equals, rhs, output_vect_label, system_input, system_eq,
    system_output, system_output.target, matrix_mobject.target }) do
    mob:set_z_index(102)
  end
  for _, part in ipairs(area_words.submobjects) do part.target:set_z_index(102) end

  -- Rearrange
  scene:play(
    m.FadeOut(st.area_scale_words),
    m.ShowCreation(h_line),
    m.MoveToTarget(area), m.MoveToTarget(equals), m.MoveToTarget(det), m.MoveToTarget(coord),
    { run_time = 3 }
  )
  scene:wait()
  scene:play(
    m.ReplacementTransform(matrix_mobject:copy(), matrix_mobject_copy),
    m.Write(rhs_equals),
    m.Write(denom_det_text),
    m.ShowCreation(rhs_h_line)
  )
  scene:wait(2)

  -- Show output coord
  section(st, 'output', 'Where the input lands')
  scene:play(
    m.FadeIn(output_vect_label.background_rectangle),
    m.ReplacementTransform(st.input_vect_mob:copy(), output_vect_label.elements),
    m.Write(output_vect_label.brackets)
  )
  scene:wait()
  local delta = matrix_mobject.target:get_center() - matrix_mobject:get_center()
  scene:play(
    m.FadeOut(apply_word),
    m.MoveToTarget(matrix_mobject),
    matrix_brace:animate():shift(delta),
    matrix_label:animate():shift(delta)
  )
  local original = st.area_words
  local right = original.rect:get_right()
  local rest = m.VGroup(original[2], original[3], original[4], original[5])
  local width = rest:get_width() + m.SMALL_BUFF
  scene:play(
    m.FadeIn(system_input),
    m.FadeIn(system_eq),
    m.MoveToTarget(system_output),
    m.ApplyMethod(original.rect, function(r)
      r:stretch_to_fit_width(width)
      r:move_to(right, m.RIGHT)
    end),
    m.FadeOut(original[1])
  )
  scene:wait()
  local replaced_column = C.column(top_matrix_mobject, index)
  replaced_column:set_opacity(0)
  scene:play(
    m.ReplacementTransform(matrix_mobject_copy:copy(), top_matrix_mobject),
    m.ReplacementTransform(denom_det_text:copy(), num_det_text)
  )
  wiggle_vector(scene, scene.basis_vectors[non_index])
  scene:wait()
  wiggle_vector(scene, st.input_vect_mob)
  scene:remove(replaced_column)
  local shown_column = replaced_column:copy()
  shown_column:set_opacity(1)
  scene:play(m.Transform(output_vect_label.elements:copy(), shown_column, { remover = true }))
  replaced_column:set_opacity(1)
  scene:add(replaced_column)
  scene:wait()

  -- Circle equation
  local equation = m.VGroup(area, equals, det, coord, h_line, rhs_equals, rhs)
  local equation_rect = m.SurroundingRectangle(equation)
  equation_rect:set_stroke(m.YELLOW, 3)
  equation_rect:set_fill(m.BLACK, 0.9)
  equation_rect:set_z_index(101)
  scene:play(m.DrawBorderThenFill(equation_rect))
  scene:wait()
  st.equation, st.equation_rect = equation, equation_rect
end

--- The class up to the end of `show_coord_parallelogram`, played without
--- taking time.
function A.fast_forward(scene, index, sources)
  local st = A.new(scene, index, sources)
  scene:force_skipping()
  A.setup(st)
  A.show_coord_parallelogram(st)
  scene:revert_to_original_skipping_status()
  return st
end

return A
