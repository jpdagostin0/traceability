-- IntroducePolynomialSpace's methods. The video cuts away from this scene
-- twice (to PolynomialsHaveArbitrarilyLargeDegree and to
-- GeneneralPolynomialCoordinates), so three parts play its methods and
-- share the state kept here; `stash`/`restore` hold the screen during a
-- cutaway.
--
-- Adapted from 3Blue1Brown's "Abstract vector spaces"
-- (_2016/eola/chapter11.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

local unpack = unpack or table.unpack

local P = {}

function P.stash(scene)
  local saved = {}
  for i, mob in ipairs(scene.mobjects) do saved[i] = mob end
  P.saved = saved
  scene:clear()
end

function P.restore(scene)
  scene:clear()
  scene:add(unpack(P.saved or {}))
end

function P.add_title(scene)
  local title = m.TexText('Our current space: ', 'All polynomials', { arg_separator = ' ' })
  title:to_edge(m.UP)
  title[2]:set_color(m.BLUE)
  scene:play(m.Write(title))
  scene:wait()
  P.title = title
end

function P.show_polynomial_cloud(scene)
  -- ThoughtBubble()[-1], the cloud, stretched to 6 units tall.
  local cloud = m.ThoughtBubble(m.VectorizedPoint(), { fill_opacity = 0 }).shape[1]
  cloud:stretch_to_fit_width(6.5):stretch_to_fit_height(6):set_stroke(m.WHITE, 3)
  cloud:center()
  local polys = m.VGroup(
    -- x^2 + 3x + 5 with the invisible leading 1 and trailing \cdot 1 that
    -- split_individual_polynomial reveals (black until then).
    m.Tex('1', 'x^2', '+', '3', 'x', '+', '5', '\\cdot', '1'),
    m.Tex('4', 'x^7', '-5', 'x^2'),
    m.Tex('x^{100}+2x^{99}+3x^{98}'),
    m.Tex('3x-7'),
    m.Tex('x^{1{,}000{,}000{,}000}+1'),
    m.Tex('\\vdots')
  )
  polys:set_color_by_gradient(m.BLUE_B, m.BLUE_D)
  for _, i in ipairs({ 1, 8, 9 }) do polys[1][i]:set_color(m.BLACK) end
  polys:arrange(m.DOWN, m.MED_SMALL_BUFF)
  polys:next_to(cloud:get_top(), m.DOWN, m.MED_LARGE_BUFF)

  scene:play(m.Create(cloud))
  for _, poly in ipairs(polys.submobjects) do scene:play(m.Write(poly, { run_time = 1 })) end
  scene:wait()
  P.poly1, P.poly2 = polys[1], polys[2]
  local others = m.VGroup()
  for i = 2, 6 do others:add(polys[i]) end
  local target = P.poly1:copy()
  target:next_to(m.ORIGIN, m.LEFT)
  for i = 2, 7 do target[i]:set_color(m.WHITE) end
  scene:play(m.FadeOut(cloud), m.FadeOut(others), m.Transform(P.poly1, target))
end

function P.split_individual_polynomial(scene)
  local poly1 = P.poly1
  local brace = m.Brace(poly1)
  local text = m.TexText('Already written as \\\\ a linear combination')
  text:next_to(brace, m.DOWN)
  scene:play(m.GrowFromCenter(brace), m.Write(text),
    poly1[1]:animate():set_color(m.WHITE),
    poly1[2]:animate():set_color(m.Z_COLOR),
    poly1[5]:animate():set_color(m.Y_COLOR),
    m.VGroup(poly1[8], poly1[9]):animate():set_color(m.X_COLOR))
  scene:wait()
  P.brace, P.brace_label = brace, text
end

function P.list_basis_functions(scene)
  local title = m.TexText('Basis functions')
  title:next_to(P.title, m.DOWN, m.MED_SMALL_BUFF)
  title:to_edge(m.RIGHT)
  local h_line = m.Line(m.ORIGIN, m.RIGHT):scale(title:get_width())
  h_line:next_to(title, m.DOWN)

  local x_cubed = m.Tex('x^3', { color = m.MAROON_B })
  x_cubed:to_corner(m.DR):shift((m.DOWN + m.RIGHT) * 2)
  local poly1 = P.poly1
  local starts = m.VGroup(poly1[9]:copy(), poly1[5]:copy(), poly1[2]:copy(), x_cubed)
  local basis = m.VGroup(m.Tex('1', { color = m.X_COLOR }), m.Tex('x', { color = m.Y_COLOR }),
    m.Tex('x^2', { color = m.Z_COLOR }), m.Tex('x^3', { color = m.MAROON_B }))
  basis:arrange(m.DOWN, 0.75 * m.LARGE_BUFF, { aligned_edge = m.LEFT })
  basis:to_edge(m.RIGHT, m.MED_LARGE_BUFF)
  basis:shift(m.UP * (h_line:get_bottom()[2] - m.MED_LARGE_BUFF - basis:get_top()[2]))
  local dots = m.Tex('\\vdots')
  dots:next_to(basis, m.DOWN, m.MED_SMALL_BUFF, m.LEFT)

  local basis_functions = {}
  for i = 1, 4 do
    local bf = m.Tex(string.format('b_%d(x)', i - 1), '=')
    bf:set_color(basis[i]:get_color())
    bf:next_to(basis[i], m.LEFT)
    if i >= 3 then bf:shift(m.DOWN * m.SMALL_BUFF) end
    basis_functions[i] = bf
  end

  scene:play(m.FadeIn(title), m.Create(h_line), m.Transform(starts, basis), m.Write(dots))
  scene:remove(starts)
  scene:add(basis)
  for _, bf in ipairs(basis_functions) do scene:play(m.Write(bf, { run_time = 1 })) end
  scene:play(m.Write(dots))
  scene:wait()
  P.basis, P.basis_functions = basis, basis_functions
  P.basis_title, P.h_line, P.dots = title, h_line, dots
end

function P.show_example_coordinates(scene)
  local coords = m.Matrix({ '5', '3', '1', '0', '0', '\\vdots' })
  local entries = coords:get_entries()
  for i, color in ipairs({ m.X_COLOR, m.Y_COLOR, m.Z_COLOR }) do entries[i]:set_color(color) end
  local equals = m.Tex('='):next_to(coords, m.LEFT)
  local poly1 = P.poly1
  local target = poly1:copy()
  target:next_to(equals, m.LEFT)

  scene:play(m.Transform(poly1, target), m.Write(equals), m.FadeOut(P.brace), m.FadeOut(P.brace_label))
  local flyers, landing = m.VGroup(), m.VGroup()
  for k, index in ipairs({ 7, 4, 1 }) do
    local start = entries[k]:copy():move_to(poly1[index]):set_opacity(0)
    flyers:add(start)
    landing:add(entries[k])
  end
  scene:play(m.Write(coords:get_brackets()))
  local rest = m.VGroup(entries[4], entries[5], entries[6])
  scene:play(m.Transform(flyers, landing, { lag_ratio = 0.5 }), m.FadeIn(rest, { lag_ratio = 0.5 }), { run_time = 3 })
  scene:remove(flyers)
  scene:add(coords)
  scene:wait()

  -- Each term moves beside its coordinate.
  local term1 = m.Tex('5', '\\cdot', '1')
  local term2 = m.Tex('+', '3', 'x')
  local term3 = m.Tex('+', '1', 'x^2')
  term1[2]:set_color(m.X_COLOR)
  term1[3]:set_color(m.X_COLOR)
  term2[3]:set_color(m.Y_COLOR)
  term3[3]:set_color(m.Z_COLOR)
  local more_terms = {
    m.Tex('+0', 'x^3'), m.Tex('+0', 'x^4'), m.Tex('\\vdots'),
  }
  more_terms[1][2]:set_color(m.MAROON_B)
  more_terms[2][2]:set_color(m.YELLOW)
  for k, term in ipairs({ term1, term2, term3, more_terms[1], more_terms[2], more_terms[3] }) do
    term:next_to(entries[k], m.LEFT, m.LARGE_BUFF)
  end
  more_terms[3]:shift(m.LEFT * m.MED_SMALL_BUFF)
  local order = { term3[2], term3[3], term3[1], term2[2], term2[3], term2[1], term1[1], term1[2], term1[3] }
  local anims = {}
  for i = 1, 9 do anims[#anims + 1] = m.Transform(poly1[i], order[i]) end
  scene:play(unpack(anims))
  scene:wait()
  scene:play(m.FadeIn(m.VGroup(unpack(more_terms)), { lag_ratio = 0.5, run_time = 2 }))
  scene:wait()

  scene:section('4x^7 - 5x^2', { source = 520 })
  local fades = { m.FadeOut(poly1) }
  for _, t in ipairs(more_terms) do fades[#fades + 1] = m.FadeOut(t) end
  scene:play(unpack(fades))
  local poly2 = P.poly2
  poly2:next_to(equals, m.LEFT)
  poly2:shift(m.UP * m.MED_SMALL_BUFF)
  poly2:set_color(m.WHITE)
  poly2[1]:set_color(m.TEAL)
  poly2[3]:set_color(m.Z_COLOR)
  local new_coords = m.Matrix({ '0', '0', '-5', '0', '0', '0', '0', '4', '\\vdots' })
  new_coords:get_entries()[3]:set_color(m.Z_COLOR)
  new_coords:get_entries()[8]:set_color(m.TEAL)
  new_coords:set_height(6)
  new_coords:move_to(coords, m.LEFT)
  scene:play(m.Write(poly2), m.Transform(coords, new_coords))
  -- The new column has more entries: show it in place of the morphed one.
  scene:remove(coords)
  coords = new_coords
  scene:add(coords)
  scene:wait()
  for _, pair in ipairs({ { 3, poly2[3] }, { 8, poly2[1] } }) do
    scene:play(m.ApplyMethod(coords:get_entries()[pair[1]], function(e) e:scale(1.3) end,
      { rate_func = m.there_and_back }),
      m.ApplyMethod(pair[2], function(e) e:scale(1.3) end, { rate_func = m.there_and_back }))
    scene:wait()
  end
  scene:play(m.FadeOut(poly2), m.FadeOut(coords), m.FadeOut(equals))
end

function P.derivative_as_matrix(scene)
  local rows = {}
  for i = 0, 3 do
    local row = {}
    for j = 0, 3 do row[#row + 1] = (j == i + 1) and tostring(j) or '0' end
    row[#row + 1] = '\\cdots'
    rows[#rows + 1] = row
  end
  rows[#rows + 1] = { '\\vdots', '\\vdots', '\\vdots', '\\vdots', '\\ddots' }
  local matrix = m.Matrix(rows)
  matrix:shift(m.LEFT * 2)
  matrix:set_column_colors(m.X_COLOR, m.Y_COLOR, m.Z_COLOR, m.MAROON_B)
  local mob_matrix = matrix:get_mob_matrix()
  local diag_entries = m.VGroup(mob_matrix[1][2], mob_matrix[2][3], mob_matrix[3][4])

  local deriv = m.Tex('\\dfrac{d}{dx}')
  local equals = m.Tex('=')
  equals:next_to(matrix, m.LEFT)
  deriv:next_to(equals, m.LEFT)

  -- The basis column fades to make room for the product (port change: at
  -- this Tex size the product row would run over it).
  local column = m.VGroup(P.basis_title, P.h_line, P.basis, P.dots, unpack(P.basis_functions))
  scene:play(m.FadeIn(deriv), m.FadeIn(equals), m.FadeOut(column))
  scene:play(m.Write(matrix))
  scene:wait()
  local saved = diag_entries:copy()
  local grown = diag_entries:copy()
  for _, e in ipairs(grown.submobjects) do e:scale(1.2):set_color(m.YELLOW) end
  scene:play(m.Transform(diag_entries, grown, { lag_ratio = 0.5, run_time = 1.5 }))
  scene:play(m.Transform(diag_entries, saved, { lag_ratio = 0.5, run_time = 1.5 }))
  scene:wait()
  local matrix_target = matrix:copy()
  matrix_target:to_corner(m.DL):shift(m.UP * 0.25)
  local deriv_target = deriv:copy()
  deriv_target:next_to(matrix_target, m.UP, m.MED_SMALL_BUFF, m.LEFT)
  deriv_target:shift(m.RIGHT * 0.25)
  scene:section('Watch it in action', { source = 558 })
  scene:play(m.FadeOut(equals), m.Transform(matrix, matrix_target), m.Transform(deriv, deriv_target))
  -- The narration here is faster than 4.5 words per second: this stretch
  -- runs a little longer than the video's.
  scene:wait(5.5)

  scene:section('x^3 + 5x^2 + 4x + 5', { source = 564 })
  local poly = m.Tex('(', '1', 'x^3', '+', '5', 'x^2', '+', '4', 'x', '+', '5', ')')
  m.VGroup(poly[2], poly[3]):set_color(m.MAROON_B)
  m.VGroup(poly[5], poly[6]):set_color(m.Z_COLOR)
  m.VGroup(poly[8], poly[9]):set_color(m.Y_COLOR)
  poly[11]:set_color(m.X_COLOR)
  local coefs = { poly[11], poly[8], poly[5], poly[2] }
  poly:next_to(deriv, m.RIGHT)
  scene:play(m.FadeIn(poly))

  local array = m.Matrix({ '5', '4', '5', '1', '\\vdots' })
  local array_entries = array:get_entries()
  for k, color in ipairs({ m.X_COLOR, m.Y_COLOR, m.Z_COLOR, m.MAROON_B }) do array_entries[k]:set_color(color) end
  array:next_to(matrix, m.RIGHT)
  scene:play(m.Write(array:get_brackets()))
  local copies = {}
  for k, coef in ipairs(coefs) do
    local c = coef:copy()
    scene:play(m.Transform(c, array_entries[k]))
    copies[#copies + 1] = c
  end
  scene:play(m.Write(array_entries[5]))
  scene:remove(unpack(copies))
  scene:add(array)

  local eq1, eq2 = m.Tex('='), m.Tex('=')
  eq1:next_to(poly, m.RIGHT)
  eq2:next_to(array, m.RIGHT)
  local poly_result = m.Tex('3', 'x^2', '+', '10', 'x', '+', '4')
  poly_result:next_to(eq1, m.RIGHT)
  local brace = m.Brace(poly_result, m.DOWN, { buff = 0 })
  scene:play(m.Write(eq1), m.Write(eq2), m.Write(brace))

  m.VGroup(poly_result[1], poly_result[2]):set_color(m.MAROON_B)
  m.VGroup(poly_result[4], poly_result[5]):set_color(m.Z_COLOR)
  poly_result[7]:set_color(m.Y_COLOR)
  local result_terms = {
    m.VGroup(poly_result[7]),
    m.VGroup(poly_result[4], poly_result[5], poly_result[6]),
    m.VGroup(poly_result[1], poly_result[2], poly_result[3]),
  }
  local relevant = { array_entries[2], array_entries[3], array_entries[4] }
  local result_entries, result_rows = {}, {}
  for k = 1, 3 do
    local group = m.VGroup(diag_entries[k]:copy(), m.Tex('\\cdot'), relevant[k]:copy())
    group:arrange(m.RIGHT)
    result_entries[k] = group
    result_rows[k] = { group }
  end
  result_rows[4] = { m.Tex('0') }
  result_rows[5] = { m.Tex('\\vdots') }
  local result_array = m.MobjectMatrix(result_rows)
  result_array:next_to(eq2, m.RIGHT)

  local function box(mob, sx, sy)
    local r = m.Rectangle({ width = mob:get_width() * sx, height = mob:get_height() * sy, color = m.YELLOW })
    r:move_to(mob)
    return r
  end
  local rects = {}
  for i = 1, 3 do
    local row = m.VGroup(unpack(mob_matrix[i]))
    rects[i] = box(row, 1.1, 1.3)
  end
  local vert_rect = box(m.VGroup(unpack(array_entries.submobjects)), 1.5, 1.1)
  scene:play(m.Write(result_array:get_brackets()))
  for k = 1, 3 do
    scene:section(string.format('Coordinate %d of the result', k), { source = ({ 580, 595, 610 })[k] })
    local entry, diag_entry = relevant[k], diag_entries[k]
    local diag_target, dot, entry_target = result_entries[k][1], result_entries[k][2], result_entries[k][3]
    scene:play(m.FadeIn(rects[k]), m.FadeIn(vert_rect))
    scene:wait()
    scene:play(entry:animate():scale(1.2), diag_entry:animate():scale(1.2))
    scene:play(m.Transform(entry:copy(), entry_target), m.Transform(diag_entry:copy(), diag_target),
      entry:animate():scale(1 / 1.2), diag_entry:animate():scale(1 / 1.2), m.Write(dot))
    scene:wait()
    scene:play(m.Transform(coefs[k + 1]:copy(), result_terms[k]))
    scene:wait()
    scene:play(m.FadeOut(rects[k]), m.FadeOut(vert_rect))
  end
  local rest = result_array:get_entries()
  scene:play(m.Write(rest[4]), m.Write(rest[5]))
  scene:wait()
end

return P
