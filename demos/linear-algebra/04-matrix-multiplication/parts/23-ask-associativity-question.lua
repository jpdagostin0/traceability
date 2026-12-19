-- AskAssociativityQuestion: (AB)C = A(BC) ???, then with full matrices.
--
-- Adapted from 3Blue1Brown's "Matrix multiplication as composition"
-- (_2016/eola/chapter4.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local function glyphs(list)
  local g = m.VGroup()
  for _, s in ipairs(list) do g:add(s == '' and m.VectorizedPoint() or m.Tex(s)) end
  g:arrange(m.RIGHT, 0.1)
  return g
end

local function move_matrix_parentheses(scene, morty, matrices)
  local m1, m2, m3 = matrices[1], matrices[2], matrices[3]
  local function paren(s)
    local p = m.Tex(s)
    p:set_height(1.2 * m1:get_height())
    return p
  end
  local lp, rp = paren('('), paren(')')
  local state1 = m.VGroup(m.VectorizedPoint(m1:get_left()), m1, m2, m.VectorizedPoint(m2:get_right()), m3)
  local state2 = m.VGroup(lp:copy(), m1:copy(), m2:copy(), rp:copy(), m3:copy())
  state2:arrange(m.RIGHT, 0.1):move_to(state1)
  local s3 = m.VGroup(m1:copy(), lp:copy(), m2:copy(), m3:copy(), rp:copy())
  s3:arrange(m.RIGHT, 0.1):move_to(state1)
  local state3 = m.VGroup(s3[2], s3[1], s3[3], s3[5], s3[4])

  scene:play(m.ApplyMethod(morty, function(c) c:change_mode('angry') end))
  for _, state in ipairs({ state2, state3 }) do
    scene:play(m.Transform(state1, state))
    scene:wait()
  end
  scene:play(m.ApplyMethod(morty, function(c) c:change_mode('confused') end))
  scene:wait()
end

return function(scene)
  scene:section('Associativity', { source = 501 })
  scene:clear()
  local morty = m.Mortimer()
  morty:scale(0.8)
  morty:to_corner(m.DR)
  morty:shift(m.LEFT * 0.5)
  local title = m.TexText('Associativity:')
  title:to_corner(m.UL)

  local lhs = glyphs({ '(', 'A', 'B', ')', 'C' })
  local rhs_order = glyphs({ 'A', '(', 'B', 'C', ')' })
  local rhs = m.VGroup(rhs_order[2], rhs_order[1], rhs_order[3], rhs_order[5], rhs_order[4])
  local start = glyphs({ '', 'A', 'B', '', 'C' })
  local eq = m.Tex('=')
  local q_marks = m.TexText('???')
  q_marks:set_color_by_gradient(m.TEAL_B, m.TEAL_D)
  q_marks:next_to(eq, m.UP)
  lhs:next_to(eq, m.LEFT)
  rhs_order:next_to(eq, m.RIGHT)
  start:move_to(lhs)

  scene:add(morty, title)
  scene:wait()
  scene:play(m.Blink(morty))
  scene:play(m.Write(start))
  scene:wait()
  scene:play(m.Transform(start, lhs))
  scene:wait()
  scene:play(m.Transform(lhs, rhs, { path_arc = -math.pi }), m.Write(eq))
  scene:play(m.Write(q_marks))
  scene:play(m.Blink(morty))
  scene:play(m.ApplyMethod(morty, function(c) c:change_mode('pondering') end))

  -- show_full_matrices
  scene:section('Numerically', { source = 528 })
  local everything = m.VGroup(start, lhs, eq, q_marks)
  local matrices = m.VGroup()
  for _, letters in ipairs({ 'abcd', 'efgh', 'ijkl' }) do
    matrices:add(m.Matrix({ { letters:sub(1, 1), letters:sub(2, 2) }, { letters:sub(3, 3), letters:sub(4, 4) } }))
  end
  matrices:arrange(m.RIGHT)
  scene:play(everything:animate():to_edge(m.UP))
  for k, letter in ipairs({ start[2], start[3], start[5] }) do
    local copy = letter:copy()
    scene:play(m.Transform(copy, matrices[k], { lag_ratio = 0.5 }))
    scene:remove(copy)
    scene:add(matrices[k])
  end
  scene:wait()
  move_matrix_parentheses(scene, morty, { matrices[1], matrices[2], matrices[3] })
end
