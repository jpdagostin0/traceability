-- TwoProperties: Herschel's two properties, the functional equation they
-- give, and its solution f(x) = e^{cx^2}.
--
-- Adapted from 3Blue1Brown's "Why pi is in the normal distribution (beyond
-- integral tricks)" (_2023/gauss_int/herschel.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- The video cuts away from this scene to the dartboard's radial symmetry
-- (parts/two_d_gaussian.lua) and to the short scenes in
-- parts/herschel_cutaways.lua; they play here as cutaways where the
-- captions place them. Changes for the port: equations whose pieces move
-- separately in the source are rows of separately typeset pieces, and the
-- substitutions (x, y to r, 0; g to f; b to e) cross-fade whole equations
-- instead of moving single glyphs; FlashUnder is a flash along an underline.
local m = require 'manim'
local C = require 'parts.common'
local H = require 'parts.herschel'
local D = require 'parts.two_d_gaussian'
local X = require 'parts.herschel_cutaways'

local T = H.tex

local function flash_under(mob, color)
  local line = m.Line(mob:get_corner(m.DL), mob:get_corner(m.DR), { color = color, stroke_width = 4 }):shift(0.08 * m.DOWN)
  return m.ShowPassingFlash(line, { time_width = 1.5, run_time = 1.5, color = color })
end

local function box(mob, color, width, buff)
  return m.SurroundingRectangle(mob, { buff = buff or 0.05, color = color, stroke_width = width or 2 })
end

