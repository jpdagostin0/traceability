-- IntegrateRealExponential: for real s the integral of e^{-st} is the area
-- under its graph: 1 for s = 1, squished to 1/s for other s, blowing up as s
-- approaches 0. Then another reading: over each unit interval the integral is
-- the function's average, so the whole integral adds up those averages.
-- TryADifferentInterpretation (a teacher cutaway) sits in the middle.
--
-- Adapted from 3Blue1Brown's "But what is a Laplace Transform?" (_2025/laplace/integration.py, main_supplements.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local L = require 'parts.laplace'

return function(scene)
  scene:section('A real s: area under the graph', { source = 688 })
  scene:clear()
  L.flat(scene)
  local s = m.ValueTracker(1)
  local function f(t) return math.exp(-s:get_value() * t) end
  local integral = L.tex('\\int_0^\\infty e^{-{s}t} dt', { font_size = 54, display = true }):set_x(1):to_edge(m.UP)
  local axes = m.Axes({ x_range = { 0, 15, 0.25 }, y_range = { 0, 1, 0.25 }, x_length = 60, y_length = 4,
    axis_config = { include_tip = false, stroke_width = 2 } })
  axes:shift(m.vec(-6.1, -3.0, 0) - axes:c2p(0, 0))
  local ticks = m.VGroup()
  for k = 1, 3 do ticks:add(m.Tex(tostring(k), { font_size = 20 }):next_to(axes:c2p(k, 0), m.DOWN, 0.1)) end
  for k = 1, 4 do ticks:add(m.Tex(string.format('%.2f', k / 4), { font_size = 20 }):next_to(axes:c2p(0, k / 4), m.LEFT, 0.1)) end
  local graph = m.always_redraw(function()
    return axes:plot(f, { x_range = { 0, 15 }, color = m.BLUE, stroke_width = 3, samples = 240 })
  end)
  local graph_label = L.tex('e^{-{s}t}', { font_size = 72 }):next_to(axes:c2p(0, 1), m.UR):shift(0.5 * m.RIGHT)
  scene:add(integral)
  scene:play(m.FadeIn(axes), m.FadeIn(ticks), m.TransformFromCopy(integral, graph_label), { run_time = 1 })
  scene:add(graph)
  -- A slider for s.
  local slider = m.NumberLine({ x_range = { 0, 5, 1 }, length = 4, include_tip = false, stroke_width = 2 })
  slider:to_edge(m.UP, m.MED_LARGE_BUFF):align_to(axes:c2p(0, 0), m.LEFT)
  local knob = m.always_redraw(function()
    local p = slider:n2p(s:get_value())
    return m.VGroup(m.Dot(p, { radius = 0.1, color = m.YELLOW }),
      m.Tex(string.format('s = %.2f', s:get_value()), { font_size = 28, color = m.YELLOW }):next_to(p, m.DOWN, 0.15))
  end)
  scene:play(m.FadeIn(slider))
  scene:add(knob)
  for _, v in ipairs({ 5, 0.25, 1 }) do
    scene:play(m.ChangeValue(s, v), { run_time = 3 })
    scene:wait(0.5)
  end
  -- Integral = area.
  scene:section('Area', { source = 701 })
  local equals = m.Tex('=', { font_size = 72 }):rotate(math.pi / 2):next_to(integral, m.DOWN)
  local area_word = m.Text('Area', { font_size = 60 }):next_to(equals, m.DOWN)
  local arrow = m.Arrow(area_word:get_corner(m.DL), axes:c2p(0.75, 0.5), { stroke_width = 4 })
  local area = m.always_redraw(function() return L.area(axes, f, 0, 15) end)
  scene:play(m.Write(equals), m.FadeIn(area_word, { shift = m.DOWN }), m.GrowArrow(arrow))
  scene:add(area)
  scene:wait()
  -- s = 1: area 1.
  scene:section('For s = 1 the area is 1', { source = 708 })
  local simple = m.Tex('\\int_0^\\infty e^{-t} dt', { font_size = 48, display = true }):move_to(integral)
  local anti = m.Tex('= \\big[-e^{-t}\\big]_0^\\infty', { font_size = 48, display = true }):next_to(simple, m.RIGHT)
  local rhs = m.Tex('= 0 - (-1)', { font_size = 48 }):next_to(anti, m.RIGHT)
  -- The line starts at the integral (x = 1) as in the source, where
  -- MathJax's wider glyphs run past the frame's right edge: slide it left.
  local over = rhs:get_right()[1] - (m.FRAME_WIDTH / 2 - m.MED_SMALL_BUFF)
  if over > 0 then m.VGroup(simple, anti, rhs):shift(over * m.LEFT) end
  local eq_one = m.Tex('= 1', { font_size = 60 }):next_to(area_word, m.RIGHT)
  local one = m.Tex('1', { font_size = 60 }):move_to(axes:c2p(0.35, 0.35))
  scene:play(m.FadeOut(integral), m.FadeIn(simple), m.FadeOut(slider), m.FadeOut(knob))
  scene:remove(knob)
  scene:play(m.TransformFromCopy(simple, anti, { path_arc = 30 * L.DEG }), { run_time = 1.5 })
  scene:play(m.FadeIn(rhs), { run_time = 1.5 })
  scene:wait()
  scene:play(m.TransformFromCopy(rhs, eq_one))
  scene:play(m.TransformFromCopy(eq_one, one))
  scene:wait()
  -- The tail fills the rest of the unit square.
  scene:section('The tail fills the square', { source = 730 })
  local tail = L.area(axes, f, 1, 6, { color = m.RED_E, opacity = 0.75 })
  local corner_pts = {}
  for i = 0, 32 do corner_pts[#corner_pts + 1] = axes:c2p(i / 32, math.exp(-i / 32)) end
  corner_pts[#corner_pts + 1] = axes:c2p(1, 1)
  corner_pts[#corner_pts + 1] = axes:c2p(0, 1)
  corner_pts[#corner_pts + 1] = { fill_color = m.RED_E, fill_opacity = 0.75, stroke_width = 0 }
  local corner = m.Polygon(unpack(corner_pts))
  corner:set_stroke(nil, 0)
  local square = m.Polygon(axes:c2p(0, 1), axes:c2p(1, 1), axes:c2p(1, 0), axes:c2p(0, 0), { color = m.WHITE, stroke_width = 3 })
  scene:play(m.FadeIn(tail))
  scene:wait()
  scene:play(m.Create(square), m.FadeIn(corner), one:animate():move_to(square))
  scene:wait()
  scene:play(m.FadeOut(square), m.FadeOut(corner), m.FadeOut(tail), one:animate():move_to(axes:c2p(0.35, 0.35)),
    m.FadeOut(anti), m.FadeOut(rhs))
  -- Squish by 1/s.
  scene:section('Squish by 1/s', { source = 737 })
  local stretch = m.VGroup(L.tex('\\text{Squish by } \\frac{1}{{s}}', { font_size = 40 }),
    m.Arrow(m.RIGHT, m.LEFT, { buff = 0, color = m.YELLOW, stroke_width = 5 }))
  stretch:arrange(m.DOWN, m.MED_SMALL_BUFF):move_to(axes:c2p(0.5, 0.5) + m.vec(1.2, 0.3, 0))
  scene:play(m.FadeOut(simple), m.FadeIn(integral), m.FadeOut(eq_one), m.FadeOut(one))
  scene:play(m.ChangeValue(s, 5), m.FadeIn(stretch, { shift = 1.5 * m.LEFT }), m.FadeOut(arrow), { run_time = 8 })
  local rhs_s = L.tex('= \\frac{1}{{s}}', { font_size = 60, display = true })
  scene:play(m.FadeOut(stretch), area_word:animate():move_to(axes:c2p(0.6, 0.33)), m.FadeOut(equals),
    m.FadeIn(rhs_s:next_to(axes:c2p(0.6, 0.33) + m.vec(0.7, 0, 0), m.RIGHT)), { run_time = 2 })
  -- s to zero: the area blows up.
  scene:section('s near zero', { source = 755 })
  local dec = m.always_redraw(function()
    return m.Tex(string.format('= %.2f', 1 / s:get_value()), { font_size = 54 }):next_to(rhs_s, m.RIGHT)
  end)
  scene:add(dec)
  scene:play(m.ChangeValue(s, 0.05, { rate_func = function(t) return 1 - (1 - t) ^ 3 end }), { run_time = 6 })
  L.reorient(scene, 0, 0, { 15.36 - 6.1, 0, 0 }, 30, 3)
  scene:remove(dec)
  L.reorient(scene, 0, 0, { 0, 0, 0 }, 8, 3, { m.ChangeValue(s, 0.75), m.VGroup(area_word, rhs_s):animate():next_to(axes:c2p(0, 0), m.UR, m.MED_LARGE_BUFF) })

  -- TryADifferentInterpretation (cutaway).
  scene:section('Another interpretation', { source = 767 })
  local stash = {}
  for _, mob in ipairs(scene.mobjects) do stash[#stash + 1] = mob end
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  staging:teacher_says('Let us try an\\\\alternate\\\\interpretation')
  staging:play_student_changes({ 'pondering', 'thinking', 'pondering' }, { look_at = 3 * m.UP })
  scene:wait(8)
  scene:clear()
  scene:add(unpack(stash))

  -- Averages over unit intervals.
  scene:section('Average over a unit interval', { source = 783 })
  local avg = (1 - math.exp(-s:get_value())) / s:get_value()
  local v_lines = m.VGroup(m.DashedLine(axes:c2p(0, 0), axes:c2p(0, 1.25), { stroke_width = 1 }),
    m.DashedLine(axes:c2p(1, 0), axes:c2p(1, 1.25), { stroke_width = 1 }))
  local unit_int = L.tex('\\int_0^1 e^{-{s}t} dt', { font_size = 48, display = true }):move_to(v_lines, m.UP)
    :shift(0.6 * m.UP)
  local sv = s:get_value()
  local pile = L.area(axes, function(t) return math.exp(-sv * t) end, 0, 1)
  local flat_pile = L.area(axes, function() return avg end, 0, 1)
  scene:remove(area, graph_label, integral)
  scene:play(m.FadeOut(m.VGroup(area_word, rhs_s)), m.Create(v_lines), m.FadeIn(unit_int), m.FadeIn(pile))
  scene:wait()
  scene:play(m.Transform(pile, flat_pile, { rate_func = L.slosh(3) }), { run_time = 3 })
  local function avg_label(x0, x1, h)
    local word = m.Text(string.format('Average over [%d, %d]', x0, x1), { font_size = 22 })
    word:move_to(axes:c2p((x0 + x1) / 2, h / 2))
    if word:get_width() > 3.6 then word:set_width(3.6) end
    return word
  end
  local label1 = avg_label(0, 1, avg)
  scene:play(m.FadeIn(label1))
  scene:wait()
  local unit_line = m.Line(axes:c2p(0, 0), axes:c2p(1, 0), { color = m.YELLOW, stroke_width = 5 })
  local brace = m.Brace(unit_line, m.DOWN)
  local brace_label = m.Tex('1', { font_size = 60 }):next_to(brace, m.DOWN, m.SMALL_BUFF)
  scene:play(m.GrowFromCenter(brace), m.Create(unit_line), m.FadeIn(brace_label))
  -- Area = height.
  scene:section('Area equals height', { source = 794 })
  local height_line = m.Line(axes:c2p(0, 0), axes:c2p(0, avg), { color = m.RED, stroke_width = 5 })
  local eq = m.TexText('= Area = Width $\\times$ Height', { font_size = 40 }):next_to(unit_int, m.RIGHT)
  eq:add_background_rectangle({ buff = 0.25, fill_opacity = 1 })
  scene:play(m.FadeIn(eq), m.Create(height_line))
  scene:wait(2)
  local eq2 = m.TexText('= Area = Height', { font_size = 40 }):move_to(eq, m.LEFT)
  scene:play(m.Transform(eq, eq2))
  scene:wait()
  scene:play(m.ShowCreationThenDestruction(m.SurroundingRectangle(unit_int, { color = m.YELLOW }), { run_time = 2 }))
  local dots = m.VGroup()
  for i = 0, 29 do dots:add(m.Dot(axes:c2p(i / 29, math.exp(-sv * i / 29)), { radius = 0.06, color = m.WHITE })) end
  scene:play(m.LaggedStartMap(m.FadeIn, dots, { lag_ratio = 0.05 }))
  local flat_dots = m.VGroup()
  for i = 0, 29 do flat_dots:add(m.Dot(axes:c2p(i / 29, avg), { radius = 0.06, color = m.WHITE })) end
  scene:play(m.Transform(dots, flat_dots, { rate_func = L.slosh(2) }), { run_time = 3 })
  scene:play(m.FadeOut(dots), m.FadeOut(height_line), m.FadeOut(eq))
  -- The next interval, and the rest.
  scene:section('The next unit interval', { source = 816 })
  local piles, labels = m.VGroup(pile), m.VGroup(label1)
  local unit_group = m.VGroup(brace, unit_line, brace_label)
  local ints = m.VGroup(unit_int)
  for n = 1, 5 do
    local a = (math.exp(-sv * n) - math.exp(-sv * (n + 1))) / sv
    local vl = m.DashedLine(axes:c2p(n + 1, 0), axes:c2p(n + 1, 1.25), { stroke_width = 1 })
    local ui = n < 5 and L.tex(string.format('\\int_%d^%d e^{-{s}t} dt', n, n + 1), { font_size = 40, display = true })
      or m.Tex('\\cdots', { font_size = 90 })
    ui:move_to(m.vec(axes:c2p(n + 0.5, 0)[1], unit_int:get_y(), 0))
    local pl = L.area(axes, function() return a end, n, n + 1)
    local lab = avg_label(n, n + 1, a)
    if n == 1 then
      scene:play(m.Create(vl), m.FadeIn(ui), m.FadeIn(pl), unit_group:animate():shift(axes:c2p(1, 0) - axes:c2p(0, 0)))
      scene:play(m.FadeIn(lab))
      scene:wait()
      scene:section('Add up the averages', { source = 823 })
      L.reorient(scene, 0, 0, { 5.34 - 6.1 + 3, 2.63 - 3 + 1, 0 }, 13.89, 2, { m.FadeOut(unit_group) })
    else
      scene:play(m.Create(vl), m.FadeIn(ui), m.FadeIn(pl), m.FadeIn(lab), { run_time = 0.75 })
    end
    piles:add(pl)
    labels:add(lab)
    ints:add(ui)
  end
  local big_brace = m.Brace(ints, m.UP)
  local whole = L.tex('\\int_0^\\infty e^{-{s}t} dt', { font_size = 90, display = true }):next_to(big_brace, m.UP, m.LARGE_BUFF)
  scene:play(m.GrowFromCenter(big_brace), m.FadeIn(whole))
  local hv = m.VGroup()
  for _, pl in ipairs(piles.submobjects) do
    hv:add(m.Arrow(m.vec(pl:get_center()[1], pl:get_bottom()[2], 0), m.vec(pl:get_center()[1], pl:get_top()[2], 0),
      { buff = 0, color = m.RED, stroke_width = 6 }))
  end
  scene:play(m.LaggedStartMap(m.FadeOut, labels, { lag_ratio = 0.2 }), m.LaggedStartMap(m.FadeIn, hv, { lag_ratio = 0.2 }))
  local stacked = hv:copy()
  stacked:arrange(m.UP, m.SMALL_BUFF)
  local eq3 = m.Tex('=', { font_size = 120 }):next_to(whole, m.RIGHT, m.LARGE_BUFF)
  stacked:next_to(eq3, m.RIGHT, m.LARGE_BUFF)
  scene:play(m.TransformFromCopy(hv, stacked, { lag_ratio = 0.05 }), m.Write(eq3), { run_time = 2 })
end
