-- DeterminantTrickCopy (chapter8.py DeterminantTrick): v x w as the
-- determinant of a matrix with i-hat, j-hat, k-hat in its first column,
-- expanded into some number times each basis vector.
--
-- Adapted from 3Blue1Brown's "Cross products in the light of linear
-- transformations" (_2016/eola/chapter8p2.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('The determinant trick', { source = 16 })
  scene:clear()
  local v = C.column({ 'v_1', 'v_2', 'v_3' }, C.V_COLOR)
  local w = C.column({ 'w_1', 'w_2', 'w_3' }, C.W_COLOR)
  local matrix = m.Matrix({
    { '\\hat{\\imath}', 'v_1', 'w_1' },
    { '\\hat{\\jmath}', 'v_2', 'w_2' },
    { '\\hat{k}', 'v_3', 'w_3' },
  })
  local mm = matrix:get_mob_matrix()
  local col1 = { mm[1][1], mm[2][1], mm[3][1] }
  local col2 = { mm[1][2], mm[2][2], mm[3][2] }
  local col3 = { mm[1][3], mm[2][3], mm[3][3] }
  local i, j, k = col1[1], col1[2], col1[3]
  local v1, v2, v3 = col2[1], col2[2], col2[3]
  local w1, w2, w3 = col3[1], col3[2], col3[3]
  for n, color in ipairs({ m.X_COLOR, m.Y_COLOR, m.Z_COLOR }) do col1[n]:set_color(color) end
  for n = 1, 3 do col2[n]:set_color(C.V_COLOR); col3[n]:set_color(C.W_COLOR) end
  local det_text = m.get_det_text(matrix)
  local equals = m.Tex('=')
  local times = m.Tex('\\times')
  local equation = m.VGroup(v, times, w, equals, m.VGroup(det_text, matrix))
  equation:arrange(m.RIGHT, 0.25)

  scene:add(v, times, w)
  scene:wait()
  scene:play(m.Write(matrix:get_brackets()))
  scene:section('Columns v and w', { source = 25 })
  for _, pair in ipairs({ { col2, v }, { col3, w } }) do
    local col, vect = pair[1], pair[2]
    local anims = {}
    for n, e in ipairs(col) do
      local target = e:copy()
      e:move_to(vect:get_entries()[n])
      anims[#anims + 1] = m.Transform(e, target, { path_arc = -math.pi / 2 })
    end
    scene:play(unpack(anims))
    scene:wait(2)
  end
  scene:section('i-hat, j-hat, k-hat', { source = 33 })
  for _, entry in ipairs(col1) do scene:play(m.Write(entry)) end
  scene:wait(2)
  scene:section('Its determinant', { source = 43 })
  scene:play(m.Write(equals), m.Write(det_text))
  scene:wait()

  local disclaimer = m.TexText('$^*$ See “Note on conventions” in description')
  disclaimer:scale(0.7):set_color(m.RED)
  disclaimer:next_to(equation, m.DOWN)
  scene:play(m.FadeIn(disclaimer))
  scene:wait()
  scene:play(m.FadeOut(disclaimer))

  local col1_group = m.VGroup(i, j, k)
  local circle = m.Circle()
  circle:stretch_to_fit_height(col1_group:get_height() + 1)
  circle:stretch_to_fit_width(col1_group:get_width() + 1)
  circle:move_to(col1_group)
  local randy = m.Randolph({ height = 2.4 })
  randy:to_corner(m.DL)
  scene:play(m.FadeIn(randy))
  randy:change_mode('confused')
  scene:play(m.Create(circle), m.ApplyMethod(randy, function(r) r:look_at(circle) end))
  scene:play(m.ApplyMethod(randy, function(r) r:look(m.RIGHT) end))
  scene:wait()
  scene:play(m.FadeOut(circle))

  scene:play(
    m.ApplyMethod(equation, function(e) e:scale(0.8):to_corner(m.UL) end),
    m.ApplyMethod(randy, function(r) r:change_mode('plain'):look(m.UR) end)
  )

  -- The three terms laid out first, so the row fits the frame.
  local quints = { { i, v2, w3, v3, w2 }, { j, v3, w1, v1, w3 }, { k, v1, w2, v2, w1 } }
  local row, terms = m.VGroup(), {}
  for n, quint in ipairs(quints) do
    local t = {}
    for q, mob in ipairs(quint) do t[q] = mob:copy() end
    t[1]:scale(1 / 0.8)
    local lp, minus, rp = m.Tex('('), m.Tex('-'), m.Tex(')')
    local syms = m.VGroup(lp, minus, rp)
    local term = m.VGroup(t[1], lp, t[2], t[3], minus, t[4], t[5], rp)
    term:arrange(m.RIGHT, 0.12)
    if n > 1 then
      local plus = m.Tex('+')
      syms:add(plus)
      plus:next_to(term, m.LEFT, 0.12)
      term:add_to_back(plus)
    end
    row:add(term)
    terms[n] = { t = t, syms = syms, parens = m.VGroup(lp, rp) }
  end
  row:arrange(m.RIGHT, 0.15)
  if row:get_width() > 13 then row:set_width(13) end
  row:next_to(equation, m.DOWN, m.LARGE_BUFF, m.LEFT)
  row:shift_onto_screen()

  scene:section('Chug along', { source = 48 })
  for n, quint in ipairs(quints) do
    local grow = {}
    for _, mob in ipairs(quint) do
      mob:save_state()
      grow[#grow + 1] = m.ApplyMethod(mob, function(c) c:scale(1.2) end)
    end
    scene:play(unpack(grow))
    scene:wait()
    local anims = {}
    for q, mob in ipairs(quint) do
      anims[#anims + 1] = m.TransformFromCopy(mob, terms[n].t[q])
      anims[#anims + 1] = m.Restore(mob)
    end
    anims[#anims + 1] = m.Write(terms[n].syms)
    anims[#anims + 1] = { run_time = 2 }
    scene:play(unpack(anims))
    scene:wait()
  end
  scene:wait()
  randy:change_mode('pondering')
  scene:section('Some number', { source = 59 })
  for n = 1, 3 do
    local brace = m.Brace(terms[n].parens)
    local text = m.TexText('Some number')
    text:set_width(brace:get_width())
    text:next_to(brace, m.DOWN, m.SMALL_BUFF)
    scene:play(m.GrowFromCenter(brace), m.Write(text, { run_time = 2 }))
  end
  scene:wait()
end
