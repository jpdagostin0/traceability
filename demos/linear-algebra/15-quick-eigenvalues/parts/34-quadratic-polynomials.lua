-- QuadraticPolynomials: x^2 - 10x + 9 = (x - lambda_1)(x - lambda_2); the
-- mean of the roots is -1/2 times the linear coefficient, their product the
-- constant, so the roots are 5 +- sqrt(25 - 9).
--
-- Adapted from 3Blue1Brown's "A quick trick for computing eigenvalues"
-- (_2021/quick_eigen.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'Solving any quadratic', 639)
  local L1, L2 = C.L1, C.L2
  local line1 = C.row({ 'x^2', '- 10x', '+ 9' }, 0.12)
  local eq1 = m.Tex('='):rotate(math.pi / 2)
  local line2 = C.row({ 'x^2', '- (' .. L1 .. ' + ' .. L2 .. ')x', '+ ' .. L1 .. L2 }, 0.12)
  local eq2 = m.Tex('='):rotate(math.pi / 2)
  local line3 = C.row({ '(x - ' .. L1 .. ')', '(x - ' .. L2 .. ')' }, 0.05)
  local equation = m.VGroup(line1, eq1, line2, eq2, line3)
  equation:arrange(m.DOWN)
  equation:scale(0.9)
  equation:to_edge(m.LEFT, 0.3)
  line3:save_state()
  line3:move_to(line2)

  local axes = m.Axes({ x_range = { -5, 10, 1 }, y_range = { -20, 20, 5 }, height = 7, width = m.FRAME_WIDTH / 2 })
  axes:to_edge(m.RIGHT)
  local graph = axes:plot(function(x) return x * x - 10 * x + 9 end, { x_range = { -1.5, 10 }, color = m.BLUE })
  local graph_label = line1:copy()
  graph_label:set_color(m.BLUE)
  graph_label:next_to(graph:get_end(), m.UP)
  graph_label:to_edge(m.RIGHT)
  local root_dots, root_labels = m.VGroup(), m.VGroup()
  for i, n in ipairs({ 1, 9 }) do
    local dot = m.Dot(axes:c2p(n, 0), { color = C.EIGEN_COLORS[i] })
    local label = m.Tex('\\lambda_' .. i, { color = C.EIGEN_COLORS[i] })
    label:next_to(dot, m.UP + (i == 1 and m.RIGHT or m.LEFT), 0.05)
    root_dots:add(dot)
    root_labels:add(label)
  end
  scene:play(m.Write(axes))
  scene:play(m.ShowCreation(graph, { run_time = 3 }), m.FadeIn(graph_label, { shift = m.UP }))
  scene:play(m.LaggedStartMap(m.GrowFromCenter, root_dots),
    m.LaggedStart(m.GrowFromPoint(root_labels[1], root_dots[1]:get_center()),
      m.GrowFromPoint(root_labels[2], root_dots[2]:get_center())))
  scene:wait()

  scene:section('Sum and product of the roots', { source = 650 })
  scene:play(m.TransformFromCopy(graph_label, line1))
  scene:play(m.Write(eq1), m.TransformFromCopy(root_labels, line3))
  scene:wait()
  scene:play(m.Restore(line3))
  scene:play(m.TransformFromCopy(line3, line2[1]))
  scene:play(m.TransformFromCopy(line3, line2[2]))
  scene:play(m.TransformFromCopy(line3, line2[3]), m.FadeIn(eq2))
  scene:wait()
  for _, k in ipairs({ 2, 3 }) do
    scene:play(m.VFadeInThenOut(m.SurroundingRectangle(line1[k]), { rate_func = m.there_and_back_with_pause }),
      m.VFadeInThenOut(m.SurroundingRectangle(line2[k]), { rate_func = m.there_and_back_with_pause }),
      { run_time = 2 })
  end

  scene:section('The mean of the roots is 5', { source = 668 })
  local fade_rect = m.Rectangle({ width = equation:get_width() + 0.4, height = equation:get_height() + 0.4,
    fill_color = m.BLACK, fill_opacity = 0.75, stroke_width = 0 })
  fade_rect:move_to(equation)
  scene:add(fade_rect, line1[1], line2[1])
  scene:play(m.FadeIn(fade_rect))
  scene:add(line1[2], line2[2])
  local mean_arrow = m.Vector(m.UP)
  mean_arrow:next_to(line1[2], m.UP, m.MED_SMALL_BUFF)
  local times_half = m.Tex('\\times -\\frac{1}{2}', { font_size = 24 })
  times_half:next_to(mean_arrow, m.RIGHT, 0)
  local m_eq = C.row({ m.Tex('{' .. L1 .. ' + ' .. L2 .. ' \\over 2}', { font_size = 34 }), '=', '5' })
  m_eq:next_to(mean_arrow, m.UP, m.SMALL_BUFF)
  local m_dot = m.Dot(axes:c2p(5, 0))
  m_dot:scale(0.5)
  local m_label = m.Tex('5', { font_size = 30 })
  m_label:next_to(m_dot, m.UP, m.SMALL_BUFF)
  scene:play(m.GrowArrow(mean_arrow), m.FadeIn(times_half, { shift = 0.25 * m.UP, scale = 2 }),
    m.FadeIn(m.VGroup(m_eq[1], m_eq[2])))
  scene:play(m.Write(m_eq[3]))
  scene:play(m.FadeTransform(m_eq[3]:copy(), m_dot), m.FadeTransform(m_eq[3]:copy(), m_label))
  scene:wait()

  scene:section('The product is the constant term', { source = 671 })
  scene:add(line1[3], line2[3])
  local p_rects = m.VGroup(m.SurroundingRectangle(line1[3], { color = C.PROD_COLOR }),
    m.SurroundingRectangle(line2[3], { color = C.PROD_COLOR }))
  mean_arrow:set_opacity(0.5)
  times_half:set_opacity(0.5)
  scene:play(m.ShowCreation(p_rects))
  scene:wait()

  scene:section('So the roots are 5 plus or minus the root of 25 - 9', { source = 677 })
  local my = m_label:get_y()
  local arrows = m.VGroup(
    m.Arrow(m_label:get_left(), m.vec(root_dots[1]:get_left()[1], my, 0), { buff = 0.1, stroke_width = 3, tip_length = 0.2 }),
    m.Arrow(m_label:get_right(), m.vec(root_dots[2]:get_right()[1], my, 0), { buff = 0.1, stroke_width = 3, tip_length = 0.2 }))
  local d_terms = m.VGroup()
  for i, u in ipairs({ '+', '-' }) do
    local t = m.Tex(u .. '\\sqrt{25 - 9}', { font_size = 24 })
    t:next_to(arrows[3 - i], m.UP, 0)
    d_terms:add(t)
  end
  scene:play(m.FadeOut(p_rects))
  scene:play(m.TransformFromCopy(line1[3], d_terms), m.FadeOut(root_labels), m.GrowArrow(arrows[1]), m.GrowArrow(arrows[2]))
  scene:wait()
  scene:play(m.FadeOut(fade_rect))
  scene:wait()
end
