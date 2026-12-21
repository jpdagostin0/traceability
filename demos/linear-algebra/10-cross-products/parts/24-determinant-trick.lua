-- DeterminantTrick: v cross w as the determinant of a matrix with i-hat,
-- j-hat and k-hat in its first column; expanded as if they were numbers it
-- gives some number times each basis vector.
--
-- Adapted from 3Blue1Brown's "Cross products" (_2016/eola/chapter8.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('The determinant trick', { source = 418 })
  scene:clear()
  C.flat(scene)
  local v_terms, w_terms = {}, {}
  for d = 1, 3 do
    v_terms[d] = 'v_' .. d
    w_terms[d] = 'w_' .. d
  end
  local v = m.Matrix(v_terms)
  local w = m.Matrix(w_terms)
  v:set_color(C.V_COLOR)
  w:set_color(C.W_COLOR)
  local basis = { '\\hat{\\imath}', '\\hat{\\jmath}', '\\hat{k}' }
  local rows = {}
  for d = 1, 3 do rows[d] = { basis[d], v_terms[d], w_terms[d] } end
  local matrix = m.Matrix(rows)
  matrix:set_column_colors(m.WHITE, C.V_COLOR, C.W_COLOR)
  local colors = { m.X_COLOR, m.Y_COLOR, m.Z_COLOR }
  local mm = matrix:get_mob_matrix()
  local col1 = m.VGroup(mm[1][1], mm[2][1], mm[3][1])
  local col2 = m.VGroup(mm[1][2], mm[2][2], mm[3][2])
  local col3 = m.VGroup(mm[1][3], mm[2][3], mm[3][3])
  local i, j, k = mm[1][1], mm[2][1], mm[3][1]
  local v1, v2, v3 = mm[1][2], mm[2][2], mm[3][2]
  local w1, w2, w3 = mm[1][3], mm[2][3], mm[3][3]
  for d, entry in ipairs({ i, j, k }) do entry:set_color(colors[d]) end
  local det_text = m.get_det_text(matrix)
  local equals = m.Tex('=')
  local times = m.Tex('\\times')
  local equation = m.VGroup(v, times, w, equals, m.VGroup(det_text, matrix))
  equation:arrange(m.RIGHT)

  scene:add(v, times, w)
  scene:wait()
  scene:play(m.Write(matrix:get_brackets()))
  for _, pair in ipairs({ { col2, v }, { col3, w } }) do
    scene:play(m.TransformFromCopy(pair[2]:get_entries(), pair[1], { path_arc = -math.pi / 2 }))
  end
  for _, entry in ipairs({ i, j, k }) do scene:play(m.Write(entry)) end
  scene:wait()
  scene:play(m.Write(equals), m.Write(det_text))
  scene:wait()
  scene:remove(matrix:get_brackets(), col2, col3, i, j, k)
  scene:add(matrix)

  scene:section('A vector as a matrix entry?', { source = 433 })
  local disclaimer = m.TexText('$^*$ See “Note on conventions” in description')
  disclaimer:scale(0.7)
  disclaimer:set_color(m.RED)
  disclaimer:next_to(equation, m.DOWN)
  scene:play(m.FadeIn(disclaimer))
  scene:wait()
  scene:play(m.FadeOut(disclaimer))

  local circle = m.Circle()
  circle:stretch_to_fit_height(col1:get_height() + 1)
  circle:stretch_to_fit_width(col1:get_width() + 1)
  circle:move_to(col1)
  local randy = m.Randolph({ height = 2 })
  randy:scale(0.9)
  randy:to_corner(m.DL)
  randy:to_edge(m.DOWN, m.SMALL_BUFF)
  scene:play(m.FadeIn(randy))
  randy:change_mode('confused')
  scene:play(m.Create(circle))
  scene:play(randy:animate():look(m.RIGHT))
  scene:wait()
  scene:play(m.FadeOut(circle))

  randy:change_mode('plain')
  scene:play(equation:animate():to_corner(m.UL), randy:animate():look(m.UR))

  scene:section('Compute as if they were numbers', { source = 442 })
  local quints = {
    { i, v2, w3, v3, w2 },
    { j, v3, w1, v1, w3 },
    { k, v1, w2, v2, w1 },
  }
  local last_mob
  local paren_sets = {}
  local built = {}
  local terms = m.VGroup()
  for _, quint in ipairs(quints) do
    local t = {}
    for q, mob in ipairs(quint) do t[q] = mob:copy() end
    local lp, minus, rp = m.Tex('('), m.Tex('-'), m.Tex(')')
    local syms = m.VGroup(lp, minus, rp)
    local term = m.VGroup(t[1], lp, t[2], t[3], minus, t[4], t[5], rp)
    term:arrange(m.RIGHT, 0.12)
    if last_mob then
      local plus = m.Tex('+')
      syms:add(plus)
      plus:next_to(term, m.LEFT, m.MED_SMALL_BUFF / 2)
      term:add_to_back(plus)
      term:next_to(last_mob, m.RIGHT, m.MED_SMALL_BUFF / 2)
    end
    last_mob = term
    terms:add(term)
    built[#built + 1] = { quint = quint, t = t, syms = syms }
    paren_sets[#paren_sets + 1] = m.VGroup(lp, rp)
  end
  -- The sum is wider than the frame at full size (manim's 16:9 frame had
  -- room for it under the equation).
  if terms:get_width() > m.FRAME_WIDTH - 1 then terms:set_width(m.FRAME_WIDTH - 1) end
  terms:next_to(equation, m.DOWN, m.MED_SMALL_BUFF, m.LEFT)
  for _, b in ipairs(built) do
    local quint, t, syms = b.quint, b.t, b.syms
    local saved = {}
    local grow = {}
    for q, mob in ipairs(quint) do
      saved[q] = mob:copy()
      grow[#grow + 1] = mob:animate():scale(1.2)
    end
    scene:play(unpack(grow))
    scene:wait()
    local anims = {}
    for q, mob in ipairs(quint) do
      anims[#anims + 1] = m.TransformFromCopy(mob, t[q])
      anims[#anims + 1] = m.Transform(mob, saved[q])
    end
    anims[#anims + 1] = m.Write(syms)
    anims[#anims + 1] = { run_time = 2 }
    scene:play(unpack(anims))
    scene:wait()
  end
  scene:wait()
  randy:change_mode('pondering')
  scene:play(m.Blink(randy))
  scene:section('Some number times each basis vector', { source = 456 })
  for _, parens in ipairs(paren_sets) do
    local brace = m.Brace(parens)
    local text = m.TexText('Some number')
    text:set_width(brace:get_width())
    text:next_to(brace, m.DOWN, m.SMALL_BUFF)
    scene:play(m.GrowFromCenter(brace), m.Write(text, { run_time = 2 }))
  end
  scene:wait()
end