return function(scene)
  C.start(scene, 'Two properties', 805)
  -- Name properties
  local properties, texts, boxes = m.VGroup(), {}, {}
  local prop_lines = {
    { 'The probability (density) depends', 'only on the distance from the origin' },
    { 'The $x$ and $y$ coordinates are', 'independent from each other.' },
  }
  for i = 1, 2 do
    local text = m.VGroup()
    for _, line in ipairs(prop_lines[i]) do text:add(m.TexText(line, { font_size = 36, color = m.GREY_A })) end
    text:arrange(m.DOWN, 0.1, { aligned_edge = m.LEFT })
    for _, line in ipairs(text.submobjects) do line:align_to(text, m.LEFT) end
    local prop = m.VGroup(m.Text('Property ' .. i), text)
    prop:arrange(m.DOWN, 0.25, { aligned_edge = m.LEFT })
    text:align_to(prop[1], m.LEFT)
    properties:add(prop)
    texts[i] = text
  end
  properties:arrange(m.DOWN, m.MED_LARGE_BUFF, { aligned_edge = m.LEFT })
  properties[2]:align_to(properties[1], m.LEFT)
  properties:to_corner(m.UL)
  for i = 1, 2 do
    boxes[i] = m.SurroundingRectangle(texts[i], { fill_color = m.GREY_E, fill_opacity = 1, color = m.RED,
      stroke_width = 1, stroke_opacity = 0.5 })
    scene:play(m.FadeIn(properties[i][1], { lag_ratio = 0.1 }), m.FadeIn(boxes[i]))
  end

  -- Formula
  scene:section('A forced hand', { source = 813 })
  local implies = m.Tex('\\Downarrow', { font_size = 72 })
  implies:next_to(properties, m.DOWN, m.MED_LARGE_BUFF)
  local forms = {
    T('f_2({x}, {y}) = e^{-({x}^2 + {y}^2)}'),
    T('f_2({x}, {y}) = e^{-({x}^2 + {y}^2) / 2 {\\sigma}^2}'),
    T('f_2({x}, {y}) = {1 \\over 4 {\\sigma}^2 \\pi} e^{-({x}^2 + {y}^2) / 2 {\\sigma}^2}'),
    T('f_2({x}, {y}) = e^{-({x}^2 + {y}^2)}'),
  }
  for _, f in ipairs(forms) do f:next_to(implies, m.DOWN, m.MED_SMALL_BUFF) end
  scene:play(m.Write(implies), m.FadeIn(forms[1], { shift = m.DOWN }))
  scene:wait()
  scene:section('The spread', { source = 821 })
  scene:play(m.FadeTransform(forms[1], forms[2]))
  scene:wait(2)
  scene:section('A constant in front', { source = 824 })
  scene:play(m.FadeTransform(forms[2], forms[3]))
  scene:wait(2)
  scene:play(m.FadeTransform(forms[3], forms[4], { run_time = 2 }))
  scene:wait(2)

  -- Property 1
  scene:section('Property 1: only the distance', { source = 833 })
  -- The video composites the dartboard scenes into the right half beside
  -- the properties (FaintDartboard and friends, from here to the
  -- functional equation): the board, bright first, then faint on its grid.
  local panel_plane = H.get_plane()
  local panel_board = H.get_dartboard(panel_plane, 0.75)
  local panel = m.VGroup(panel_plane, panel_board)
  panel:set_height(6.3)
  panel:move_to(m.vec(3.6, -0.45, 0))
  panel:shift(0.02 * m.IN)
  scene:add(panel)
  local lhs = T('f_2({x}, {y})')
  lhs:move_to(forms[4], m.LEFT)
  scene:add(texts[1], boxes[1])
  scene:play(
    m.ApplyMethod(boxes[1], function(b) b:stretch(0, 1, { about_edge = m.RIGHT }):set_opacity(0) end),
    m.FadeOut(implies),
    m.FadeTransform(forms[4], lhs)
  )
  scene:remove(boxes[1])
  local phrase = texts[1][2]
  scene:play(flash_under(phrase, m.TEAL), m.ApplyMethod(phrase, function(p) p:set_color(m.TEAL) end))
  scene:wait()

  scene:section('Turning the dartboard', { source = 842 })
  C.cutaway(scene, D.radial)

  -- Function of radius
  scene:section('A function of the radius', { source = 852 })
  local lhs_rect = box(lhs, m.YELLOW, 4, m.SMALL_BUFF)
  scene:play(m.Create(lhs_rect), m.ApplyMethod(panel_board, function(b) b:set_opacity(0.2) end))
  scene:wait()
  scene:play(m.FadeOut(lhs_rect))
  local lhs_spot = lhs:copy():to_edge(m.LEFT)
  local radial_rhs = C.row(T('='), T('f'), T('({r})'))
  radial_rhs:next_to(lhs_spot, m.RIGHT, m.SMALL_BUFF)
  local full_radial_rhs = T('= f(\\sqrt{{x}^2 + {y}^2})')
  full_radial_rhs:next_to(radial_rhs, m.RIGHT, m.MED_SMALL_BUFF)
  local f_rect = box(radial_rhs[2], m.BLUE)
  local f_words = m.Text('Some single-variable function', { font_size = 36, color = m.BLUE })
  f_words:next_to(f_rect, m.UP, m.SMALL_BUFF, m.LEFT)
  scene:play(m.ApplyMethod(lhs, function(l) l:to_edge(m.LEFT) end), m.Write(radial_rhs))
  scene:play(m.Create(f_rect), m.FadeIn(f_words, { lag_ratio = 0.1 }))
  scene:wait(2)
  scene:play(m.FadeOut(f_words), m.FadeOut(f_rect))
  scene:section('The distance r', { source = 865 })
  scene:play(m.TransformMatchingShapes(radial_rhs:copy(), full_radial_rhs))
  scene:wait(2)

  -- Property 2
  scene:section('Property 2: independence', { source = 873 })
  scene:add(texts[2], boxes[2])
  scene:play(m.ApplyMethod(boxes[2], function(b) b:stretch(0, 1, { about_edge = m.RIGHT }):set_opacity(0) end))
  scene:remove(boxes[2])
  local indep = texts[2][2]
  scene:play(flash_under(indep, m.TEAL), m.ApplyMethod(indep, function(p) p:set_color(m.TEAL) end))
  scene:section('Independent coordinates', { source = 876 })
  C.cutaway(scene, X.independent_coordinates)

  -- Factored expression
  scene:section('It factors', { source = 885 })
  local lhs_target = lhs:copy():next_to(properties, m.DOWN, 0.7, m.LEFT)
  local factored_rhs = C.row(T('='), T('g({x})'), T('h({y})'))
  factored_rhs:next_to(lhs_target, m.RIGHT)
  local radial_rhss = m.VGroup(radial_rhs, full_radial_rhs)
  scene:play(
    m.ApplyMethod(lhs, function(l) l:move_to(lhs_target) end),
    m.ApplyMethod(radial_rhss, function(r) r:to_edge(m.LEFT):shift(1.5 * m.DOWN):set_opacity(0.35) end)
  )
  scene:play(m.TransformMatchingShapes(lhs:copy(), factored_rhs))
  scene:wait()
  scene:section('The distribution of x', { source = 894 })
  local g_box, h_box = box(factored_rhs[2], m.BLUE), box(factored_rhs[3], m.YELLOW)
  local g_words = m.TexText('Distribution of $x$', { font_size = 30 }):next_to(g_box, m.DOWN, 0.2)
  local h_words = m.TexText('Distribution of $y$', { font_size = 30 }):next_to(h_box, m.DOWN, 0.2)
  scene:play(m.Create(g_box), m.FadeIn(g_words))
  scene:wait()
  scene:section('The distribution of y', { source = 899 })
  scene:play(m.ReplacementTransform(g_box, h_box), m.ReplacementTransform(g_words, h_words))
  scene:wait()
  scene:play(m.FadeOut(h_box), m.FadeOut(h_words))
  scene:section('The same distribution', { source = 906 })
  local g_y = T('g({y})'):move_to(factored_rhs[3])
  scene:play(m.FadeOut(factored_rhs[3], { shift = 0.5 * m.UP }), m.FadeIn(g_y, { shift = 0.5 * m.UP }))
  local simpler_rhs = C.row(factored_rhs[1], factored_rhs[2], g_y)
  scene:wait(4)

  -- Show proportionality
  scene:section('Proportional to f', { source = 918 })
  local arrow = m.Arrow(simpler_rhs:get_bottom(), radial_rhs:get_top() + 0.1 * m.UP)
  scene:play(m.GrowArrow(arrow), m.ApplyMethod(radial_rhs, function(r) r:set_opacity(1) end), m.FadeOut(full_radial_rhs))
  scene:wait()
  local rr_target = radial_rhs:copy():next_to(lhs, m.RIGHT)
  scene:play(
    m.Transform(radial_rhs, rr_target),
    m.ApplyMethod(simpler_rhs, function(s) s:next_to(rr_target, m.RIGHT) end),
    m.Uncreate(arrow)
  )
  scene:wait()
  scene:section('A point on the x axis', { source = 928 })
  C.cutaway(scene, X.show_point_r0)

  scene:section('Some constant', { source = 934 })
  local lhs_r0 = T('f_2({r}, 0)'):move_to(lhs, m.RIGHT)
  local rhs_r0 = C.row(T('='), T('g({r})'), T('g(0)'))
  rhs_r0:move_to(simpler_rhs, m.LEFT)
  scene:play(m.FadeTransform(lhs, lhs_r0), m.FadeTransform(simpler_rhs, rhs_r0))
  scene:wait()
  local const_rect = box(rhs_r0[3], m.YELLOW, 1)
  local const_words = m.Text('Some constant', { font_size = 36, color = m.YELLOW }):next_to(const_rect, m.DOWN)
  scene:play(m.Create(const_rect), m.FadeIn(const_words))
  scene:wait()

  -- Assume this constant is 1
  scene:section('Assume it is 1', { source = 948 })
  local assumption = m.TexText('Assume this is 1', { font_size = 36, color = m.YELLOW }):move_to(const_words)
  scene:play(m.FadeIn(assumption, { shift = 0.5 * m.DOWN }), m.FadeOut(const_words, { shift = 0.5 * m.DOWN }))
  scene:wait(4)
  scene:section('Off by a constant', { source = 962 })
  scene:wait(12) -- room for the captions' quick line here
  C.cutaway(scene, X.rescale_g)

  scene:section('f and g are the same', { source = 977 })
  local f_eq_g = T('f = g'):next_to(radial_rhs, m.DOWN, m.LARGE_BUFF)
  scene:play(m.TransformFromCopy(m.VGroup(radial_rhs[2], rhs_r0[2]), f_eq_g))
  scene:wait()
  local lhs_xy = T('f_2({x}, {y})'):move_to(lhs_r0, m.RIGHT)
  local f_rhs = T('= f({x})f({y})'):move_to(rhs_r0, m.LEFT)
  scene:play(m.FadeTransform(lhs_r0, lhs_xy), m.FadeTransform(rhs_r0, f_rhs), m.FadeOut(const_rect), m.FadeOut(assumption))
  scene:wait()

  scene:section('What f means', { source = 984 })
  C.cutaway(scene, X.show_xy_coordinate)
  scene:section('It could have been anything', { source = 999 })
  C.cutaway(scene, X.many_different_fs)

  -- Highlight key equation
  scene:section('The key equation', { source = 1009 })
  local key_equation = m.VGroup(radial_rhs[2], radial_rhs[3], f_rhs)
  local key_target = C.row(T('f({r})'), T('= f({x})f({y})'))
  key_target:set_x(0.25 * m.FRAME_WIDTH):to_edge(m.UP)
  scene:play(
    m.Transform(m.VGroup(radial_rhs[2], radial_rhs[3]), key_target[1]),
    m.Transform(f_rhs, key_target[2]),
    m.FadeOut(f_eq_g), m.FadeOut(lhs_xy), m.FadeOut(radial_rhs[1]),
    m.LaggedStartMap(m.FadeOut, properties, { shift = m.LEFT, lag_ratio = 0.2 })
  )
  scene:play(m.FlashAround(key_equation, { time_width = 1, run_time = 2 }))
  scene:wait()
  scene:section('With x and y', { source = 1016 })
  local key = C.row(T('f(\\sqrt{{x}^2 + {y}^2})'), T('= f({x})f({y})'))
  key:move_to(key_target):to_edge(m.UP)
  scene:play(m.FadeOut(m.VGroup(radial_rhs[2], radial_rhs[3])), m.FadeOut(f_rhs), m.FadeIn(key))
  scene:wait(2)

  -- Name as a functional equation
  scene:section('A functional equation', { source = 1025 })
  local func_eq_name = m.VGroup(m.Text('Functional'), m.Text('equation')):arrange(m.DOWN, 0.1)
  func_eq_name:to_corner(m.UL)
  local fe_arrow = m.Arrow(func_eq_name:get_right(), key:get_left(), { buff = 0.25 })
  scene:play(m.Write(func_eq_name), m.GrowArrow(fe_arrow), m.FadeOut(panel))
  scene:wait()
  scene:section('For all x and y', { source = 1031 })
  C.cutaway(scene, X.variable_inputs)

  -- Example
  scene:section('For example', { source = 1040 })
  local example_box = m.Rectangle({ width = 4, height = 3, color = m.TEAL, stroke_width = 2, fill_color = m.TEAL,
    fill_opacity = 0.35 })
  example_box:to_corner(m.DL, 0)
  local example_word = m.Text('For example', { font_size = 30 }):next_to(example_box:get_top(), m.DOWN, m.SMALL_BUFF)
  local example_f = T('f({r}) = e^{-{r}^2}'):scale(0.75):next_to(example_word, m.DOWN, m.MED_SMALL_BUFF)
  scene:play(m.FadeIn(example_box), m.FadeIn(example_word, { shift = 0.5 * m.DOWN }))
  scene:play(m.FadeIn(example_f, { shift = 0.5 * m.DOWN }))
  scene:wait(4)

  -- Define h
  scene:section('A helper function h', { source = 1064 })
  local let = m.Text('Let')
  local h_def = T('h({x}) = f(\\sqrt{{x}})'):next_to(key, m.DOWN, m.LARGE_BUFF)
  let:next_to(h_def, m.LEFT, m.MED_LARGE_BUFF)
  local h_def2 = T('h({x}^2) = f({x})'):next_to(h_def, m.DOWN, m.MED_LARGE_BUFF):align_to(h_def, m.LEFT)
  local example_h = T('h({r}) = e^{-{r}}'):scale(0.75):next_to(example_f, m.DOWN, m.MED_SMALL_BUFF)
  scene:play(m.FadeIn(h_def, { shift = m.DOWN }), m.Write(let))
  scene:wait()
  scene:section('Said another way', { source = 1072 })
  scene:play(m.TransformMatchingShapes(h_def:copy(), h_def2))
  scene:wait()
  scene:section('h for our example', { source = 1076 })
  scene:play(m.TransformFromCopy(h_def, example_h))
  scene:wait(2)

  scene:section('Addition into multiplication', { source = 1088 })
  local left_group = m.VGroup(key, let, h_def, h_def2)
  scene:play(
    m.ApplyMethod(key, function(k) k:scale(0.7):to_edge(m.LEFT) end),
    m.ApplyMethod(m.VGroup(let, h_def, h_def2), function(g) g:scale(0.8):to_edge(m.LEFT) end),
    m.FadeOut(func_eq_name, { shift = m.LEFT }),
    m.Uncreate(fe_arrow)
  )
  local h_eq = C.row(T('h('), T('{x}^2 + {y}^2'), T(') ='), T('h({x}^2) h({y}^2)'))
  h_eq:scale(0.85):to_corner(m.UR, 0.3)
  scene:play(m.TransformMatchingShapes(key:copy(), h_eq))
  scene:wait(4)

  -- Exponential property
  scene:section('Adding inputs, multiplying outputs', { source = 1105 })
  local sum_box, prod_box = box(h_eq[2], m.TEAL, 2, m.SMALL_BUFF), box(h_eq[4], m.TEAL, 2, m.SMALL_BUFF)
  local sum_words = m.Text('Adding inputs', { font_size = 30, color = m.TEAL }):next_to(sum_box, m.DOWN)
  local prod_words = m.Text('Multiplying outputs', { font_size = 30, color = m.TEAL }):next_to(prod_box, m.DOWN)
  scene:play(m.Create(sum_box), m.FadeIn(sum_words, { lag_ratio = 0.1 }))
  scene:wait()
  scene:play(m.ReplacementTransform(sum_box, prod_box), m.FadeTransform(sum_words, prod_words))
  scene:wait()
  scene:play(m.FadeOut(prod_box), m.FadeOut(prod_words))
  scene:wait(3)

  -- Multi-input property
  scene:section('Any number of inputs', { source = 1112 })
  local implies1 = m.Tex('\\Downarrow', { font_size = 72 }):next_to(h_eq, m.DOWN)
  local full_h_eq = C.ctex('h({x_1} + {x_2} + \\cdots + {x_n}) = h({x_1})h({x_2}) \\cdots h({x_n})', nil,
    { ['{x_1}'] = '#58C4DD', ['{x_2}'] = '#ACE28B', ['{x_n}'] = '#FFFF00' })
  full_h_eq:scale(0.6):next_to(implies1, m.DOWN):to_edge(m.RIGHT, 0.3)
  scene:play(m.Write(implies1), m.FadeIn(full_h_eq, { shift = m.DOWN }))
  scene:wait(4)

  -- Whole numbers
  scene:section('Whole numbers', { source = 1125 })
  local implies2 = implies1:copy():next_to(full_h_eq, m.DOWN, m.MED_LARGE_BUFF)
  local five = { m.Tex('h(5)'), m.Tex('= h(1 + 1 + 1 + 1 + 1)'), m.Tex('= h(1)h(1)h(1)h(1)h(1)'), m.Tex('= h(1)^5') }
  local five_eq = m.VGroup(C.row(five[1], five[2]), C.row(five[3], five[4]))
  five_eq:arrange(m.DOWN, m.MED_SMALL_BUFF)
  five_eq[2]:align_to(five_eq[1][2], m.LEFT)
  five_eq:next_to(implies2, m.DOWN):to_edge(m.RIGHT)
  scene:play(m.Write(five[1]))
  scene:wait()
  scene:play(m.Write(five[2], { run_time = 2 }))
  scene:wait()
  scene:play(m.FadeTransform(five[2]:copy(), five[3]))
  scene:wait()
  scene:play(m.Write(five[4]))
  scene:wait(2)
  scene:section('Any whole number n', { source = 1140 })
  local n_kw = { ['n'] = '#58C4DD' }
  local n_eq = C.row(C.ctex('h(n) =', nil, n_kw), m.Tex('h(1 + \\cdots + 1)'), m.Tex('='), m.Tex('h(1) \\cdots h(1)'),
    C.ctex('= h(1)^n', nil, n_kw))
  n_eq:scale(0.75):next_to(implies2, m.DOWN, m.MED_LARGE_BUFF)
  local sum_brace = m.Brace(n_eq[2], m.UP, { buff = m.SMALL_BUFF })
  local prod_brace = m.Brace(n_eq[4], m.UP, { buff = m.SMALL_BUFF })
  local sum_tex = C.ctex('n \\text{ times}', { font_size = 24 }, n_kw):next_to(sum_brace, m.UP, m.SMALL_BUFF)
  local prod_tex = C.ctex('n \\text{ times}', { font_size = 24 }, n_kw):next_to(prod_brace, m.UP, m.SMALL_BUFF)
  scene:play(m.FadeOut(five_eq), m.FadeIn(n_eq), m.FadeIn(implies2))
  scene:play(m.LaggedStart(m.GrowFromCenter(sum_brace), m.FadeIn(sum_tex, { shift = 0.25 * m.DOWN }),
    m.GrowFromCenter(prod_brace), m.FadeIn(prod_tex, { shift = 0.25 * m.DOWN })))
  scene:wait()

  -- Exponential equation
  scene:section('Some number b', { source = 1150 })
  local exp_eq1 = C.row(C.ctex('h(n) =', nil, n_kw), m.Tex('h(1)'), C.ctex('^n', nil, n_kw))
  exp_eq1[3]:shift(0.25 * m.UP)
  exp_eq1:next_to(n_eq, m.DOWN, m.MED_LARGE_BUFF)
  local exp_eq2 = C.ctex('h(n) = b^n', nil, n_kw):move_to(exp_eq1, m.LEFT)
  local h1_rect = box(exp_eq1[2], m.YELLOW, 1)
  local h1_words = m.Text('Some number', { font_size = 30, color = m.YELLOW }):next_to(h1_rect, m.DOWN, m.SMALL_BUFF)
  scene:play(m.FadeIn(exp_eq1, { shift = 0.5 * m.DOWN }))
  scene:play(m.Create(h1_rect), m.FadeIn(h1_words))
  scene:wait()
  scene:play(m.FadeTransform(exp_eq1, exp_eq2), m.FadeOut(h1_rect, { scale = 0.5 }), m.FadeOut(h1_words, { scale = 0.5 }))
  scene:wait()

  -- Show exercises
  scene:section('Rational inputs', { source = 1156 })
  scene:play(
    m.ApplyMethod(exp_eq2, function(e) e:next_to(implies2, m.DOWN) end),
    m.FadeOut(m.VGroup(n_eq, sum_brace, sum_tex, prod_brace, prod_tex), { shift = m.UP })
  )
  local pq = { ['p / q'] = '#FC6255' }
  local rational_eq = C.ctex('h(p / q) = b^{\\,p / q}', nil, pq):move_to(exp_eq2)
  local exercise = m.TexText('Exercise: Show this is also true for rational inputs, ${\\textcolor{#FC6255}{p / q}}$')
  exercise:set_width(math.min(exercise:get_width(), 8))
  exercise:next_to(rational_eq, m.DOWN, m.LARGE_BUFF):to_edge(m.RIGHT)
  local hint = m.TexText('Hint, think about $h\\left(\\frac{p}{q} + \\cdots + \\frac{p}{q} \\right)$', { color = m.GREY_A })
  hint:scale(0.7):next_to(exercise, m.DOWN)
  scene:play(m.Write(exercise), m.FadeOut(m.VGroup(example_box, example_word, example_f, example_h), { shift = m.DL }))
  scene:wait()
  scene:play(m.FadeTransform(exp_eq2, rational_eq))
  scene:wait(4)
  scene:section('A hint', { source = 1170 })
  scene:play(m.FadeIn(hint, { shift = m.DOWN }))
  scene:wait(2)
  scene:play(m.LaggedStart(m.FadeOut(exercise, { shift = 0.5 * m.DOWN }), m.FadeOut(hint, { shift = 0.5 * m.DOWN }),
    { lag_ratio = 0.25 }))
  scene:section('Dense in the real line', { source = 1178 })
  C.cutaway(scene, X.rational_numbers)

  -- Continuity
  scene:section('Continuity', { source = 1185 })
  local assumption2 = m.TexText('Assuming $f$ (and hence also $h$)', '\\\\', 'is continuous...', { font_size = 36 })
  assumption2:next_to(rational_eq, m.LEFT, 2.0, m.UP):shift(0.5 * m.DOWN)
  local hx_eq = C.row(T('h({x}) ='), T('b'), T('^{x}'))
  hx_eq[3]:shift(0.25 * m.UP)
  hx_eq:move_to(rational_eq)
  local range1 = T('\\text{For all } {x} \\in \\mathbb{R}'):scale(0.75):next_to(hx_eq, m.DOWN, m.MED_LARGE_BUFF)
  local range2 = T('\\text{For all } {x} \\in \\mathbb{R}^+'):scale(0.75):next_to(hx_eq, m.DOWN, m.MED_LARGE_BUFF)
  local c_arrow = m.Arrow(assumption2:get_right(), hx_eq:get_left())
  scene:play(m.FadeIn(assumption2, { lag_ratio = 0.1 }))
  scene:wait()
  scene:play(m.GrowArrow(c_arrow), m.FadeTransform(rational_eq, hx_eq))
  scene:play(m.FadeIn(range1, { shift = m.DOWN }))
  scene:wait()
  scene:section('Positive inputs', { source = 1195 })
  scene:play(m.FadeTransform(range1, range2))
  scene:wait(7)

  -- Swap out for e
  scene:section('e to the c x', { source = 1202 })
  local b_rect = box(hx_eq[2], m.PINK)
  local b_words = m.Text('Some constant', { font_size = 30, color = m.PINK }):next_to(b_rect, m.DOWN, m.SMALL_BUFF, m.LEFT)
  scene:play(m.FadeOut(assumption2, { shift = m.LEFT }), m.Uncreate(c_arrow), m.FadeOut(range2, { shift = m.LEFT }),
    m.Create(b_rect), m.Write(b_words, { run_time = 1 }))
  scene:wait()
  local hx_eq2 = T('h({x}) = e^{{c} {x}}'):move_to(hx_eq)
  scene:play(m.FadeTransform(hx_eq, hx_eq2), m.FadeOut(b_rect), m.FadeOut(b_words, { shift = 0.2 * m.DOWN }))
  scene:wait()
  scene:section('Exponentials with base e', { source = 1208 })
  C.cutaway(scene, X.variable_c)

  -- Write final form for f
  scene:section('The form of f', { source = 1225 })
  local implies3 = m.Tex('\\Leftarrow', { font_size = 72 }):next_to(hx_eq2, m.LEFT)
  local f_form = T('f({x}) = e^{{c}{x}^2}'):next_to(implies3, m.LEFT):align_to(hx_eq2, m.DOWN)
  scene:play(m.Write(implies3), m.TransformMatchingShapes(hx_eq2:copy(), f_form, { run_time = 1 }))
  scene:wait()
  local f_big = f_form:copy():scale(1.5, { about_edge = m.RIGHT })
  local rect = m.SurroundingRectangle(f_big, { color = m.YELLOW, stroke_width = 2 })
  scene:play(m.Transform(f_form, f_big), m.FlashAround(f_big, { time_width = 1, run_time = 2, stroke_width = 5 }),
    m.Create(rect, { run_time = 2 }))
  scene:wait()
end
