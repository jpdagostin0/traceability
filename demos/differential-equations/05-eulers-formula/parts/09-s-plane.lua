-- SPlane (with WriteSPlane): each s in the plane stands for the function
-- e^{st}. s = i circles; s = 2i circles twice as fast, velocity a 90 degree
-- turn of position stretched by 2; s = -0.5 + i splits into decay times
-- rotation and spirals inward; a tour of other values of s.
--
-- Adapted from 3Blue1Brown's "The Physics of Euler's Formula | Laplace
-- Transform Prelude" (_2025/laplace/exponentials.py and
-- prequel_equations.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local P = require 'parts.s_plane'

return function(scene)
  scene:section('The s-plane', { source = 419 })
  C.fresh(scene)
  local st = P.new(-1, 0)
  local s_plane = P.s_plane()
  local s_marker = P.s_dot_and_label(st, s_plane)
  scene:add(s_plane, s_marker)
  local exp_plane = P.exp_plane()
  local exp_label = P.exp_plane_label(exp_plane)
  local output = P.output_dot_and_label(st, exp_plane)
  local path = P.output_path(st, exp_plane)
  scene:add(exp_plane, exp_label, path, output)
  local axes = P.graph_axes()
  local graph = P.exp_graph(st, axes)
  local v_line = P.graph_v_line(st, axes)
  scene:add(axes, graph, v_line)

  -- Move s around, end at i
  scene:play(P.set_s(st, 0.2, 0, { run_time = 4 }))
  scene:play(P.set_s(st, 0, 0, { run_time = 2 }))
  scene:play(P.set_s(st, 0, 1, { run_time = 3 }))
  scene:wait()

  -- Let time tick forward; the frame widens to show the graph.
  P.play_time_forward(scene, st, 3 * C.TAU)
  scene:wait()
  C.frame_to(scene, m.vec(1.5, 0, 0), 10, { run_time = 3, added_anims = { m.ChangeValue(st.t, 0, { run_time = 3 }) } })

  -- Set s to 2i, then add vectors
  scene:section('s = 2i', { source = 449 })
  local exp_2it = C.backed(m.Tex(C.est('2i'), { font_size = 60 })):move_to(exp_label, m.RIGHT)
  scene:play(P.set_s(st, 0, 2, { run_time = 2 }))
  scene:play(m.FadeOut(exp_label, { shift = m.UP * 0.5 }), m.FadeIn(exp_2it, { shift = m.UP * 0.5 }))
  P.play_time_forward(scene, st, C.TAU)

  -- Show the derivative
  local deriv = m.Tex('\\frac{d}{dt}', C.est('2i'), '=', C.c(C.S_COLOR, '2'), C.c(C.S_COLOR, 'i'),
    '\\cdot', C.est('2i'), { display = true })
  local shift = m.vec(axes:c2p(0, 0)[1] - exp_plane:get_left()[1], 0, 0)
  deriv:next_to(exp_plane:get_corner(m.UR) + shift, m.RIGHT, m.MED_SMALL_BUFF, m.UP)
  C.frame_to(scene, m.vec(1, 0, 0), 9.25, { added_anims = {
    m.ReplacementTransform(exp_2it, deriv[2], { path_arc = -C.PI / 2 }), m.Write(deriv[1]),
    exp_plane:animate():shift(shift) } })
  scene:play(m.Write(deriv[3]), m.TransformFromCopy(deriv[2], deriv[7], { path_arc = -C.PI / 2 }),
    m.FadeIn(deriv[4]), m.FadeIn(deriv[5]), m.Write(deriv[6]), { run_time = 1.5 })
  scene:wait()

  -- Step through derivative parts
  local parts = { m.VGroup(deriv[1], deriv[2]), deriv[7], deriv[5], deriv[4] }
  local colors = { m.GREEN, m.BLUE, m.YELLOW, m.YELLOW }
  local words = { m.Text('Velocity'), m.Text('Position'), m.Tex('90^{\\circ}'), m.Text('Stretch') }
  local rects = {}
  for i = 1, 4 do
    rects[i] = m.SurroundingRectangle(parts[i], { buff = 0.05, color = colors[i], stroke_width = 2 })
    words[i]:set_color(colors[i]):next_to(rects[i], m.DOWN)
  end
  local p_vect, v_vect = P.pv_vectors(st, exp_plane)
  scene:play(m.Create(rects[1]), m.FadeIn(words[1]), m.VFadeIn(v_vect))
  scene:wait()
  scene:play(m.ReplacementTransform(rects[1], rects[2]), m.FadeTransform(words[1], words[2]), m.VFadeIn(p_vect))
  scene:wait()
  local o = exp_plane:n2p(0, 0)
  local p_copy = m.Arrow(o, exp_plane:n2p(1, 0), { buff = 0, color = m.BLUE, stroke_width = 4, tip_length = 0.2 })
  scene:add(p_copy)
  scene:play(m.ReplacementTransform(rects[2], rects[3]), m.FadeTransform(words[2], words[3]),
    p_copy:animate():rotate(C.PI / 2, { about_point = o }):shift(exp_plane:n2p(1, 0) - o))
  scene:wait()
  scene:play(m.ReplacementTransform(rects[3], rects[4]), m.FadeTransform(words[3], words[4]),
    p_copy:animate():scale(2, { about_point = exp_plane:n2p(1, 0) }):set_color(m.YELLOW))
  scene:remove(p_copy)
  scene:wait()
  scene:play(m.FadeOut(rects[4]), m.FadeOut(words[4]))
  P.play_time_forward(scene, st, C.TAU)

  -- Label this angular frequency with omega
  scene:section('Angular frequency omega', { source = 475 })
  local imag_exp = m.Tex('e^{i ' .. C.c(m.PINK, '\\omega') .. C.c(C.T_COLOR, 't') .. '}', { font_size = 60 })
  imag_exp:move_to(deriv, m.LEFT)
  scene:play(m.FadeOut(deriv, { shift = m.UP * 0.5 }), m.FadeIn(imag_exp, { shift = m.UP * 0.5 }))
  st.t:set_value(0)
  scene:play(P.set_s(st, 0, 1.5, { run_time = 3 }))
  P.play_time_forward(scene, st, C.TAU * 4 / 3)

  -- Move to other complex values, end at -0.5 + i
  scene:section('s = -0.5 + i', { source = 490 })
  local long_path = P.output_path(st, exp_plane, function() return 20 * C.TAU end)
  scene:remove(path)
  scene:add(long_path)
  st.t:set_value(0)
  scene:play(m.FadeOut(imag_exp), P.set_s(st, -0.2, 1.5, { run_time = 2 }))
  scene:play(P.set_s(st, -0.2, 1, { run_time = 2 }))
  scene:play(P.set_s(st, -0.5, 1, { run_time = 2 }))
  P.play_time_forward(scene, st, C.TAU)

  -- Split up the exponential to e^{-0.5t} e^{it}
  local y = function(x) return C.c(m.YELLOW, x) end
  local line1 = m.Tex('e^{(' .. y('-0.5') .. ' + ' .. y('i') .. ')' .. C.c(m.BLUE, 't') .. '}')
  local line2 = m.Tex('\\left(e^{' .. y('-0.5') .. C.c(m.BLUE, 't') .. '}\\right)',
    '\\left(e^{' .. y('i') .. C.c(m.BLUE, 't') .. '}\\right)')
  local lines = m.VGroup(line1, line2):arrange(m.DOWN, m.MED_LARGE_BUFF, { aligned_edge = m.LEFT })
  lines:next_to(exp_plane, m.LEFT, m.LARGE_BUFF):align_to(exp_plane, m.UP)
  lines:shift(m.RIGHT * 0.3)
  local dec_brace = m.Brace(line2[1], m.DOWN, { buff = m.SMALL_BUFF })
  local rot_brace = m.Brace(line2[2], m.DOWN, { buff = m.SMALL_BUFF })
  local dec_label, rot_label = dec_brace:get_text('Decay'), rot_brace:get_text('Rotation')
  C.backed(lines)
  scene:play(m.FadeIn(line1))
  scene:wait()
  scene:play(m.TransformFromCopy(line1, line2))
  scene:wait()
  scene:play(m.GrowFromCenter(dec_brace), m.FadeIn(dec_label))
  scene:wait()
  scene:play(m.ReplacementTransform(dec_brace, rot_brace), m.FadeTransform(dec_label, rot_label))
  scene:wait()
  scene:play(m.FadeOut(rot_brace), m.FadeOut(rot_label), m.ChangeValue(st.t, 0, { run_time = 3 }))

  -- Show multiplication by s
  scene:section('Multiplication by s', { source = 512 })
  local so = s_plane:n2p(0, 0)
  local s_vect = m.Arrow(so, s_plane:n2p(-0.5, 1), { buff = 0, color = m.YELLOW, stroke_width = 4, tip_length = 0.2 })
  local one_vect = m.Arrow(so, s_plane:n2p(1, 0), { buff = 0, color = m.BLUE, stroke_width = 4, tip_length = 0.2 })
  local angle = math.atan2(1, -0.5)
  local arc = m.Arc({ start_angle = 0, angle = angle, radius = 0.3 * s_plane.x_axis:get_unit_size(), arc_center = so })
  arc:add_tip({ tip_length = 0.2 })
  local times_s = C.backed(m.Tex('\\times s')):next_to(arc:point_from_proportion(0.5), m.UR, m.SMALL_BUFF)
  scene:play(m.LaggedStart(m.FadeIn(one_vect), m.FadeIn(arc), m.FadeIn(times_s), m.FadeIn(s_vect)))
  scene:wait()
  scene:play(m.TransformFromCopy(one_vect, s_vect, { path_arc = angle, run_time = 2 }))
  scene:wait()
  local p_static = m.Arrow(exp_plane:n2p(0, 0), exp_plane:n2p(1, 0), { buff = 0 })
  local v_static = m.Arrow(exp_plane:n2p(1, 0), exp_plane:n2p(0.5, 1), { buff = 0 })
  scene:play(m.TransformFromCopy(one_vect, p_static, { run_time = 2 }), m.TransformFromCopy(s_vect, v_static, { run_time = 2 }))
  scene:remove(p_static, v_static)

  -- Show spiraling inward
  P.play_time_forward(scene, st, 2 * C.TAU)
  scene:play(m.FadeOut(m.VGroup(arc, times_s, lines)), m.FadeOut(one_vect))
  st.t:set_value(0)
  local live_s_vect = m.always_redraw(function()
    return m.Arrow(so, s_plane:n2p(st.s()), { buff = 0, color = m.YELLOW, stroke_width = 4, tip_length = 0.2 })
  end)
  scene:remove(s_vect)
  scene:add(live_s_vect)

  -- Tour various values on the s plane; WriteSPlane over it.
  scene:section('The S-plane', { source = 540 })
  local title = C.backed(m.Text('S-plane', { font_size = 72, color = m.YELLOW })):next_to(s_plane, m.UP, -0.9)
  scene:play(P.set_s(st, -0.1, 2, { run_time = 5 }))
  scene:play(m.Write(title))
  P.play_time_forward(scene, st, C.TAU)
  st.t:set_value(0)
  for _, v in ipairs({ { -0.1, -2 }, { -0.1, 0.5 }, { 0.05, 0.5 }, { -0.5, 0.5 }, { -0.1, 0.5 } }) do
    scene:play(P.set_s(st, v[1], v[2], { run_time = 4 }))
  end
end
