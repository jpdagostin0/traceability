-- Shared steps of the chapter's scenes: 2x2 matrix arithmetic, the
-- ExampleTranformationScene setup (the matrix with columns (3, 0) and
-- (1, 2) in the corner), RevisitExampleTransformation's methods (also used
-- by ShearExample), the teacher-and-students staging and rows of separate
-- Tex terms that braces and moves can address one by one.
--
-- Adapted from 3Blue1Brown's "Eigenvectors and eigenvalues"
-- (_2016/eola/chapter10.py of github.com/3b1b/videos). CC BY-NC-SA 4.0,
-- see demos/LICENSE.
local m = require 'manim'

local C = {}

C.LAMBDA = m.MAROON_B
C.V = '\\vec{\\textbf{v}}'
C.SEP = { arg_separator = ' ' }

function C.transpose(a) return { { a[1][1], a[2][1] }, { a[1][2], a[2][2] } } end

function C.matmul(a, b)
  return {
    { a[1][1] * b[1][1] + a[1][2] * b[2][1], a[1][1] * b[1][2] + a[1][2] * b[2][2] },
    { a[2][1] * b[1][1] + a[2][2] * b[2][1], a[2][1] * b[1][2] + a[2][2] * b[2][2] },
  }
end

function C.inverse(a)
  local d = a[1][1] * a[2][2] - a[1][2] * a[2][1]
  return { { a[2][2] / d, -a[1][2] / d }, { -a[2][1] / d, a[1][1] / d } }
end

--- `t - l I` for a 2x2 matrix.
function C.minus_lambda(t, l) return { { t[1][1] - l, t[1][2] }, { t[2][1], t[2][2] - l } } end

