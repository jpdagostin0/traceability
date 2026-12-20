-- OutlineThreeFacts, first part: from a matrix straight to its eigenvalues;
-- fact 1, the trace is the sum of the eigenvalues, so the means match.
-- The scene goes on in parts 10, 12 and 14 around the cutaways.
--
-- Adapted from 3Blue1Brown's "A quick trick for computing eigenvalues"
-- (_2021/quick_eigen.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local function bracket_call(name, inner)
  local word = m.Tex('\\text{' .. name .. '}', { font_size = 60 })
  local h = inner:get_height()
  local lp, rp = m.Tex('\\Big('), m.Tex('\\Big)')
  lp:stretch_to_fit_height(h)
  rp:stretch_to_fit_height(h)
  local g = m.VGroup(word, lp, inner, rp)
  g:arrange(m.RIGHT, m.SMALL_BUFF)
  return g
end

return function(scene, ctx)
  C.start(scene, 'Three facts for a quick trick', 115)
  local A, B = C.COL_COLORS[1], C.COL_COLORS[2]
  local mat = m.Matrix({ { 'a', 'b' }, { 'c', 'd' } }, { v_buff = 0.8, h_buff = 0.8 })
  mat:set_column_colors(A, B)
  local lambdas = m.Tex(C.L1, '\\,,\\,', C.L2)
  local arrow = m.Vector(1.5 * m.RIGHT)
  local group = m.VGroup(mat, arrow, lambdas)
  group:arrange(m.RIGHT)
  local arrow_label = m.Text('Quick?', { font_size = 24 })
  arrow_label:next_to(arrow, m.UP, 0)

  scene:add(mat)
  local movers = {}
  for _, i in ipairs({ 1, 3 }) do
    local copies = {}
    for _, e in ipairs(mat:get_entries().submobjects) do copies[#copies + 1] = m.Transform(e:copy(), lambdas[i]) end
    copies[#copies + 1] = { lag_ratio = 0 }
    movers[#movers + 1] = m.AnimationGroup(unpack(copies))
  end
  movers[#movers + 1] = { lag_ratio = 0.3 }
  scene:play(m.GrowArrow(arrow), m.Write(arrow_label, { run_time = 1 }), m.LaggedStart(unpack(movers)),
    m.FadeIn(lambdas[2]))
  scene:clear()
  scene:add(group, arrow_label)
  scene:wait()

  -- Three steps
  local indices = m.VGroup()
  for i = 1, 3 do indices:add(m.Text(i .. ')', { font_size = 48, color = m.GREY_B })) end
  indices:arrange(m.DOWN, 2, { aligned_edge = m.LEFT })
  indices:to_edge(m.LEFT)
  group:generate_target()
  group.target[2]:rotate(-90 * m.DEGREES)
  group.target[2]:scale(0.5)
  group.target:arrange(m.DOWN)
  group.target:to_corner(m.DR)
  scene:play(m.LaggedStartMap(m.FadeIn, indices, { lag_ratio = 0.3 }), m.FadeOut(arrow_label), m.MoveToTarget(group))
  scene:wait()

  scene:section('Fact 1: the trace is the sum of the eigenvalues', { source = 123 })
  local tr_mat = mat:copy()
  local tr = bracket_call('tr', tr_mat)
  tr:scale(0.8)
  tr:next_to(indices[1], m.RIGHT, m.MED_LARGE_BUFF)
  local e = tr_mat:get_entries().submobjects
  local tr_rects = m.VGroup(m.SurroundingRectangle(e[1]), m.SurroundingRectangle(e[4]))
  tr_rects:set_color(m.BLUE_C)
  local tr_rhs = C.row({ '=', C.tc(A, 'a'), '+', C.tc(B, 'd'), '=', C.L1 .. ' + ' .. C.L2 }, 0.1, { font_size = 40 })
  tr_rhs:next_to(tr, m.RIGHT)
  local moving = tr_rects:copy()
  moving:generate_target()
  moving.target[1]:move_to(tr_rhs[2])
  moving.target[2]:move_to(tr_rhs[4])
  scene:play(m.TransformFromCopy(mat, tr_mat), m.Write(m.VGroup(tr[1], tr[2], tr[4])))
  scene:play(m.LaggedStartMap(m.ShowCreation, tr_rects))
  tr:add(tr_rects)
  scene:play(m.MoveToTarget(moving), m.TransformFromCopy(e[1], tr_rhs[2]), m.TransformFromCopy(e[4], tr_rhs[4]),
    m.FadeIn(m.VGroup(tr_rhs[1], tr_rhs[3], tr_rhs[5])))
  scene:play(m.FadeOut(moving))
  scene:wait()
  scene:play(m.TransformFromCopy(lambdas, tr_rhs[6]))
  scene:wait()

  scene:section('The mean of the eigenvalues', { source = 131 })
  local half = m.Tex('{1 \\over 2}', { display = true, font_size = 40 })
  half:move_to(tr, m.LEFT)
  tr:generate_target()
  tr.target:next_to(half, m.RIGHT, m.SMALL_BUFF)
  local new_tr_rhs = m.Tex('= {' .. C.tc(A, 'a') .. ' + ' .. C.tc(B, 'd') .. ' \\over 2} = {' .. C.L1 .. ' + '
    .. C.L2 .. ' \\over 2}', { display = true, font_size = 40 })
  new_tr_rhs:next_to(tr.target, m.RIGHT)
  scene:play(m.GrowFromCenter(half), m.MoveToTarget(tr), m.ReplacementTransform(tr_rhs, new_tr_rhs))
  scene:wait()

  ctx.otf = { mat = mat, lambdas = lambdas, group = group, indices = indices, tr = tr, half = half,
    tr_rhs = new_tr_rhs, bracket_call = bracket_call }
  ctx.otf.saved = C.stash(scene)
end
