-- IntegrateComplexExponential: for complex s, e^{-st} spirals through the
-- complex plane. The integral over [n, n + 1] is the average (centre of mass)
-- of that stretch, an arrow; added tip to tail the arrows spiral into the
-- integral from 0 to infinity. Its size plotted over the s-plane makes a
-- graph that, coloured by direction, is 1/s; beyond Re(s) > 0 the integral
-- diverges, but 1/s carries on: the start of analytic continuation.
-- SetSToMinus1 (s = -1 gives 1/(-1) = -1) closes it.
--
-- Adapted from 3Blue1Brown's "But what is a Laplace Transform?" (_2025/laplace/integration.py, main_equations.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local L = require 'parts.laplace'
local ctx = require 'parts.ctx'

return function(scene)
  scene:section('The complex case', { source = 839 })
  scene:clear()
  L.flat(scene)
  local ct = L.ComplexTracker(0.2, 1)
  local T = m.ValueTracker(0)
  local F = L.ONE
  -- The s-plane (world) and where its origin is (it moves to the centre for
  -- the 3D plot).
  local s_move = m.ValueTracker(0)
  local s_home, s_center = m.vec(-3.61, -0.5, 0), m.vec(0, 0, 0)
  local s_plane = L.plane({ -2, 2 }, { -2, 2 }, { width = 6, font_size = 16 })
  s_plane:move_to(s_home)
  local SP = L.frame_plane(function()
    local a = s_move:get_value()
    return s_home + (s_center - s_home) * a
  end, 1.5)
  local s_dot, s_label = L.s_dot_and_label(SP, ct, { font_size = 28, hide_zero = false })
  local s_name = L.tex('{s}', { font_size = 72 }):next_to(s_plane, m.UP)
  -- The output planes on the right, fixed in frame: one big plane first, then
  -- a small upper one (same unit) and the integral's plane below.
  local up = m.ValueTracker(0)
  local big_c, lil_c = m.vec(3.39, -0.5, 0), m.vec(4.14, 1.5, 0)
  local EP = L.frame_plane(function()
    local a = up:get_value()
    return big_c + (lil_c - big_c) * a
  end, 1.5)
  local exp_plane = L.exp_plane({ -2, 2 }, 6):move_to(big_c)
  L.add_labels(exp_plane, 16)
  exp_plane:fix_in_frame()
  local exp_label = L.tex('e^{-{s}{t}}', { font_size = 60 }):next_to(exp_plane, m.UP):fix_in_frame()
  local out = L.redraw(function()
    local sr, si = ct.get()
    local t = T:get_value()
    local x, y = L.cexp(-sr * t, -si * t)
    local p = EP:n2p(x, y)
    local lab = L.tex(string.format('e^{-{s} \\cdot {\\textcolor{%s}{%.2f}}}', L.T_HEX, t), { font_size = 30 })
    lab:next_to(p, m.DR, 0.08)
    return m.VGroup(m.Dot(p, { radius = 0.07, color = m.GREEN }), lab)
  end, true)
  local path = L.redraw(function()
    local sr, si = ct.get()
    return L.exp_path(EP, -sr, -si, 0, math.max(0.01, T:get_value()), { per_unit = 10 })
  end, true)
  scene:add(s_plane, s_name, s_dot, s_label, exp_plane, exp_label, path, out)
  scene:play(m.ChangeValue(T, 20, { rate_func = m.linear }), { run_time = 10 })
  scene:play(ct.to(0.2, -1, { rate_func = m.there_and_back, run_time = 6 }))
  scene:play(ct.to(-0.2, 1, { rate_func = m.there_and_back, run_time = 6 }))
  scene:remove(path)
  local ghost = L.exp_path(EP, -0.2, -1, 0, 20, { per_unit = 10, opacity = 0.4 }):fix_in_frame()
  scene:add(ghost)
  T:set_value(0)
  scene:wait()

  -- The interval [0, 1]: average of the outputs.
  scene:section('Average over [0, 1]', { source = 862 })
  local sr, si = 0.2, 1
  local function subpath(n, color, width)
    return L.exp_path(EP, -sr, -si, n, n + 1, { color = color, stroke_width = width or 3 }):fix_in_frame()
  end
  local int0 = L.tex('\\int_0^1 e^{-{s}t} dt', { font_size = 40 })
  int0:next_to(EP:n2p(1, 0), m.UP, m.MED_SMALL_BUFF):fix_in_frame()
  local sub0 = subpath(0, L.STAGGERED[1])
  local samples = m.VGroup()
  for k = 0, 19 do
    local x, y = L.cexp(-sr * k / 19, -si * k / 19)
    samples:add(m.Dot(EP:n2p(x, y), { radius = 0.05, color = m.RED }))
  end
  samples:fix_in_frame()
  local mx, my = F.mean(0, 1, sr, si)
  local avg_dot = m.Dot(EP:n2p(mx, my), { radius = 0.07, color = m.RED }):fix_in_frame()
  local avg0 = L.arrow(EP, 0, 0, mx, my, { stroke_width = 5, tip_length = 0.2 }):fix_in_frame()
  scene:play(m.FadeIn(int0, { shift = 0.25 * m.UP }))
  scene:play(m.ChangeValue(T, 1, { rate_func = m.linear }), m.Create(sub0, { rate_func = m.linear }), { run_time = 2 })
  scene:wait()
  scene:play(m.LaggedStartMap(m.FadeIn, samples, { lag_ratio = 0.05 }))
  scene:wait()
  scene:play(m.ReplacementTransform(samples, avg_dot))
  scene:wait()
  scene:play(m.GrowArrow(avg0), int0:animate():scale(0.7):next_to(avg0:get_center(), m.UR, m.SMALL_BUFF))
  scene:play(m.FadeOut(avg_dot))
  scene:wait()

  -- The integral's own plane, and the next arrows.
  scene:section('Add the next average', { source = 881 })
  local lil = L.exp_plane({ -1, 1 }, 3):move_to(lil_c):fix_in_frame()
  local IPc = m.vec(4.14, -2.0, 0)
  local int_plane = L.exp_plane({ -2, 2 }, 3):move_to(IPc)
  L.add_labels(int_plane, 12)
  int_plane:fix_in_frame()
  local IP = L.frame_plane(function() return IPc end, 0.75)
  local int_label = L.tex('\\int_0^\\infty e^{-{s}{t}} dt', { font_size = 40 })
  int_label:next_to(int_plane, m.LEFT, 0.2, m.UP):fix_in_frame()
  local lower0 = L.arrow(IP, 0, 0, mx, my, { color = L.STAGGERED[1], stroke_width = 3, tip_length = 0.12 }):fix_in_frame()
  local shift = lil_c - big_c
  scene:play(m.FadeOut(exp_plane), m.FadeIn(lil), m.ChangeValue(up, 1),
    m.VGroup(ghost, sub0, avg0):animate():shift(shift), int0:animate():scale(0.5):move_to(IP:n2p(mx / 2, my / 2) + m.vec(0.4, 0.3, 0)),
    m.TransformFromCopy(avg0, lower0), m.FadeIn(int_plane), m.FadeIn(int_label),
    exp_label:animate():next_to(lil, m.LEFT, nil, m.UP))
  scene:wait()
  local avgs, lowers, subs = m.VGroup(avg0), m.VGroup(lower0), m.VGroup(sub0)
  local x, y = mx, my
  for n = 1, 19 do
    local dx, dy = F.mean(n, n + 1, sr, si)
    local sub = subpath(n, L.STAGGERED[n % 2 + 1], 3)
    local av = L.arrow(EP, 0, 0, dx, dy, { stroke_width = 4, tip_length = 0.15 }):fix_in_frame()
    local lo = L.arrow(IP, x, y, x + dx, y + dy, { color = L.STAGGERED[n % 2 + 1], stroke_width = 3,
      tip_length = math.min(0.12, 0.4 * 0.75 * L.cabs(dx, dy)) }):fix_in_frame()
    if n <= 4 then
      local pts = m.VGroup()
      for k = 0, 19 do
        local px, py = L.cexp(-sr * (n + k / 19), -si * (n + k / 19))
        pts:add(m.Dot(EP:n2p(px, py), { radius = 0.04, color = m.RED }))
      end
      pts:fix_in_frame()
      scene:play(m.ChangeValue(T, n + 1, { rate_func = m.linear }), m.Create(sub, { rate_func = m.linear }),
        m.LaggedStartMap(m.FadeIn, pts, { lag_ratio = 0.05 }), { run_time = 2 })
      scene:play(avgs[avgs:len()]:animate():set_opacity(0.5), m.GrowArrow(av),
        m.Transform(pts, m.Dot(EP:n2p(dx, dy), { radius = 0.05, color = m.RED }):fix_in_frame()))
      local it = L.tex(string.format('\\int_%d^{%d} e^{-{s}t} dt', n, n + 1), { font_size = 30 - 4 * n })
      it:move_to(IP:n2p(x + dx / 2, y + dy / 2) + m.vec(-dy, dx, 0) * (0.4 / math.max(0.05, L.cabs(dx, dy)))):fix_in_frame()
      scene:play(m.FadeOut(pts), m.TransformFromCopy(av, lo), m.FadeIn(it))
    else
      scene:play(m.Create(sub, { rate_func = m.linear }), m.ChangeValue(T, n + 1, { rate_func = m.linear }), m.FadeIn(av),
        avgs[avgs:len()]:animate():set_opacity(0.25), m.FadeIn(lo), { run_time = n > 5 and 0.5 or 1 })
    end
    if n == 5 then scene:section('And again, and again', { source = 904 }) end
    avgs:add(av)
    lowers:add(lo)
    subs:add(sub)
    x, y = x + dx, y + dy
  end

  -- The whole integral: the limit 1/s.
  scene:section('The limit is the integral', { source = 912 })
  local ir, ii = L.cdiv(1, 0, sr, si)
  local int_dot = L.redraw(function()
    local a, b = L.cdiv(1, 0, ct.get())
    return m.Dot(IP:n2p(a, b), { radius = 0.06, color = m.MAROON_B })
  end, true)
  local rect = m.SurroundingRectangle(int_label, { color = m.YELLOW, stroke_width = 2 }):fix_in_frame()
  scene:remove(out)
  scene:play(m.FadeOut(avgs), m.FadeOut(int0))
  scene:play(m.Create(rect))
  scene:wait()
  scene:add(int_dot)
  scene:play(L.surround(rect, m.Dot(IP:n2p(ir, ii)), { buff = 0.05 }))
  scene:play(m.FadeOut(rect))
  scene:wait()

  -- Make it dynamic: move s around.
  scene:section('Move s around', { source = 923 })
  local dyn_path = L.redraw(function()
    local a, b = ct.get()
    local g = m.VGroup()
    for n = 0, 39 do
      g:add(L.exp_path(EP, -a, -b, n, n + 1, { color = L.STAGGERED[n % 2 + 1], stroke_width = 3, samples = 8 }))
    end
    return g
  end, true)
  local dyn_sum = L.redraw(function()
    local a, b = ct.get()
    return (L.vector_sum(IP, F, a, b, 40, { stroke_width = 2 }))
  end, true)
  scene:play(m.ShowCreationThenDestruction(m.SurroundingRectangle(m.VGroup(s_label, s_dot), { color = m.YELLOW }):copy(), { run_time = 2 }))
  scene:remove(ghost, subs, lowers)
  scene:add(dyn_path, dyn_sum)
  scene:play(ct.to(0.2, -1, { run_time = 6 }))
  scene:section('Sanity check: s = 1', { source = 931 })
  scene:play(ct.to(1, 0, { run_time = 4 }))
  local srect = m.SurroundingRectangle(m.Dot(SP:n2p(1, 0)), { color = m.YELLOW, stroke_width = 2 })
  scene:play(m.Create(srect))
  scene:play(m.FadeOut(srect), m.ShowCreationThenDestruction(m.SurroundingRectangle(m.Dot(IP:n2p(1, 0)), { color = m.YELLOW }):fix_in_frame()))
  scene:section('This should make sense', { source = 944 })
  scene:wait(2.5)
  scene:section('As the area said', { source = 945 })
  scene:wait(3)
  scene:section('s toward 0', { source = 953 })
  scene:play(ct.to(0.1, 0, { run_time = 8, rate_func = function(t) return 1 - (1 - t) ^ 3 end }))
  scene:wait()
  scene:section('Vertically: more cancellation', { source = 963 })
  scene:play(ct.to(0.1, 2, { run_time = 9 }))
  scene:play(ct.to(0.1, -2, { run_time = 4 }))
  scene:play(ct.to(0.2, 1, { run_time = 5 }))

  -- Plot its size above the s-plane.
  scene:section('Plot the magnitude', { source = 981 })
  local int_vect = L.redraw(function()
    local a, b = L.cdiv(1, 0, ct.get())
    local r = L.cabs(a, b)
    if r > 2.6 then a, b = a * 2.6 / r, b * 2.6 / r end
    return L.arrow(IP, 0, 0, a, b, { color = m.WHITE, stroke_width = 4, tip_length = 0.15 })
  end, true)
  local rect2 = m.SurroundingRectangle(int_label, { color = m.YELLOW, stroke_width = 2 }):fix_in_frame()
  scene:play(m.Create(rect2))
  scene:wait()
  scene:play(L.surround(rect2, m.Dot(IP:n2p(ir, ii)), { buff = 0.05 }))
  scene:wait()
  scene:remove(int_dot)
  scene:add(int_vect)
  scene:play(m.FadeOut(rect2))
  scene:wait(3)
  -- To 3D: the s-plane to the centre, the panel at the right edge.
  scene:section('Height above s', { source = 993 })
  local back = m.Rectangle({ width = 5.2, height = 9, fill_color = m.BLACK, fill_opacity = 1, stroke_width = 0 })
    :move_to(m.vec(4.6, 0, 0)):fix_in_frame()
  local v_line = m.DashedLine(m.vec(2.0, -4, 0), m.vec(2.0, 4, 0), { stroke_width = 1 }):fix_in_frame()
  local cap = 6
  local z_line = L.redraw(function()
    local a, b = ct.get()
    local fr, fi = L.cdiv(1, 0, a, b)
    local p = SP:n2p(a, b)
    local top = p + m.vec(0, 0, L.height(L.cabs(fr, fi), 1.5, cap))
    return m.VGroup(m.Line(p, top, { color = m.WHITE, stroke_width = 3 }), m.Dot(top, { radius = 0.08, color = m.TEAL }))
  end)
  local small_exp = exp_label:copy():scale(0.6):next_to(lil, m.RIGHT, 0.1, m.UP):fix_in_frame()
  local small_int = int_label:copy():scale(0.6):next_to(int_plane, m.RIGHT, 0.1, m.UP):fix_in_frame()
  -- The panel is drawn after the 3D world: make room by fading the labels.
  scene:add(back, lil, int_plane, dyn_path, dyn_sum, int_vect)
  scene:play(m.FadeIn(back), m.FadeIn(v_line), m.FadeOut(exp_label), m.FadeOut(int_label), m.ChangeValue(s_move, 1),
    s_plane:animate():move_to(s_center), s_name:animate():next_to(s_plane:copy():move_to(s_center), m.UP),
    m.FadeIn(small_exp), m.FadeIn(small_int), { run_time = 2 })
  scene:add(z_line)
  L.reorient(scene, -3, 68, { 1.43, 0.51, -0.28 }, 6.5, 3)
  L.reorient(scene, 8, 64, { 1.43, 0.51, -0.28 }, 6.5, 3)
  -- Trace the graph as s sweeps.
  local traces = m.VGroup()
  scene:add(traces)
  local function sweep(a1, b1, run_time, camera)
    local a0, b0 = ct.get()
    local curve = m.ParametricCurve(function(u)
      local w = m.smooth(u)
      local a, b = a0 + (a1 - a0) * w, b0 + (b1 - b0) * w
      local fr, fi = L.cdiv(1, 0, a, b)
      return SP:n2p(a, b) + m.vec(0, 0, L.height(L.cabs(fr, fi), 1.5, cap))
    end, { t_range = { 0, 1 }, samples = 60, color = m.TEAL, stroke_width = 2 })
    traces:add(curve)
    local anims = { ct.to(a1, b1, { run_time = run_time }), m.Create(curve, { rate_func = m.linear }) }
    if camera then
      L.reorient(scene, camera[1], camera[2], camera[3], camera[4], run_time, anims)
    else
      anims[#anims + 1] = { run_time = run_time }
      scene:play(unpack(anims))
    end
  end
  scene:section('Spiraling means smaller', { source = 1003 })
  sweep(0.2, -2, 8.5, { 25, 87, { 3.18 - 3, 1.73 - 1, 2.63 }, 11.08 })
  sweep(0.4, -2, 0.6)
  sweep(0.4, 2, 5, { 44, 81, { 0.16, 0.71, 2.63 }, 11.08 })
  sweep(0.6, 2, 0.6)
  sweep(0.6, -2, 5, { 66, 89, { 0.31, 1.07, 2.96 }, 9.69 })
  sweep(0.8, -2, 0.6)
  sweep(0.8, 2, 5)
  sweep(1.0, 2, 0.6)
  sweep(1.0, -2, 5, { 22, 84, { -0.44, 0.53, 1.72 }, 10.14 })

  -- The full graph.
  scene:section('The whole graph', { source = 1034 })
  local graph = m.get_complex_graph(s_plane:copy():move_to(s_center), function(a, b) return L.cdiv(1, 0, a, b) end,
    { min_real = 0, resolution = { 41, 81 }, max_height = cap, mesh_resolution = { 11, 21 }, color_by_phase = false,
      mesh_stroke_style = { color = m.WHITE, width = 0.5, opacity = 0.5 } })
  graph.graph:set_opacity(0.7)
  L.reorient(scene, 34, 74, { -0.98, 0.44, 1.88 }, 9.87, 4, { m.FadeIn(graph), m.FadeOut(traces) })
  L.reorient(scene, 38, 82, { -0.16, 1.62, 4.72 }, 14.21, 6, { ct.to(0.1, -0.1, { run_time = 10 }) })
  scene:play(ct.to(0.5, -0.1, { run_time = 5 }))
  L.reorient(scene, 26, 72, { -0.67, 0.59, 1.91 }, 10.76, 3)
  scene:play(ct.to(0.5, -1, { run_time = 3 }))
  -- Colour by direction.
  scene:section('Colour by direction', { source = 1054 })
  local hue = L.hue_circle(IP:n2p(0, 0), 1.5 * 0.75, 5):fix_in_frame()
  scene:play(m.Create(hue), { run_time = 2 })
  scene:wait()
  local colored = m.get_complex_graph(s_plane:copy():move_to(s_center), function(a, b) return L.cdiv(1, 0, a, b) end,
    { min_real = 0, resolution = { 41, 81 }, max_height = cap, mesh_resolution = { 11, 21 },
      mesh_stroke_style = { color = m.WHITE, width = 0.5, opacity = 0.5 } })
  L.reorient(scene, 29, 72, { -1.21, 0.9, 1.65 }, 11.21, 4, { m.FadeOut(graph), m.FadeIn(colored) })
  scene:play(ct.to(0.5, 1, { run_time = 5 }))
  scene:wait()

  -- Negative real parts: the integral diverges.
  scene:section('Negative real part', { source = 1072 })
  local left_plane = m.Rectangle({ width = 3, height = 6, fill_color = m.RED, fill_opacity = 0.5, stroke_width = 0 })
  left_plane:move_to(s_center + m.vec(-1.5, 0, 0))
  L.reorient(scene, -38, 70, { 0.17, 0.96, -0.36 }, 9.16, 5, { m.FadeOut(hue), m.FadeIn(left_plane) })
  scene:remove(int_vect)
  scene:play(ct.to(-0.5, 0, { run_time = 3 }), m.FadeOut(z_line))
  scene:play(ct.to(-0.1, -1, { run_time = 3 }))
  for k = 1, 4 do
    local a = k / 4
    scene:play(ct.to(-0.1 - 0.3 * math.sin(math.pi * a), -1 + 2 * a, { run_time = 2, rate_func = m.linear }))
  end
  scene:play(ct.to(0, 1, { run_time = 4 }))
  scene:add(z_line)
  scene:wait()
  -- On the boundary: s = i circles forever.
  scene:section('Purely imaginary s', { source = 1104 })
  scene:remove(dyn_path, dyn_sum)
  T:set_value(0)
  local count = m.ValueTracker(0)
  local grow = L.redraw(function()
    local n = count:get_value()
    local g = m.VGroup()
    g:add(L.exp_path(EP, 0, -1, 0, math.max(0.01, n), { color = m.MAROON_B, stroke_width = 3 }))
    g:add((L.vector_sum(IP, F, 0, 1, math.floor(n), { stroke_width = 2 })))
    local x, y = L.cexp(0, -n)
    g:add(m.Dot(EP:n2p(x, y), { radius = 0.07, color = m.GREEN }))
    return g
  end, true)
  scene:add(grow)
  scene:play(left_plane:animate():set_opacity(0.2))
  scene:play(m.ChangeValue(count, 23, { rate_func = m.linear }), { run_time = 23 })
  scene:section('Not hard to make sense of', { source = 1128 })
  scene:wait(2.5)
  scene:remove(grow)
  scene:add(dyn_path, dyn_sum, int_vect)
  scene:section('A little real part converges', { source = 1130 })
  scene:play(ct.to(0.1, 1, { run_time = 2 }), m.FadeOut(left_plane))
  scene:play(m.ShowCreationThenDestruction(m.SurroundingRectangle(int_plane, { color = m.YELLOW }):fix_in_frame()))
  scene:wait()
  scene:play(ct.to(0, 1, { run_time = 5 }))
  scene:wait(3)
  scene:section('Along the imaginary line', { source = 1151 })
  sweep(0, 2, 3)
  sweep(0, 0.1, 3)
  sweep(0, 1, 3)
  scene:play(m.FadeOut(traces))
  -- 1/s.
  scene:section('It equals 1/s', { source = 1161 })
  local eq = L.tex('\\int_0^\\infty e^{-{s}t} dt = \\frac{1}{{s}}', { font_size = 48 })
  eq:to_edge(m.UP):shift(m.LEFT * 2.5):add_background_rectangle({ buff = 0.1, fill_opacity = 0.85 }):fix_in_frame()
  L.reorient(scene, 0, 85, { 2.32, 0.46, 3.69 }, 13.49, 3, { ct.to(0.2, 1, { run_time = 3 }) })
  scene:play(m.Write(eq))
  scene:wait(3)
  scene:section('Check: s = i gives -i', { source = 1179 })
  scene:play(ct.to(0.2, -1, { run_time = 6 }))
  L.reorient(scene, -49, 79, { 3.24, -0.55, -0.13 }, 10.06, 4, { ct.to(0.5, 1, { run_time = 4 }) })
  local i_eq = m.Tex('\\frac{1}{i} = -i'):next_to(eq, m.DOWN, m.MED_LARGE_BUFF, m.RIGHT):fix_in_frame()
  scene:play(ct.to(0, 1, { run_time = 8 }),
    m.ShowCreationThenDestruction(m.SurroundingRectangle(int_plane, { color = m.YELLOW, stroke_width = 5 }):fix_in_frame(),
      { run_time = 3 }))
  scene:play(m.Write(i_eq))
  scene:wait()
  L.reorient(scene, 0, 85, { 2.32, 0.46, 3.69 }, 13.49, 3, { m.FadeOut(i_eq) })
  -- 1/s is defined everywhere.
  scene:section('Defined everywhere', { source = 1202 })
  local erect = m.SurroundingRectangle(eq, { color = m.YELLOW, stroke_width = 2 }):fix_in_frame()
  scene:play(m.Create(erect))
  scene:play(ct.to(1, 1, { run_time = 3 }))
  local extended = m.get_complex_graph(s_plane:copy():move_to(s_center), function(a, b) return L.cdiv(1, 0, a, b) end,
    { resolution = { 81, 81 }, max_height = cap, mesh_resolution = { 21, 21 } })
  scene:section('The plot of 1/s', { source = 1209 })
  -- A student asks about s = 0 (the video's overlay).
  local randy = m.Randolph({ height = 1.6 }):move_to(m.vec(1.4, -2.3, 0))
  local bubble = randy:get_bubble('$s = 0$?', {})
  local asker = m.VGroup(randy, bubble.shape, bubble.content):fix_in_frame()
  L.reorient(scene, -17, 62, { 3.29, -1.4, 3.75 }, 13.87, 5, { m.FadeOut(colored), m.FadeIn(extended), m.FadeOut(erect),
    m.FadeIn(asker, { rate_func = function(t) return m.smooth(math.min(1, 5 * t)) end }) })
  scene:section('The integral diverges on the left', { source = 1217 })
  local red = m.Rectangle({ width = 3, height = 6, fill_color = m.RED, fill_opacity = 0.5, stroke_width = 0 })
  red:move_to(s_center + m.vec(-1.5, 0, 0)):shift(0.01 * m.OUT)
  L.reorient(scene, -36, 79, { 4.71, 0.4, 1.86 }, 15.36, 3, { m.FadeIn(red),
    m.FadeOut(asker, { rate_func = function(t) return m.smooth(math.min(1, 3 * t)) end }) })
  scene:wait(3)
  ctx.complex = { scene_mobjects = scene.mobjects, ct = ct, red = red, extended = extended, eq = eq }

  -- SetSToMinus1: s = -1.
  scene:section('s = -1', { source = 1228 })
  local stash = {}
  for _, mob in ipairs(scene.mobjects) do stash[#stash + 1] = mob end
  ctx.complex.stash = stash
  scene:clear()
  L.flat(scene)
  local m1 = m.Tex('\\frac{1}{\\textcolor{' .. L.S_HEX .. '}{-1}} = \\textcolor{' .. L.S_HEX .. '}{-1}', { font_size = 72 })
  scene:play(m.Write(m1))
  scene:wait(3)
  local wrong = m.Tex('\\int_0^\\infty e^{t} dt \\ne -1', { font_size = 60 }):next_to(m1, m.DOWN, m.LARGE_BUFF)
  scene:play(m.FadeIn(wrong))
  scene:wait(3)
end