--- A TexText with manim 2016's space-joined parts.
function C.text(...)
  local args = { ... }
  args[#args + 1] = { arg_separator = ' ' }
  return m.TexText(unpack(args))
end

--- A mobject with a backing (coloured first: a backing takes set_color).
function C.boxed(mob, color)
  if color then mob:set_color(color) end
  mob:add_background_rectangle()
  return mob
end

--- A Tex in parts, one per term (so braces, moves and colours address the
--- term itself), `colors` by index.
function C.row(terms, opts)
  opts = opts or {}
  -- One Tex in parts (manim's OldTex(*terms)): TeX's own spacing and baseline.
  local g = m.Tex(unpack(terms))
  for i = 1, #terms do
    if opts.colors and opts.colors[i] then g[i]:set_color(opts.colors[i]) end
  end
  if opts.scale then g:scale(opts.scale) end
  return g
end

--- The Matrix mobject of a transposed matrix (rows are where i-hat and
--- j-hat land), columns in the basis colours, a backing as `rect`.
function C.matrix_of(t_matrix, opts)
  opts = opts or {}
  local mx = m.Matrix(C.transpose(t_matrix))
  if opts.colors ~= false then mx:set_column_colors(m.X_COLOR, m.Y_COLOR) end
  mx.rect = m.BackgroundRectangle(mx)
  mx:add_to_back(mx.rect)
  return mx
end

--- A column of coordinates with a backing as `rect`.
function C.coords(list, color, scale)
  local c = m.Matrix(list)
  if color then c:set_color(color) end
  if scale then c:scale(scale) end
  c.rect = m.BackgroundRectangle(c)
  c:add_to_back(c.rect)
  return c
end

--- ExampleTranformationScene.setup: an LTS with `t_matrix` ({{3, 0}, {1, 2}})
--- and its matrix next to the top centre, in the foreground (`scene.matrix`).
function C.example_scene(scene, cfg)
  cfg = cfg or {}
  cfg.t_matrix = cfg.t_matrix or { { 3, 0 }, { 1, 2 } }
  scene:setup_linear_transformation(cfg)
  local matrix = C.matrix_of(scene.t_matrix)
  matrix:next_to(m.ORIGIN, m.LEFT, m.MED_SMALL_BUFF)
  matrix:to_edge(m.UP)
  scene:add_foreground_mobject(matrix)
  scene.matrix = matrix
  return scene
end

--- ExampleTranformationScene.remove_matrix.
function C.remove_matrix(scene)
  scene:remove(scene.matrix)
  for i, mob in ipairs(scene.foreground_mobjects) do
    if mob == scene.matrix then table.remove(scene.foreground_mobjects, i) break end
  end
end

--- The entries of column `j` of a Matrix mobject.
function C.column(mx, j)
  local g = m.VGroup()
  for _, row in ipairs(mx:get_mob_matrix()) do g:add(row[j]) end
  return g
end

--- The pieces of `coords` (backing, brackets, entries) fly into column `j`
--- of `matrix`; `with_frame` false fades the backing and brackets instead.
--- Returns the animations and the flying copies (to remove afterwards).
function C.coords_into_column(coords, matrix, j, with_frame)
  local rect, brackets, entries = coords.rect:copy(), coords:get_brackets():copy(), coords:get_entries():copy()
  local anims = { m.Transform(entries, C.column(matrix, j):copy()) }
  if with_frame ~= false then
    anims[#anims + 1] = m.Transform(rect, matrix.rect:copy())
    anims[#anims + 1] = m.Transform(brackets, matrix:get_brackets():copy())
  else
    anims[#anims + 1] = m.FadeOut(rect)
    anims[#anims + 1] = m.FadeOut(brackets)
  end
  return anims, { rect, brackets, entries }
end

--- RevisitExampleTransformation.introduce_matrix: the matrix's columns are
--- read off where i-hat and j-hat land.
function C.introduce_matrix(scene)
  scene.matrix:shift(m.LEFT * 2)
  for _, mob in ipairs({ scene.plane, scene.i_hat, scene.j_hat }) do mob:save_state() end
  C.remove_matrix(scene)
  local t = scene.t_matrix
  local i_coords = C.coords(t[1], m.X_COLOR, 0.8)
  local j_coords = C.coords(t[2], m.Y_COLOR, 0.8)
  scene:apply_transposed_matrix(t)
  i_coords:next_to(scene.i_hat:get_end(), m.DR)
  j_coords:next_to(scene.j_hat:get_end(), m.RIGHT)
  scene:play(m.Write(i_coords), m.Write(j_coords))
  scene:wait()
  local anims1, fly1 = C.coords_into_column(i_coords, scene.matrix, 1)
  scene:remove(i_coords)
  scene:play(unpack(anims1))
  local anims2, fly2 = C.coords_into_column(j_coords, scene.matrix, 2, false)
  scene:remove(j_coords)
  scene:play(unpack(anims2))
  scene:wait()
  scene:remove(unpack(fly1))
  scene:remove(unpack(fly2))
  scene:add_foreground_mobject(scene.matrix)
end

--- RevisitExampleTransformation.get_lambda_to_diag_movements: `lamb` and a
--- copy fly into the diagonal as "- lambda", the brackets widen. Returns the
--- animations; `scene.diag_entries` are the new {entry, minus, lambda}.
function C.lambda_to_diag(scene, lamb)
  local mx = scene.matrix
  local mm = mx:get_mob_matrix()
  local diag = {}
  local anims = {}
  local lamb_copy = lamb:copy()
  local new_entries = m.VGroup()
  for i, l in ipairs({ lamb, lamb_copy }) do
    local entry = mm[i][i]
    -- Drawn with the foreground matrix (its backing would hide them).
    local minus = m.Tex('-'):set_z_index(100)
    local target_l = l:copy():set_z_index(100)
    local group = m.VGroup(entry:copy(), minus, target_l):arrange(m.RIGHT, 0.1)
    group:move_to(entry)
    -- The second column moves right to make room for the first's lambda.
    if i == 2 then group:shift(m.RIGHT * 0.5) end
    if i == 1 then group:shift(m.LEFT * 0.4) end
    new_entries:add(group)
    anims[#anims + 1] = m.Transform(entry, group[1])
    anims[#anims + 1] = m.Write(minus)
    anims[#anims + 1] = m.Transform(l, target_l)
    diag[i] = m.VGroup(entry, minus, l)
  end
  -- The off-diagonal entries follow their column.
  anims[#anims + 1] = mm[1][2]:animate():shift(m.RIGHT * 0.5)
  anims[#anims + 1] = mm[2][1]:animate():shift(m.LEFT * 0.4)
  local lb, rb = mx:get_brackets()[1], mx:get_brackets()[2]
  local all = m.VGroup(new_entries, mm[1][2]:copy():shift(m.RIGHT * 0.5), mm[2][1]:copy():shift(m.LEFT * 0.4))
  local lo, hi = all:get_bounds()
  anims[#anims + 1] = lb:animate():shift(m.RIGHT * (lo[1] - m.MED_SMALL_BUFF - lb:get_right()[1] + 0.15))
  anims[#anims + 1] = rb:animate():shift(m.RIGHT * (hi[1] + m.MED_SMALL_BUFF - rb:get_left()[1] - 0.15))
  local rect_target = m.BackgroundRectangle(m.VGroup(all, lb:copy():shift(m.RIGHT * (lo[1] - m.MED_SMALL_BUFF - lb:get_right()[1])),
    rb:copy():shift(m.RIGHT * (hi[1] + m.MED_SMALL_BUFF - rb:get_left()[1]))))
  anims[#anims + 1] = m.Transform(mx.rect, rect_target)
  scene.diag_entries = diag
  return anims, { lamb, lamb_copy }
end

--- RevisitExampleTransformation.show_determinant (and ShearExample's, with
--- `opts.shear`): det(A - lambda I) = (a - lambda)(d - lambda) - b c, the
--- off-diagonal product vanishes, a quadratic in lambda, its roots
--- `opts.roots` (TeX).
function C.show_determinant(scene, opts)
  local mx = scene.matrix
  local det_text = m.get_det_text(mx)
  local equals = m.Tex('='):next_to(det_text, m.RIGHT)
  local function diag_tex(i)
    local e = scene.diag_entries[i]
    return m.VGroup(e[1]:copy(), e[2]:copy(), e[3]:copy())
  end
  local a_l, d_l = diag_tex(1), diag_tex(2)
  local mm = mx:get_mob_matrix()
  local b, c = mm[1][2]:copy(), mm[2][1]:copy()
  local lp1, rp1, lp2, rp2 = m.Tex('('), m.Tex(')'), m.Tex('('), m.Tex(')')
  local minus, cdot = m.Tex('-'), m.Tex('\\cdot')
  local a_t, d_t, b_t, c_t = a_l:copy(), d_l:copy(), b:copy(), c:copy()
  local line = m.VGroup(lp1, a_t, rp1, lp2, d_t, rp2, minus, b_t, cdot, c_t)
  line:arrange(m.RIGHT, 0.1)
  line:next_to(equals, m.RIGHT)
  -- The reader's frame is no wider than manim's: keep the line inside it.
  local room = m.FRAME_X_RADIUS - 0.3 - line:get_left()[1]
  if line:get_width() > room then line:scale(room / line:get_width(), { about_edge = m.LEFT }) end
  local parens = m.VGroup(lp1, rp1, lp2, rp2)
  local parens_back = m.BackgroundRectangle(m.VGroup(lp1, rp2))
  local new_rect = m.BackgroundRectangle(m.VGroup(minus, c_t))

  local brace = m.Brace(new_rect, m.DOWN)
  local brace_text = C.boxed(brace:get_text('Equals 0, so ignore'))
  brace_text:shift_onto_screen()
  local brace2 = m.Brace(m.VGroup(lp1, rp2), m.DOWN)
  local brace_text2 = C.boxed(brace2:get_text('Quadratic polynomial in $\\lambda$'))
  brace_text2:shift_onto_screen()
  local equals_0 = C.boxed(m.Tex('=0'):next_to(rp2, m.RIGHT))
  local final_brace = m.Brace(m.VGroup(lp1, equals_0), m.DOWN)
  local final_text = C.boxed(C.row(opts.roots, { colors = opts.root_colors, buff = 0.08 }):next_to(final_brace, m.DOWN))

  scene:play(m.Write(det_text), m.Write(equals))
  scene:wait()
  scene:play(m.FadeIn(parens_back), m.Write(parens), m.Transform(a_l, a_t), m.Transform(d_l, d_t), { run_time = 2 })
  scene:wait()
  scene:play(m.FadeIn(new_rect), m.Transform(b, b_t), m.Transform(c, c_t), m.Write(minus), m.Write(cdot),
    { run_time = 2 })
  scene:play(m.GrowFromCenter(brace), m.Write(brace_text))
  scene:wait()
  if opts.shear then
    scene:play(m.FadeOut(b), m.FadeOut(c), m.FadeOut(minus), m.FadeOut(cdot), m.FadeOut(new_rect),
      m.FadeOut(brace), m.FadeOut(brace_text))
    scene:wait()
    scene:play(m.Write(equals_0))
    scene:wait()
    scene:play(m.FadeIn(final_brace), m.FadeIn(final_text))
    scene:wait()
    return
  end
  -- The video lingers on each step (paced to its narration).
  scene:wait(4)
  scene:play(m.Transform(brace, brace2), m.Transform(brace_text, brace_text2),
    m.FadeOut(b), m.FadeOut(c), m.FadeOut(minus), m.FadeOut(cdot), m.FadeOut(new_rect))
  scene:wait(3)
  scene:play(m.Write(equals_0))
  scene:wait(3)
  scene:play(m.Transform(brace, final_brace), m.Transform(brace_text, final_text))
  scene:wait(4)
  local lambda_equals_two = C.boxed(C.row({ '\\lambda', '=2' }, { colors = { C.LAMBDA }, buff = 0.08 }))
  lambda_equals_two:move_to(final_text)
  local target = lambda_equals_two:copy():scale(1.3):next_to(mx, m.DOWN)
  local faders = { det_text, equals, parens, parens_back, a_l, d_l, brace, brace_text, equals_0 }
  for _, f in ipairs(opts.to_fade or {}) do faders[#faders + 1] = f end
  local anims = {}
  for _, f in ipairs(faders) do anims[#anims + 1] = m.FadeOut(f) end
  anims[#anims + 1] = m.Transform(lambda_equals_two, target)
  scene:add(lambda_equals_two)
  scene:play(unpack(anims))
  scene:add_foreground_mobject(lambda_equals_two)
  scene.lambda_equals_two = lambda_equals_two
  scene:wait()
end

--- A teacher-and-students staging on a cleared scene.
function C.staging(scene)
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  return staging
end

--- manim's random_blink(n): a blink and a second's wait, n times.
function C.random_blink(scene, staging, n)
  local creatures = { staging:get_teacher() }
  for _, s in ipairs(staging:get_students()) do creatures[#creatures + 1] = s end
  for k = 1, n or 1 do
    staging:blink(creatures[(k * 3) % #creatures + 1])
    scene:wait()
  end
end

--- A vector along `dir`, `x` times, for the eigenvector fans.
function C.fan(scene, dir, xs, from, to)
  local list = {}
  for _, x in ipairs(xs) do
    for _, u in ipairs({ -1, 1 }) do
      list[#list + 1] = scene:add_vector({ u * x * dir[1], u * x * dir[2] }, { animate = false })
    end
  end
  local g = m.VGroup(unpack(list))
  g:set_color_by_gradient(from, to)
  return g
end

--- The numbers from `a` down to `b` by `step`.
function C.range(a, b, step)
  local r = {}
  local x = a
  while (step < 0 and x >= b - 1e-9) or (step > 0 and x <= b + 1e-9) do
    r[#r + 1] = x
    x = x + step
  end
  return r
end

--- A long line along the span of `v` (`k` times on both sides).
function C.span_line(v, k, color)
  local e = m.vec(v[1], v[2], 0)
  return m.Line(e * -k, e * k, { color = color or m.MAROON_B })
end

--- Plays `old` (a row of terms) turning into `new`: `map[i] = j` moves old
--- term i onto new term j, other old terms fade, other new terms are
--- written. `opts.added_anims`, `opts.path_arc`, `opts.run_time`. The new
--- row is on screen afterwards, the old one gone.
function C.morph(scene, old, new, map, opts)
  opts = opts or {}
  local anims, used, movers = {}, {}, {}
  local each = { path_arc = opts.path_arc }
  for i, term in ipairs(old.submobjects) do
    local j = map[i]
    if j then
      used[j] = true
      anims[#anims + 1] = m.Transform(term, new[j]:copy(), each)
      movers[#movers + 1] = term
    else
      anims[#anims + 1] = m.FadeOut(term)
    end
  end
  for j, term in ipairs(new.submobjects) do
    if not used[j] then anims[#anims + 1] = m.Write(term) end
  end
  for _, a in ipairs(opts.added_anims or {}) do anims[#anims + 1] = a end
  anims[#anims + 1] = { run_time = opts.run_time }
  scene:play(unpack(anims))
  scene:remove(old, unpack(movers))
  scene:add(new)
  return new
end

--- Rotate90Degrees.setup: an LTS with the quarter turn and its matrix; with
--- `coords`, a vector there and its span drawn in.
function C.rotate_90_setup(scene, coords)
  local t = { { 0, 1 }, { -1, 0 } }
  scene:setup_linear_transformation({ t_matrix = t })
  -- Wide columns: SolveRotationEigenvalues writes -lambda into them.
  local matrix = m.Matrix(C.transpose(t), { h_buff = 1.6 })
  matrix:set_column_colors(m.X_COLOR, m.Y_COLOR)
  matrix.rect = m.BackgroundRectangle(matrix)
  matrix:add_to_back(matrix.rect)
  matrix:next_to(m.ORIGIN, m.LEFT)
  matrix:to_edge(m.UP)
  scene:add_foreground_mobject(matrix)
  scene.matrix = matrix
  if coords then
    local v = scene:add_vector(coords, { animate = false })
    local line = C.span_line(coords, 4)
    scene:play(m.Create(line))
    scene:add_foreground_mobject(line)
  end
end

--- RepeatedMultilpicationOfMatrices: `matrix` applied 100 times to (x, y);
--- a diagonal one collapses to its entries to the 100th, otherwise Randolph
--- gets angry.
function C.repeated_multiplication(scene, matrix, diagonal)
  scene:clear()
  local vector = m.Matrix({ 'x', 'y' })
  vector:set_color(m.YELLOW)
  local function mat()
    local mx = m.Matrix(matrix)
    mx:set_column_colors(m.X_COLOR, m.Y_COLOR)
    return mx
  end
  local matrices = m.VGroup(mat(), m.Tex('\\dots\\dots'), mat(), mat(), mat())
  local group = m.VGroup(matrices, vector)
  matrices:arrange(m.RIGHT, 0.25)
  group:arrange(m.RIGHT, 0.25)
  group:center()
  local brace = m.Brace(matrices, m.DOWN)
  local brace_text = brace:get_text('100 times')
  scene:add(vector)
  for k = 5, 1, -1 do scene:play(m.FadeIn(matrices[k])) end
  scene:wait()
  scene:play(m.GrowFromCenter(brace), m.Write(brace_text))
  scene:wait()
  if diagonal then
    local power = m.Matrix({ { matrix[1][1] .. '^{100}', '0' }, { '0', matrix[2][2] .. '^{100}' } }, { h_buff = 1.6 })
    power:set_column_colors(m.X_COLOR, m.Y_COLOR)
    power:next_to(vector, m.LEFT)
    local fades = { m.FadeOut(brace), m.FadeOut(brace_text) }
    for k = 1, 4 do fades[#fades + 1] = m.FadeOut(matrices[k]) end
    fades[#fades + 1] = m.Transform(matrices[5], power)
    fades[#fades + 1] = { run_time = 2 }
    scene:play(unpack(fades))
    scene:wait()
  else
    local randy = m.Randolph({ height = 2.2 }):to_corner(m.DL, 0.4)
    scene:play(m.FadeIn(randy))
    randy:change_mode('angry')
    scene:play(m.ApplyMethod(randy.pupils, function(p) p:shift(m.UP * 0.05) end))
    scene:play(m.Blink(randy))
    scene:wait()
    scene:play(m.Blink(randy))
    scene:wait()
  end
end

--- NonZeroSolutionsVisually: A - I squishes the plane onto a line, sending
--- (2, -1) to zero. The video shows it twice: after "We need det = 0" with the
--- equation at the top (`opts.top`), and as a short flashback during TweakLambda
--- without the Squishification line (`opts.det = false`).
function C.nonzero_solutions(scene, opts)
  opts = opts or {}
  local t = { { 1, 1 }, { 2, 2 } }
  scene:setup_linear_transformation({ t_matrix = t })
  local equation = C.boxed(C.row({ '(A-', '\\lambda', 'I)', C.V, '= \\vec{\\textbf{0}}' },
    { colors = { nil, C.LAMBDA, nil, m.YELLOW } }))
  if opts.top then
    equation:to_edge(m.UP, m.SMALL_BUFF)
  else
    equation:next_to(m.ORIGIN, m.DOWN, m.MED_SMALL_BUFF)
    equation:to_edge(m.LEFT)
  end
  local det_equation = C.boxed(C.row({ '\\text{Squishification} \\Rightarrow', '\\det', '(A-', '\\lambda', 'I', ')', '=0' },
    { colors = { nil, nil, nil, C.LAMBDA } }))
  det_equation:next_to(equation, m.DOWN, m.MED_SMALL_BUFF)
  det_equation:to_edge(m.LEFT)
  scene:add_foreground_mobject(equation)
  scene:add_vector({ 2, -1 })
  scene:wait(opts.lead or 1)
  scene:apply_transposed_matrix(t)
  scene:wait()
  if opts.det ~= false then
    scene:play(m.Write(det_equation))
    scene:add_foreground_mobject(det_equation)
    scene:wait()
  end
end

return C
