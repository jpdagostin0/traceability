-- SystemOfEquations: linear equations, organised and packaged as A x = v.
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (_2016/eola/chapter6.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local function get_equations(scene)
  local coefficients = { { 2, 5, 3 }, { 4, 0, 8 }, { 1, 3, 0 } }
  local rhs = { -3, 0, 2 }
  local names, colors = { 'x', 'y', 'z' }, { C.X, C.Y, C.Z }
  local equations = m.VGroup()
  for i, row in ipairs(coefficients) do
    -- coefficient, variable, sign; the last sign is '='.
    local eq = m.VGroup()
    for j = 1, 3 do
      eq:add(m.Tex(tostring(row[j])))
      eq:add(m.Tex(names[j]):set_color(colors[j]))
      eq:add(m.Tex(j < 3 and '+' or '='))
    end
    eq:arrange(m.RIGHT, 0.1, { aligned_edge = m.DOWN })
    eq[5]:shift(m.DOWN * 0.1)
    for _, k in ipairs({ 3, 6, 9 }) do eq[k]:shift(m.UP * 0.08) end
    eq[9]:next_to(eq[8], m.RIGHT)
    equations:add(eq)
  end
  equations:arrange(m.DOWN, nil, { aligned_edge = m.RIGHT })
  for i, eq in ipairs(equations.submobjects) do
    local r = m.Tex(tostring(rhs[i]))
    r:next_to(eq, m.RIGHT)
    eq:add(r)
  end
  equations:center()
  scene:play(m.Write(equations))
  scene:add(equations)
  return equations
end

local function show_nonlinearity_examples(scene)
  local squared = m.Tex('x^', '2')
  squared[1]:set_color(C.X)
  local sine = m.Tex('\\sin(', 'x', ')')
  sine[2]:set_color(C.X)
  local product = m.Tex('x', 'y')
  product[1]:set_color(C.X)
  product[2]:set_color(C.Y)

  local words = m.TexText('Not allowed!')
  words:set_color(m.RED)
  words:to_corner(m.UL, 1)
  local arrow = m.Vector(m.RIGHT, { color = m.RED })
  arrow:next_to(words, m.RIGHT)
  for _, mob in ipairs({ squared, sine, product }) do
    mob:scale(1.7)
    mob:next_to(arrow:get_end(), m.RIGHT, 0.5)
  end
  local function draw_circle_slash(mob)
    local circle = m.Circle({ color = m.RED })
    local line = m.Line(m.LEFT, m.RIGHT, { color = m.RED }):rotate(math.pi / 4)
    local circle_slash = m.VGroup(circle, line)
    circle_slash:replace(mob)
    circle_slash:scale(1.4)
    scene:play(m.ShowCreation(circle_slash), { run_time = 0.5 })
    scene:wait(0.5)
    scene:play(m.FadeOut(circle_slash), { run_time = 0.5 })
  end
  scene:play(m.Write(squared), m.Write(words, { run_time = 1 }), m.ShowCreation(arrow))
  draw_circle_slash(squared)
  for _, mob in ipairs({ sine, product }) do
    scene:play(m.Transform(squared, mob))
    draw_circle_slash(mob)
  end
  scene:play(m.FadeOut(words), m.FadeOut(arrow), m.FadeOut(squared))
  scene:wait()
end

local function show_linearity_rules(scene, equations)
  local top = equations[1]
  local other = m.VGroup(equations[2], equations[3])
  other:save_state()
  local scaled_vars = m.VGroup()
  for i = 0, 2 do scaled_vars:add(m.VGroup(top[3 * i + 1], top[3 * i + 2])) end
  scaled_vars:save_state()
  local isolated = scaled_vars:copy()
  isolated:scale(1.5)
  isolated:next_to(top, m.UP)
  local scalars = m.VGroup(top[1], top[4], top[7])
  local plusses = { top[3], top[6] }

  scene:play(m.ApplyMethod(other, function(o) o:fade(0.7) end))
  scene:play(m.Transform(scaled_vars, isolated))
  scene:play(m.ApplyMethod(scalars, function(s) s:set_color(m.YELLOW) end, { lag_ratio = 0.5 }))
  local pulses = {}
  for _, s in ipairs(scalars.submobjects) do
    pulses[#pulses + 1] = m.ApplyMethod(s, function(c) c:scale(1.2) end, { rate_func = m.there_and_back })
  end
  scene:play(unpack(pulses))
  scene:wait()
  scene:play(m.Restore(scaled_vars))
  pulses = {}
  for _, p in ipairs(plusses) do
    pulses[#pulses + 1] = m.ApplyMethod(p, function(c) c:scale(1.5) end, { rate_func = m.there_and_back })
  end
  scene:play(unpack(pulses))
  scene:wait()
  scene:section('Not allowed', { source = 97 })
  show_nonlinearity_examples(scene)
  scene:play(m.Restore(other))
end

local function describe_organization(scene, equations)
  local eqs = equations.submobjects
  local variables = m.VGroup()
  for _, eq in ipairs(eqs) do for k = 1, 8 do variables:add(eq[k]) end end
  variables.words = 'Throw variables on the left'
  local constants = m.VGroup(eqs[1][10], eqs[2][10], eqs[3][10])
  constants.words = 'Lingering constants on the right'
  local xs = m.VGroup(eqs[1][2], eqs[2][2], eqs[3][2])
  local ys = m.VGroup(eqs[1][5], eqs[2][5], eqs[3][5])
  local zs = m.VGroup(eqs[1][8], eqs[2][8], eqs[3][8])
  ys.words = 'Vertically align variables'
  local colors = { m.PINK, m.YELLOW, m.BLUE_B, m.BLUE_C, m.BLUE_D }
  for i, mob in ipairs({ variables, constants, xs, ys, zs }) do
    mob.square = m.Square({ color = colors[i] })
    mob.square:replace(mob, nil, true)
    mob.square:scale(1.1)
    if mob.words then
      mob.words = m.TexText(mob.words)
      mob.words:set_color(colors[i])
      mob.words:next_to(mob.square, m.UP)
    end
  end
  ys.square = m.VGroup(ys.square, xs.square, zs.square)
  local zero_circles = m.VGroup()
  for _, ij in ipairs({ { 2, 4 }, { 3, 7 } }) do
    local pair = m.VGroup(eqs[ij[1]][ij[2]], eqs[ij[1]][ij[2] + 1])
    zero_circles:add(m.Circle():replace(pair):scale(1.3))
  end
  zero_circles:set_color(m.PINK)
  local zero_words = m.TexText('Add zeros as needed')
  zero_words:set_color(m.PINK)
  zero_words:next_to(equations, m.UP)

  for _, mob in ipairs({ variables, constants, ys }) do
    scene:play(m.FadeIn(mob.square), m.FadeIn(mob.words))
    scene:wait()
    scene:play(m.FadeOut(mob.square), m.FadeOut(mob.words))
  end
  scene:play(m.ShowCreation(zero_circles), m.Write(zero_words, { run_time = 1 }))
  scene:wait()
  scene:play(m.FadeOut(zero_circles), m.FadeOut(zero_words))
  scene:wait()
  scene:section('Linear system of equations', { source = 124 })
  local title = m.TexText('“Linear system of equations”')
  title:scale(1.5)
  title:to_edge(m.UP)
  scene:play(m.Write(title))
  scene:wait()
  scene:play(m.FadeOut(title))
end

local function label_matrix_product(scene, matrix, x_array, v_array)
  matrix.words, matrix.symbol = 'Coefficients', 'A'
  x_array.words, x_array.symbol = 'Variables', C.vec('x')
  v_array.words, v_array.symbol = 'Constants', C.vec('v')
  local parts = { matrix, x_array, v_array }
  for _, mob in ipairs(parts) do
    mob.brace = m.Brace(mob, m.UP)
    mob.words = mob.brace:get_text(mob.words)
    mob.words:shift_onto_screen()
    mob.symbol = m.Tex(mob.symbol)
    mob.symbol:next_to(mob.brace, m.UP, m.SMALL_BUFF)
  end
  x_array.words:set_color_by_gradient(C.X, C.Y, C.Z)
  x_array.symbol:set_color(m.PINK)
  v_array.symbol:set_color(m.YELLOW)
  for _, mob in ipairs(parts) do
    scene:play(m.GrowFromCenter(mob.brace), m.FadeIn(mob.words))
    scene:wait()
    scene:play(m.FadeOut(mob.brace), m.FadeOut(mob.words))
  end
  scene:wait()
  for _, mob in ipairs(parts) do
    scene:play(m.FadeIn(mob.brace), m.Write(mob.symbol))
  end
  local compact = m.VGroup(matrix.symbol, x_array.symbol, m.Tex('='):next_to(x_array, m.RIGHT), v_array.symbol)
  local target = C.row({ 'A', C.vec('x'), '=', C.vec('v') })
  target[2]:set_color(m.PINK)
  target[4]:set_color(m.YELLOW)
  target:to_edge(m.UP)
  scene:play(m.Transform(compact:copy(), target))
  scene:wait()
end

local function factor_into_matrix(scene, equations)
  local eqs = equations.submobjects
  local coefficients, variable_arrays, rhs_entries = {}, {}, {}
  for i, eq in ipairs(eqs) do
    coefficients[i] = { eq[1], eq[4], eq[7] }
    variable_arrays[i] = { eq[2], eq[5], eq[8] }
    rhs_entries[i] = eq[10]
  end
  local matrix = m.Matrix({ { 2, 5, 3 }, { 4, 0, 8 }, { 1, 3, 0 } })
  local x_array = m.Matrix({ 'x', 'y', 'z' })
  for i, color in ipairs({ C.X, C.Y, C.Z }) do x_array:get_mob_matrix()[i][1]:set_color(color) end
  local v_array = m.Matrix({ -3, 0, 2 })
  local equals = m.Tex('=')
  local ax_equals_v = m.VGroup(matrix, x_array, equals, v_array)
  ax_equals_v:arrange(m.RIGHT)
  ax_equals_v:to_edge(m.RIGHT)

  scene:play(m.ApplyMethod(equations, function(e) e:to_edge(m.LEFT) end))
  local arrow = m.Vector(m.RIGHT, { color = m.YELLOW })
  arrow:next_to(ax_equals_v, m.LEFT)
  scene:play(m.ShowCreation(arrow))
  local anims = {}
  local function send(starts, mobject)
    local entries = mobject:get_entries().submobjects
    for k, start in ipairs(starts) do
      anims[#anims + 1] = m.Transform(start:copy(), entries[k], { run_time = 2, path_arc = -math.pi / 2 })
    end
  end
  local flat = {}
  for i = 1, 3 do for j = 1, 3 do flat[#flat + 1] = coefficients[i][j] end end
  send(flat, matrix)
  for i = 1, 3 do send(variable_arrays[i], x_array) end
  send(rhs_entries, v_array)
  scene:play(unpack(anims))
  scene:play(m.Write(matrix:get_brackets()), m.Write(x_array:get_brackets()), m.Write(v_array:get_brackets()),
    m.Write(equals))
  scene:wait()
  scene:section('Coefficients, variables, constants', { source = 148 })
  label_matrix_product(scene, matrix, x_array, v_array)
end

return function(scene)
  scene:section('Linear equations', { source = 82 })
  scene:clear()
  local equations = get_equations(scene)
  scene:section('Scaled and added', { source = 86 })
  show_linearity_rules(scene, equations)
  scene:section('Organizing the system', { source = 103 })
  describe_organization(scene, equations)
  scene:section('Matrix-vector product', { source = 128 })
  factor_into_matrix(scene, equations)
end
