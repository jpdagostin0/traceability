-- DefineDualTransform's methods. The video cuts away from this scene twice
-- (to the 3D parallelepiped and to the students), so its methods are
-- played by three parts that share the state kept here (`D.state`).
--
-- Adapted from 3Blue1Brown's "Cross products in the light of linear
-- transformations" (_2016/eola/chapter8p2.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local D = { state = {} }

local function entry_names(s)
  return { s .. '_1', s .. '_2', s .. '_3' }
end

--- add_title: "What a student might think", later "Not the real cross
--- product".
function D.add_title(scene)
  local S = D.state
  local title = m.TexText('What a student might think')
  local not_real = m.TexText('Not the real cross product')
  for _, mob in ipairs({ title, not_real }) do
    mob:set_width(m.FRAME_X_RADIUS - 1)
    mob:set_color(m.RED)
    mob:to_edge(m.UP)
  end
  title.not_real = not_real
  scene:add(title)
  S.title = title
end

--- show_triple_cross_product: u, v, w defined, then "u x v x w =" the
--- determinant of the matrix with them as columns.
function D.show_triple_cross_product(scene)
  local S = D.state
  local colors = { m.WHITE, m.ORANGE, C.W_COLOR }
  local letters = { 'u', 'v', 'w' }
  local tex_mobs, arrays = {}, {}
  local definitions, defs_equals = m.VGroup(), {}
  for n, s in ipairs(letters) do
    local tex_mob = m.Tex(C.vect_tex(s), { color = colors[n] })
    local array = C.column(entry_names(s), colors[n])
    local equals = m.Tex('=')
    local definition = m.VGroup(tex_mob, equals, array)
    definition:arrange(m.RIGHT, 0.2)
    definitions:add(definition)
    tex_mobs[n], arrays[n], defs_equals[n] = tex_mob, array, equals
  end
  definitions:arrange(m.RIGHT, m.LARGE_BUFF)
  definitions:shift(m.DOWN * 2)

  local matrix = m.Matrix({
    { 'u_1', 'v_1', 'w_1' }, { 'u_2', 'v_2', 'w_2' }, { 'u_3', 'v_3', 'w_3' },
  })
  matrix:set_column_colors(unpack(colors))
  local det_text = m.get_det_text(matrix)
  local targets = {}
  for n, s in ipairs(letters) do targets[n] = m.Tex(C.vect_tex(s), { color = colors[n] }) end
  local times1, times2, equals = m.Tex('\\times'), m.Tex('\\times'), m.Tex('=')
  local triple_cross = m.VGroup(targets[1], times1, targets[2], times2, targets[3], equals)
  triple_cross:arrange(m.RIGHT, 0.2)
  local det_group = m.VGroup(det_text, matrix)
  local final_mobs = m.VGroup(triple_cross, det_group)
  final_mobs:arrange(m.RIGHT, 0.3)
  local natural_height = matrix:get_height()
  final_mobs:set_width(m.FRAME_X_RADIUS - 1)
  final_mobs:next_to(S.title, m.DOWN, m.MED_LARGE_BUFF)
  definitions:set_width(m.FRAME_X_RADIUS - 1)

  scene:play(m.FadeIn(definitions, { run_time = 2, lag_ratio = 0.5 }))
  scene:wait(2)
  scene:play(
    m.TransformFromCopy(tex_mobs[1], targets[1]), m.TransformFromCopy(tex_mobs[2], targets[2]),
    m.TransformFromCopy(tex_mobs[3], targets[3]), m.Write(times1), m.Write(times2)
  )
  local anims = {}
  local mm = matrix:get_mob_matrix()
  for j, array in ipairs(arrays) do
    for i, e in ipairs(array:get_entries().submobjects) do
      anims[#anims + 1] = m.TransformFromCopy(e, mm[i][j])
    end
  end
  local bracket_copies = m.VGroup()
  for _, array in ipairs(arrays) do bracket_copies:add(array:get_brackets():copy()) end
  anims[#anims + 1] = m.ReplacementTransform(bracket_copies, matrix:get_brackets())
  anims[#anims + 1] = m.ReplacementTransform(
    m.VGroup(defs_equals[1]:copy(), defs_equals[2]:copy(), defs_equals[3]:copy()), equals)
  scene:play(unpack(anims))
  scene:play(m.Write(det_text))
  scene:wait(2)

  S.det_text, S.definitions, S.matrix, S.triple_cross = det_text, definitions, matrix, triple_cross
  -- How much the matrix was scaled: its entries' text size.
  S.entry_scale = natural_height > 0 and matrix:get_height() / natural_height or 1
  S.u_entries = { mm[1][1], mm[2][1], mm[3][1] }
  S.v_entries = { mm[1][2], mm[2][2], mm[3][2] }
  S.w_entries = { mm[1][3], mm[2][3], mm[3][3] }
  S.equals = equals
end

--- write_function, up to "not the real cross product" (the video cuts
--- to the student and back between the two halves).
function D.not_real(scene)
  local S = D.state
  scene:play(m.Transform(S.title, S.title.not_real))
  scene:wait()
end

--- write_function, the rest: u becomes the variable (x, y, z), and the
--- whole thing a function f of it.
function D.write_function(scene)
  local S = D.state
  local brace = m.Brace(m.VGroup(S.det_text, S.matrix), m.DOWN)
  local number_text = brace:get_text('Number')
  scene:play(m.FadeOut(S.definitions))
  scene:play(m.GrowFromCenter(brace), m.Write(number_text))
  scene:wait()

  scene:section('u as a variable', { source = 310 })
  local variables = {}
  for n, s in ipairs({ 'x', 'y', 'z' }) do
    local var = m.Tex(s)
    var:scale(S.entry_scale * 0.8)
    var:move_to(S.u_entries[n])
    variables[n] = var
  end
  local z_entry = S.u_entries[3]
  local brace_target = m.Brace(z_entry)
  brace_target:stretch_to_fit_width(0.5)
  local number_target = m.TexText('Variable')
  number_target:scale(0.8):next_to(brace_target, m.DOWN, m.SMALL_BUFF)
  local mm = S.matrix:get_mob_matrix()
  local vect_braces = m.VGroup()
  for n, s in ipairs({ 'v', 'w' }) do
    local b = m.Brace(mm[1][n + 1], m.UP)
    b:stretch_to_fit_width(0.5)
    local tex = m.Tex(C.vect_tex(s), { color = n == 1 and m.ORANGE or C.W_COLOR })
    tex:scale(0.8):next_to(b, m.UP, m.SMALL_BUFF)
    vect_braces:add(m.VGroup(b, tex))
  end
  local func_input = m.Matrix({ 'x', 'y', 'z' })
  func_input:set_height(S.matrix:get_height())
  local f_open = m.Tex('f\\big(')
  local f_close = m.Tex('\\big)')
  f_open:set_height(func_input:get_height() * 0.5)
  f_close:set_height(func_input:get_height() * 0.5)
  local func_parts = m.VGroup(f_open, func_input, f_close)
  func_parts:arrange(m.RIGHT, 0.08)
  func_parts:next_to(S.equals, m.LEFT)
  local func = m.VGroup(f_open, f_close)
  local func_tex = m.VGroup(func, func_input)

  scene:play(
    m.FadeOut(S.title), m.FadeOut(m.VGroup(S.triple_cross[1], S.triple_cross[2], S.triple_cross[3],
      S.triple_cross[4], S.triple_cross[5])),
    m.Transform(brace, brace_target), m.Transform(number_text, number_target)
  )
  local anims = {}
  for n, e in ipairs(S.u_entries) do anims[#anims + 1] = m.Transform(e, variables[n]) end
  scene:play(unpack(anims))
  scene:play(m.Write(vect_braces))
  scene:wait()
  scene:section('A function', { source = 322 })
  scene:play(m.Write(func_tex))
  scene:wait()

  S.func, S.func_input, S.func_tex = func, func_input, func_tex
  S.variables_text = m.VGroup(brace, number_text)
  S.vect_braces = vect_braces
end

--- introduce_dual_vector: the function is linear, so a 1x3 matrix, so a
--- dot product with a vector p.
function D.introduce_dual_vector(scene)
  local S = D.state
  local everything = m.VGroup(unpack(scene.mobjects))
  local colors = { m.X_COLOR, m.Y_COLOR, m.Z_COLOR }
  local function q_marks()
    local q = m.VGroup(m.TexText('?'), m.TexText('?'), m.TexText('?'))
    q:scale(1.5)
    q:set_color_by_gradient(unpack(colors))
    return q
  end
  local title = m.TexText('This function is linear')
  title:set_color(m.GREEN):to_edge(m.UP)

  scene:play(m.Write(title, { run_time = 2 }), m.ApplyMethod(everything, function(e) e:shift(m.DOWN) end))
  scene:wait()

  local func, func_input = S.func, S.func_input
  func_input:generate_target()
  func_input.target:scale(1.2)
  func_input.target:move_to(S.func_tex, m.RIGHT)
  local qm = q_marks()
  local matrix = m.Matrix({ { qm[1], qm[2], qm[3] } }, { element_to_mobject = function(v) return v end })
  matrix:set_height(func_input.target:get_height() / 2.2)
  matrix:next_to(func_input.target, m.LEFT)
  local qd = q_marks()
  local dual_vector = m.Matrix({ qd[1], qd[2], qd[3] }, { element_to_mobject = function(v) return v end })
  dual_vector:set_height(func_input.target:get_height())
  local cdot = m.Tex('\\cdot')
  local dual_dot = m.VGroup(dual_vector, cdot)
  dual_dot:arrange(m.RIGHT, 0.15)
  dual_dot:next_to(func_input.target, m.LEFT)
  local matrix_words = m.TexText('$1 \\times 3$ matrix encoding the \\\\ 3d-to-1d linear transformation')
  matrix_words:scale(0.8)
  matrix_words:next_to(matrix, m.DOWN, 1.5)
  matrix_words:shift_onto_screen()
  local matrix_arrow = m.Arrow(matrix_words:get_top(), matrix:get_bottom(), { color = m.WHITE })

  scene:section('A 1 by 3 matrix', { source = 395 })
  scene:play(m.Transform(func, matrix), m.MoveToTarget(func_input), m.FadeOut(S.variables_text))
  scene:wait()
  scene:play(m.Write(matrix_words), m.Create(matrix_arrow))
  scene:wait(2)
  scene:play(m.FadeOut(matrix_words), m.FadeOut(matrix_arrow))
  scene:section('Turn it on its side', { source = 413 })
  scene:play(m.Transform(func, dual_vector), m.Write(cdot))
  scene:wait()

  scene:section('The vector p', { source = 427 })
  local p_array = C.column({ 'p_1', 'p_2', 'p_3' }, m.RED)
  p_array:set_height(dual_vector:get_height())
  p_array:move_to(dual_vector, m.RIGHT)
  local p_brace = m.Brace(p_array, m.UP)
  local p_tex = m.Tex(C.vect_tex('p'), { color = C.P_COLOR })
  p_tex:next_to(p_brace, m.UP, m.SMALL_BUFF)
  scene:play(m.GrowFromCenter(p_brace), m.Write(p_tex))
  scene:play(m.Transform(func, p_array, { run_time = 2, lag_ratio = 0.5 }))
  scene:remove(func)
  scene:add(p_array)
  scene:wait()
  scene:play(m.FadeOut(title))
  scene:wait()

  S.p_array, S.input_array, S.cdot = p_array, func_input, cdot
  S.p_brace, S.p_tex = p_brace, p_tex
end

--- expand_dot_product: p . (x, y, z) written out, and the determinant
--- organised as some constant times x, y and z.
function D.expand_dot_product(scene)
  local S = D.state
  local everything = m.VGroup(unpack(scene.mobjects))
  scene:play(m.ApplyMethod(everything, function(e) e:to_edge(m.UP) end))
  local to_fade = m.VGroup()

  local p_entries = S.p_array:get_entries().submobjects
  local input_entries = S.input_array:get_entries().submobjects
  local dot_components = m.VGroup()
  local pieces = {}
  for n = 1, 3 do
    local p_t = m.Tex('p_' .. n, { color = m.RED })
    local x_t = m.Tex(({ 'x', 'y', 'z' })[n])
    local p_sym = m.Tex('\\cdot')
    local x_sym = m.Tex(n == 3 and '=' or '+')
    local component = m.VGroup(p_t, p_sym, x_t, x_sym)
    component:arrange(m.RIGHT, 0.12)
    dot_components:add(component)
    pieces[n] = { p_t = p_t, x_t = x_t, syms = m.VGroup(p_sym, x_sym) }
  end
  dot_components:arrange(m.RIGHT, 0.15)
  dot_components:set_height(0.45)
  dot_components:move_to(m.vec(-6.6 + dot_components:get_width() / 2, -0.9, 0))
  local dot_arrow = m.Arrow(S.p_array:get_corner(m.DR), dot_components:get_top(), { color = m.WHITE })
  to_fade:add(dot_arrow)
  scene:play(m.Create(dot_arrow))
  local new_ps = m.VGroup()
  for n = 1, 3 do
    local pc = pieces[n]
    scene:play(
      m.TransformFromCopy(p_entries[n], pc.p_t), m.TransformFromCopy(input_entries[n], pc.x_t),
      m.Write(pc.syms)
    )
    new_ps:add(pc.p_t)
    to_fade:add(pc.x_t, pc.syms)
    scene:wait()
  end

  scene:section('Organising the determinant', { source = 467 })
  local x, y, z = unpack(S.u_entries)
  local v1, v2, v3 = unpack(S.v_entries)
  local w1, w2, w3 = unpack(S.w_entries)
  local quints = { { x, v2, w3, v3, w2 }, { y, v3, w1, v1, w3 }, { z, v1, w2, v2, w1 } }
  local cross_components = m.VGroup()
  local rows = {}
  for n, quint in ipairs(quints) do
    local sym_strings = { '(', '\\cdot', '-', '\\cdot', n < 3 and ')+' or ')' }
    local copies, syms, items = {}, {}, {}
    for q, mob in ipairs(quint) do
      copies[q] = mob:copy()
      syms[q] = m.Tex(sym_strings[q])
      items[#items + 1] = copies[q]
      items[#items + 1] = syms[q]
    end
    local targets = {}
    for q, c in ipairs(copies) do targets[q] = c:copy() end
    local layout = {}
    for q = 1, 5 do layout[#layout + 1] = targets[q]; layout[#layout + 1] = syms[q] end
    local component = m.VGroup(unpack(layout))
    component:arrange(m.RIGHT, 0.1)
    cross_components:add(component)
    rows[n] = { copies = copies, targets = targets, syms = syms }
    to_fade:add(syms[1], syms[5], targets[1])
  end
  cross_components:arrange(m.DOWN, m.MED_SMALL_BUFF)
  for _, c in ipairs(cross_components.submobjects) do c:set_x(cross_components:get_left()[1] + c:get_width() / 2) end
  cross_components:set_height(math.min(cross_components:get_height(), 2.6))
  local room = 6.6 - dot_components:get_right()[1] - 0.3
  if cross_components:get_width() > room then cross_components:set_width(room) end
  cross_components:next_to(dot_components, m.RIGHT, 0.25)
  cross_components:align_to(dot_components, m.UP)

  for _, row in ipairs(rows) do
    local yellow = {}
    for q, c in ipairs(row.copies) do
      scene:add(c)
      yellow[q] = m.ApplyMethod(c, function(mob) mob:set_color(m.YELLOW) end)
    end
    scene:play(unpack(yellow))
    scene:wait(0.5)
    local anims = {}
    for q, c in ipairs(row.copies) do
      -- MoveToTarget to the copy made before the yellow flash: the entries
      -- land in their own colours again (as in the video).
      anims[#anims + 1] = m.ReplacementTransform(c, row.targets[q])
      anims[#anims + 1] = m.Write(row.syms[q])
    end
    scene:play(unpack(anims))
    scene:wait()
  end
  local ps_target = new_ps:copy()
  ps_target:arrange(m.DOWN, m.MED_SMALL_BUFF + m.SMALL_BUFF)
  ps_target:set_height(cross_components:get_height() * 0.8)
  ps_target:next_to(cross_components, m.LEFT, 0.9)
  scene:play(m.Transform(new_ps, ps_target), m.FadeOut(to_fade))
  local eqs = m.VGroup()
  for _, p in ipairs(new_ps.submobjects) do
    local eq = m.Tex('=')
    eq:next_to(p, m.RIGHT, 2 * m.SMALL_BUFF)
    eqs:add(eq)
  end
  scene:play(m.Write(eqs))
  scene:wait(2)

  -- The i-hat, j-hat, k-hat trick collects the same coefficients
  -- (narrated over this shot in the video).
  scene:section('Plugging in i-hat, j-hat, k-hat', { source = 498 })
  local hats = {}
  for n, s in ipairs({ '\\hat{\\imath}', '\\hat{\\jmath}', '\\hat{k}' }) do
    local hat = m.Tex(s, { color = ({ m.X_COLOR, m.Y_COLOR, m.Z_COLOR })[n] })
    hat:scale(S.entry_scale * 0.8)
    hat:move_to(S.u_entries[n])
    hats[n] = hat
  end
  local saved = {}
  for n, e in ipairs(S.u_entries) do saved[n] = e:copy() end
  scene:wait(3)
  local to_hats, to_xyz = {}, {}
  for n, e in ipairs(S.u_entries) do
    to_hats[n] = m.Transform(e, hats[n])
    to_xyz[n] = m.Transform(e, saved[n])
  end
  scene:play(unpack(to_hats))
  scene:wait(6)
  scene:section('Coordinates of a vector', { source = 520 })
  scene:wait(4)
  scene:play(unpack(to_xyz))
  scene:wait(2)

  local keep = everything:copy()
  local others = m.VGroup(unpack(scene.mobjects))
  scene:add(keep)
  scene:play(m.FadeOut(others))
  scene:clear()
  scene:add(keep)
  S.everything = keep
end

--- ask_question: what vector p has the property that p . (x, y, z) is
--- this determinant?
function D.ask_question(scene)
  local S = D.state
  local everything = S.everything
  local p_tex = '$' .. C.vect_tex('p') .. '$'
  local question = m.TexText('What vector', p_tex, 'has \\\\ the property that', { arg_separator = ' ' })
  question:to_edge(m.UP)
  question:set_color(m.YELLOW)
  question[2]:set_color(C.P_COLOR)
  everything:generate_target()
  everything.target:next_to(question, m.DOWN, m.MED_LARGE_BUFF)
  scene:play(m.MoveToTarget(everything), m.Write(question))
  scene:wait()
end

return D
