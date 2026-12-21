-- IntroduceTransform (second half): the definition F(s) = int_0^inf f(t)
-- e^{-st} dt, s as a point roaming the s-plane, F for f = cos t with its two
-- poles, and why: in e^{(i - s)t}, s = i leaves the constant e^0 = 1.
--
-- Adapted from 3Blue1Brown's "But what is a Laplace Transform?" (_2025/laplace/main_equations.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local L = require 'parts.laplace'
local ctx = require 'parts.ctx'

return function(scene)
  scene:section('The definition', { source = 445 })
  scene:clear()
  L.flat(scene)
  local I = ctx.intro
  local F_group, randy = I.F_group, I.randy
  scene:add(I.laplace_word, I.transform_word, I.f_group, I.f_short, I.braces, I.right_arrow, F_group, randy)
  local lt_def = L.row({ '\\int_0^\\infty', 'f({t})', 'e^{-{s}{t}}', 'd{t}' }, { font_size = 48, buff = 0.08 })
  -- manim: at F(s)'s left; the taller integral goes under the mapsto arrow
  -- (it covered the arrow's tip and the F) and the braces grow around it.
  lt_def:next_to(F_group[3], m.DOWN, 0.1):align_to(F_group[4], m.LEFT)
  local interior = m.VGroup(F_group[2], F_group[3], F_group[5], lt_def)
  local new_braces = m.VGroup(m.Brace(interior, m.LEFT), m.Brace(interior, m.RIGHT))
  local q_marks = m.Tex('???', { color = m.YELLOW }):next_to(randy, m.UP, m.SMALL_BUFF)
  scene:play(m.FadeOut(F_group[4]), m.Write(lt_def), m.FadeIn(q_marks, { shift = 0.1 * m.UP }),
    m.Transform(F_group[1], new_braces))
  scene:play(m.Blink(randy))
  local rect = m.SurroundingRectangle(lt_def, { color = m.YELLOW, stroke_width = 2 })
  scene:play(m.Create(rect))
  scene:wait()
  local s_vect = m.Arrow(m.UP * 0.5, m.ORIGIN, { buff = 0, color = m.YELLOW, stroke_width = 4 }):next_to(lt_def[3], m.UP, m.SMALL_BUFF)
  scene:play(m.FadeOut(rect), m.FadeIn(s_vect), m.FadeOut(q_marks))
  scene:play(m.Blink(randy))
  -- F(s) = ...
  local F_lhs = L.tex('F({s}) =', { font_size = 48 })
  -- manim: F(s) = takes lt_def's place and lt_def moves right (the braces
  -- follow here, so neither runs into them).
  F_lhs:move_to(lt_def, m.LEFT)
  local lt_shift = m.RIGHT * (F_lhs:get_width() + 0.15)
  local lt_after = lt_def:copy():shift(lt_shift)
  local inner_after = m.VGroup(F_group[2], F_group[3], F_group[5], F_lhs, lt_after)
  scene:play(m.FadeIn(F_lhs), lt_def:animate():shift(lt_shift), s_vect:animate():next_to(F_lhs, m.UP, m.SMALL_BUFF),
    m.Transform(F_group[1], m.VGroup(m.Brace(inner_after, m.LEFT), m.Brace(inner_after, m.RIGHT))))
  scene:wait()
  -- Clear the board, two steps.
  scene:section('Two steps', { source = 452 })
  local lt_group = m.VGroup(F_lhs, lt_def)
  local others = m.VGroup()
  for _, mob in ipairs(scene.mobjects) do if mob ~= F_lhs and mob ~= lt_def then others:add(mob) end end
  scene:play(m.FadeOut(others, { shift = 0.1 * m.DOWN }), lt_group:animate():center():set_height(1.6), { run_time = 2 })
  local inner = m.VGroup(lt_def[2], lt_def[3])
  local outer = m.VGroup(lt_def[1], lt_def[4])
  local hl = m.SurroundingRectangle(inner, { buff = m.SMALL_BUFF, color = m.RED, stroke_width = 2 })
  scene:play(m.Create(hl), outer:animate():set_opacity(0.2), F_lhs:animate():set_opacity(0.2))
  scene:wait(3)
  scene:play(L.surround(hl, lt_def, { buff = m.SMALL_BUFF }), outer:animate():set_opacity(1), inner:animate():set_opacity(0.5))
  scene:wait(4)
  scene:section('The inner expression', { source = 469 })
  scene:play(lt_group:animate():set_height(1.0):to_edge(m.UP, m.MED_SMALL_BUFF), m.FadeOut(hl),
    inner:animate():set_opacity(1), outer:animate():set_opacity(1), F_lhs:animate():set_opacity(1))
  local srect = m.SurroundingRectangle(lt_def[3], { buff = 0.05, color = m.YELLOW, stroke_width = 2 })
  scene:play(m.Create(srect))
  scene:wait()
  -- s is complex.
  scene:section('s is a complex number', { source = 478 })
  local plane = L.plane({ -3, 3 }, { -3, 3 }, { width = 6.2 })
  plane:next_to(lt_group, m.DOWN)
  local dot = m.Dot(plane:n2p(2, 1), { radius = 0.08, color = m.YELLOW })
  local s_label = m.always_redraw(function() return m.Tex('s', { color = m.YELLOW }):next_to(dot, m.UR, m.SMALL_BUFF) end)
  scene:play(m.Create(plane, { lag_ratio = 0.01 }), m.FadeIn(dot), m.FadeOut(srect))
  scene:add(s_label)
  scene:wait()
  scene:section('Sniffing around', { source = 483 })
  local wander = { { 1.2, -2.1 }, { -1.9, 0.7 }, { 2.5, 2.2 }, { -0.4, -1.3 }, { 0.8, 2.6 }, { -2.6, -2.4 }, { 1.9, -0.6 },
    { -1.1, 1.8 }, { 2.2, -2.7 }, { 0.3, 0.4 }, { -2.0, 1.0 } }
  for _, z in ipairs(wander) do
    scene:play(dot:animate():move_to(plane:n2p(z[1], z[2])), { run_time = 0.8 })
    scene:wait(0.3)
  end
  -- Plug in cos(t).
  scene:section('Plug in cos t', { source = 497 })
  local cos_term = L.tex('\\cos({t})', { font_size = 48 })
  local frect = m.SurroundingRectangle(lt_def[2], { buff = 0.05, color = m.PINK, stroke_width = 2 })
  local circles = m.VGroup(m.Circle({ radius = 0.12, color = m.YELLOW, stroke_width = 1, fill_color = m.YELLOW, fill_opacity = 0.25 }):move_to(plane:n2p(0, 1)),
    m.Circle({ radius = 0.12, color = m.YELLOW, stroke_width = 1, fill_color = m.YELLOW, fill_opacity = 0.25 }):move_to(plane:n2p(0, -1)))
  scene:play(m.Create(frect))
  cos_term:set_height(lt_def[2]:get_height()):move_to(lt_def[2])
  local tail = m.VGroup(lt_def[3], lt_def[4])
  scene:play(m.ReplacementTransform(lt_def[2], cos_term), tail:animate():shift((cos_term:get_width() - lt_def[2]:get_width()) * m.RIGHT),
    L.surround(frect, cos_term, { buff = 0.05 }), m.Create(circles))
  scene:play(m.FadeOut(frect))
  local cos_group = m.VGroup(F_lhs, lt_def[1], cos_term, lt_def[3], lt_def[4])
  scene:wait()
  -- The graph over the plane.
  scene:section('Poles at plus and minus i', { source = 510 })
  cos_group:fix_in_frame()
  local graph = m.get_complex_graph(plane, function(x, y) return L.COS.transform(x, y) end,
    { resolution = { 81, 81 }, z_scale = 0.25, max_height = 4, mesh_resolution = { 31, 31 } })
  L.reorient(scene, -28, 74, plane:get_center() + m.vec(0, 0, 1), 8.37, 4,
    { cos_group:animate():to_edge(m.LEFT, m.MED_SMALL_BUFF), m.FadeIn(graph) })
  scene:begin_ambient_camera_rotation(0.1)
  for _, z in ipairs({ { 0, 1 }, { 0, -1 } }) do
    scene:play(dot:animate():move_to(plane:n2p(z[1], z[2])), { run_time = 2 })
    scene:wait(2)
  end
  scene:wait(4)
  scene:stop_ambient_camera_rotation()
  L.flat(scene)
  scene:remove(plane, graph, dot, s_label, circles)
  -- Ignore the integral; expand the cosine.
  scene:section('Substitute the expansion', { source = 529 })
  local irect = m.SurroundingRectangle(m.VGroup(cos_term, lt_def[3]), { buff = 0.05, color = m.TEAL, stroke_width = 2 }):fix_in_frame()
  scene:play(m.Create(irect), m.VGroup(F_lhs, lt_def[1], lt_def[4]):animate():set_opacity(0.2))
  local arrow = m.Arrow(m.ORIGIN, m.DOWN, { buff = 0, color = m.TEAL, stroke_width = 4 }):next_to(irect, m.DOWN, m.SMALL_BUFF):fix_in_frame()
  local expanded = L.row({ '\\frac{1}{2}', '(', 'e^{i{t}}', '+', 'e^{-i{t}}', ')', 'e^{-{s}{t}}' }, { font_size = 48, buff = 0.08 })
  expanded:next_to(arrow, m.DOWN, m.MED_LARGE_BUFF):fix_in_frame()
  scene:play(m.TransformFromCopy(m.VGroup(cos_term, lt_def[3]), expanded), m.GrowArrow(arrow))
  scene:wait(2)
  scene:section('A product of exponentials', { source = 535 })
  local pair = m.VGroup(expanded[3], expanded[7])
  local prects = m.VGroup(m.SurroundingRectangle(expanded[3], { buff = 0.05, color = m.BLUE, stroke_width = 2 }),
    m.SurroundingRectangle(expanded[7], { buff = 0.05, color = m.BLUE, stroke_width = 2 })):fix_in_frame()
  scene:play(expanded:animate():set_opacity(0.5), pair:animate():set_opacity(1), m.Create(prects, { lag_ratio = 0.5 }))
  scene:wait(2)
  local combined = L.tex('e^{(i - {s}){t}}', { font_size = 48 }):next_to(pair, m.DOWN, m.LARGE_BUFF):fix_in_frame()
  local carrows = m.VGroup(m.Arrow(expanded[3]:get_bottom(), combined:get_top(), { buff = 0.15, color = m.BLUE, stroke_width = 3 }),
    m.Arrow(expanded[7]:get_bottom(), combined:get_top(), { buff = 0.15, color = m.BLUE, stroke_width = 3 })):fix_in_frame()
  scene:play(m.TransformFromCopy(pair, combined), m.GrowArrow(carrows[1]), m.GrowArrow(carrows[2]))
  scene:wait(3)
  -- The s-plane (upper right) and e^{(i - s)t} (lower right).
  scene:section('Plot it on the right', { source = 545 })
  local ct = L.ComplexTracker(0.2, 2)
  local clock = m.ValueTracker(0)
  local s_plane = L.plane({ -3, 3 }, { -3, 3 }, { width = 3.5 })
  s_plane:to_corner(m.UR, m.MED_SMALL_BUFF):shift(m.LEFT)
  local s_dot, s_lab = L.s_dot_and_label(s_plane, ct, { font_size = 22 })
  local exp_plane = L.exp_plane({ -2, 2 }, 3.5)
  exp_plane:next_to(s_plane, m.DOWN, m.MED_LARGE_BUFF)
  local function ims() local sr, si = ct.get() return -sr, 1 - si end
  local out = m.always_redraw(function()
    local zr, zi = ims()
    local t = clock:get_value()
    local path = L.exp_path(exp_plane, zr, zi, 0, math.max(0.01, t), { per_unit = 8 })
    local x, y = L.cexp(zr * t, zi * t)
    local lab = L.tex(string.format('e^{(i - {s}) \\cdot {\\textcolor{%s}{%.2f}}}', L.T_HEX, t), { font_size = 24 })
    lab:next_to(exp_plane:n2p(x, y), m.UR, 0.05)
    return m.VGroup(path, m.Dot(exp_plane:n2p(x, y), { radius = 0.06, color = m.GREEN }), lab)
  end)
  local function tick(run_time, anims, rate)
    local list = { m.ChangeValue(clock, clock:get_value() + run_time * (rate or 1), { rate_func = m.linear }) }
    for _, a in ipairs(anims or {}) do list[#list + 1] = a end
    list[#list + 1] = { run_time = run_time }
    scene:play(unpack(list))
  end
  scene:play(m.FadeIn(s_plane), m.FadeIn(exp_plane))
  scene:add(s_dot, s_lab, out)
  tick(10, nil, 2 * L.TAU / 10)
  scene:section('Oscillates, decays or grows', { source = 558 })
  clock:set_value(4 * math.pi)
  scene:play(ct.to(-0.1, 2, { run_time = 2 }))
  scene:play(ct.to(0.2, 2, { run_time = 2 }))
  scene:play(ct.to(0.2, 0, { run_time = 4 }))
  scene:play(ct.to(0, 1, { run_time = 4 }))
  scene:section('s = i', { source = 570 })
  local eq_i = m.Tex('= i', { color = m.YELLOW, font_size = 22 }):next_to(s_plane:n2p(0, 1), m.UR, 0.08):shift(0.75 * m.RIGHT)
  scene:play(m.Write(eq_i))
  clock:set_value(0)
  tick(3)
  local down = m.Arrow(m.ORIGIN, 0.75 * m.DOWN, { buff = 0, stroke_width = 3 }):next_to(combined, m.DOWN, m.SMALL_BUFF):fix_in_frame()
  local down_label = L.tex('{s} = i', { font_size = 24 }):next_to(down, m.RIGHT, 0.05):fix_in_frame()
  local const = L.tex('e^{0{t}}', { font_size = 48 }):next_to(down, m.DOWN, m.SMALL_BUFF):fix_in_frame()
  local eq_1 = m.Tex('= 1', { font_size = 48 }):next_to(const, m.RIGHT, m.SMALL_BUFF):fix_in_frame()
  tick(2, { m.GrowArrow(down), m.FadeIn(down_label), m.FadeIn(const, { shift = m.DOWN }) })
  tick(2, { m.Write(eq_1) })
  tick(1)
  -- Move s around: only s = i is stuck.
  scene:section('Only s = i is constant', { source = 579 })
  clock:set_value(30)
  scene:play(m.FadeOut(eq_i))
  local moves = { { 0.3, -2.4 }, { -0.05, 1.7 }, { 0.45, 0.6 }, { 0.1, -0.8 }, { -0.08, 2.6 }, { 0.25, 1.3 } }
  for _, z in ipairs(moves) do
    scene:play(ct.to(z[1], z[2], { run_time = 1.5 }))
    scene:wait(0.5)
  end
  scene:play(ct.to(0, 1, { run_time = 2 }))
  scene:wait()
  -- The goal.
  scene:section('Goal: reveal these terms', { source = 597 })
  local big = m.SurroundingRectangle(m.VGroup(expanded[1], expanded[6]), { color = m.BLUE, stroke_width = 2 }):fix_in_frame()
  local goal = m.Text('Goal:\nReveal these terms', { font_size = 40 }):next_to(big, m.DOWN, nil, m.LEFT):fix_in_frame()
  scene:remove(out, s_dot, s_lab)
  scene:play(m.ReplacementTransform(prects, big), m.FadeOut(m.VGroup(carrows, combined, down, down_label, const, eq_1)),
    m.FadeOut(m.VGroup(exp_plane, s_plane)), expanded:animate():set_opacity(1))
  scene:play(m.FadeIn(goal, { lag_ratio = 0.1 }))
  -- The video adds the machine and the one using it at the right.
  local mach = L.machine():scale(0.5)
  local mach_L = m.Tex('\\mathcal{L}', { font_size = 60 }):move_to(mach)
  local mach_in = L.tex('x({t})', { font_size = 30 }):next_to(mach, m.UP, 0.15)
  local mach_out = L.tex('x({t}) = \\sum_{n=1}^N c_n e^{s_n {t}}', { font_size = 30 }):next_to(mach, m.DOWN, 0.15)
  local you = m.Randolph({ height = 1.8 })
  local you_label = m.TexText('You\\\\(Mathematician)', { font_size = 28, color = m.GREY_B })
  local side = m.VGroup(m.VGroup(mach_in, mach, mach_L, mach_out), m.VGroup(you, you_label:next_to(you, m.RIGHT, 0.2)))
  side:arrange(m.DOWN, 0.4):to_corner(m.DR, 0.4):fix_in_frame()
  scene:play(m.FadeIn(side, { lag_ratio = 0.2 }))
  scene:wait(5)
  scene:play(m.FadeOut(goal), m.FadeOut(side), L.surround(big, expanded, { buff = m.SMALL_BUFF }))
  scene:wait(4)
  scene:section('Back to the integral', { source = 621 })
  scene:play(m.FadeOut(m.VGroup(irect, arrow, expanded, big)), m.VGroup(F_lhs, lt_def[1], lt_def[4]):animate():set_opacity(1))
  scene:wait(2)
end
