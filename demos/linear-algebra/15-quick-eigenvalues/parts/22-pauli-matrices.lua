-- PauliMatrices: the three Pauli spin matrices; every diagonal has mean 0
-- and every determinant is -1, so all their eigenvalues are +-1.
--
-- Adapted from 3Blue1Brown's "A quick trick for computing eigenvalues"
-- (_2021/quick_eigen.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

--- Small x, y, z axes seen from above and in front (manim rotates 3D axes
--- 20 degrees about OUT, then 70 about LEFT); flattened onto the plane.
local function small_axes()
  local axes = m.VGroup()
  local labels = m.VGroup()
  for i, e in ipairs({ m.vec(1, 0, 0), m.vec(0, 1, 0), m.vec(0, 0, 1) }) do
    axes:add(m.Line(e * -2, e * 2, { stroke_width = 2 }))
  end
  local function turn(mob)
    mob:rotate(20 * m.DEGREES, { axis = m.OUT, about_point = m.ORIGIN })
    mob:rotate(70 * m.DEGREES, { axis = m.LEFT, about_point = m.ORIGIN })
    return mob:apply_function(function(p) return m.vec(p[1], p[2], 0) end)
  end
  turn(axes)
  for i, ch in ipairs({ 'x', 'y', 'z' }) do
    local label = m.Tex(ch, { font_size = 24 })
    label:next_to(axes[i]:get_end(), ({ m.RIGHT, m.UP, m.UP })[i], m.SMALL_BUFF)
    labels:add(label)
  end
  local g = m.VGroup(axes, labels)
  g.axes, g.labels = axes, labels
  return g
end

return function(scene, ctx)
  C.start(scene, 'The Pauli spin matrices', 409)
  local lhss, matrices = C.pauli_lhss_and_matrices()
  scene:add(lhss)
  scene:play(m.LaggedStartMap(m.FadeIn, matrices, { lag_ratio = 0.3, run_time = 2 }))
  scene:wait()
  local title = m.Text('Pauli spin matrices')
  title:next_to(m.VGroup(lhss, matrices), m.RIGHT, 1.25)
  scene:play(m.Write(title, { run_time = 2 }))
  scene:wait()

  local axes_copies = m.VGroup()
  local dirs = { { m.UP, m.DOWN }, { m.LEFT, m.RIGHT }, { m.RIGHT, m.RIGHT } }
  for i = 1, 3 do
    local ac = small_axes()
    local scale = 1.7 / ac:get_height()
    ac:scale(scale, { about_point = m.ORIGIN })
    ac.labels:set_color(m.GREY_C)
    ac.labels[i]:set_color(C.PAULI_COLORS[i])
    local axis = ac.axes[i]
    local s, e = axis:get_start(), axis:get_end()
    local o = (s + e) * 0.5
    for k, sign in ipairs({ 1, -1 }) do
      local tip = o + (e - o) * sign
      local vec = m.Arrow(o, tip, { buff = 0.05, color = C.PAULI_COLORS[i], stroke_width = 4, tip_length = 0.15 })
      local tex = m.Tex(sign > 0 and '+1' or '-1', { font_size = 24 })
      tex:next_to(vec:get_end(), dirs[i][k], 0.05)
      ac:add(vec, tex)
    end
    ac:next_to(matrices[i], m.RIGHT, m.LARGE_BUFF)
    axes_copies:add(ac)
  end
  scene:play(m.FadeOut(title), m.Write(axes_copies[1]))
  scene:wait()
  scene:play(m.TransformFromCopy(axes_copies[1], axes_copies[2]))
  scene:wait()
  scene:play(m.TransformFromCopy(axes_copies[2], axes_copies[3]))
  scene:wait()
  scene:play(m.LaggedStartMap(m.FadeOut, axes_copies, { lag_ratio = 0.3, run_time = 1 }))

  scene:section('Every mean is zero', { source = 432 })
  local means_rects = m.VGroup()
  local mean_eqs = m.VGroup()
  local forms = m.VGroup()
  local simple_forms = m.VGroup()
  local zero = C.tc(C.MEAN_COLOR, '0')
  for i = 1, 3 do
    means_rects:add(C.get_diag_rects(matrices[i]))
    local me = C.row({ C.M, '=', '0' })
    me:next_to(matrices[i], m.RIGHT, m.MED_LARGE_BUFF)
    mean_eqs:add(me)
    local form = m.Tex(zero .. ' \\pm \\sqrt{\\,' .. zero .. '^2 - ' .. C.P .. '}')
    form:next_to(matrices[i], m.RIGHT)
    form:to_edge(m.RIGHT)
    forms:add(form)
    local sf = m.Tex('\\pm \\sqrt{-' .. C.P .. '}')
    sf:move_to(form, m.LEFT)
    simple_forms:add(sf)
  end
  for i = 1, 3 do
    scene:play(m.FadeIn(means_rects[i]), m.Write(m.VGroup(mean_eqs[i][1], mean_eqs[i][2]), { run_time = 1 }))
    scene:play(m.TransformFromCopy(means_rects[i], mean_eqs[i][3], { run_time = 0.7 }))
  end
  scene:wait()
  scene:play(m.LaggedStart(m.FadeIn(forms[1]), m.FadeIn(forms[2]), m.FadeIn(forms[3]), { lag_ratio = 0.2 }))
  scene:wait()
  scene:play(m.LaggedStart(m.ReplacementTransform(forms[1], simple_forms[1]),
    m.ReplacementTransform(forms[2], simple_forms[2]), m.ReplacementTransform(forms[3], simple_forms[3])))
  scene:wait()

  scene:section('Every determinant is -1', { source = 445 })
  local prod_eqs = m.VGroup()
  for i = 1, 3 do
    local pe = C.row({ C.P, '=', '-1' })
    pe:next_to(matrices[i], m.RIGHT, m.MED_LARGE_BUFF)
    pe:shift(0.5 * m.DOWN)
    prod_eqs:add(pe)
  end
  scene:play(mean_eqs:animate():shift(0.5 * m.UP),
    m.LaggedStart(m.FadeIn(m.VGroup(prod_eqs[1][1], prod_eqs[1][2])), m.FadeIn(m.VGroup(prod_eqs[2][1], prod_eqs[2][2])),
      m.FadeIn(m.VGroup(prod_eqs[3][1], prod_eqs[3][2]))),
    m.FadeOut(means_rects))
  scene:play(m.LaggedStart(C.det_path_anim(matrices[1]), C.det_path_anim(matrices[2]), C.det_path_anim(matrices[3]),
    { lag_ratio = 0.2 }))
  for i = 1, 3 do
    local r1 = C.get_diag_rects(matrices[i], m.YELLOW)
    local r2 = C.get_diag_rects(matrices[i], m.YELLOW, true)
    scene:play(m.FadeIn(r1))
    scene:play(m.FadeOut(r1), m.FadeIn(r2), m.FadeIn(prod_eqs[i][3]))
    scene:play(m.FadeOut(r2))
    scene:wait(0.5)
  end
  local final_forms = m.VGroup()
  local slides = {}
  for i = 1, 3 do
    local ff = m.Tex('= \\pm 1')
    ff:move_to(simple_forms[i]:get_center(), m.LEFT)
    final_forms:add(ff)
    local target = simple_forms[i]:copy()
    target:next_to(ff, m.LEFT)
    slides[i] = m.Transform(simple_forms[i], target)
  end
  scene:play(m.LaggedStart(m.FadeTransform(prod_eqs[1][3]:copy(), final_forms[1]),
    m.FadeTransform(prod_eqs[2][3]:copy(), final_forms[2]), m.FadeTransform(prod_eqs[3][3]:copy(), final_forms[3]),
    { lag_ratio = 0.3 }), m.LaggedStart(slides[1], slides[2], slides[3]))
  scene:wait()

  scene:section('Spin along x, y and z', { source = 470 })
  axes_copies:shift(2 * m.RIGHT)
  scene:play(m.FadeOut(simple_forms), m.FadeOut(final_forms), m.FadeIn(axes_copies[1]))
  scene:play(m.FadeIn(axes_copies[2]))
  scene:play(m.FadeIn(axes_copies[3]))
  scene:wait()
end
