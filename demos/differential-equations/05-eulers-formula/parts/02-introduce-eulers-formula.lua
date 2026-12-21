-- WhyToWhat and IntroduceEulersFormula: "Why" turns into "what does this
-- even mean?"; e^{pi i} = -1 from half a turn of the unit circle, the
-- cliché, the many videos about it, and what e, pi and i stand for.
--
-- Adapted from 3Blue1Brown's "The Physics of Euler's Formula | Laplace
-- Transform Prelude" (_2025/laplace/prequel_equations.py and
-- exponentials.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE. The other channels' thumbnails are titled cards.
local m = require 'manim'
local C = require 'parts.common'
local I = require 'parts.intro'

return function(scene)
  -- WhyToWhat, laid over a screen showing the s-plane and e^{st}.
  scene:section('Why, and what does it mean', { source = 52 })
  C.fresh(scene)
  local planes, exp_st = I.why_planes()
  planes:set_width(m.FRAME_WIDTH - 1)
  scene:add(planes)
  scene:wait(4.5)
  local bg = m.FullScreenRectangle():set_fill(m.GREY_E, 1):set_stroke(nil, 0):scale(3)
  local screen = m.ScreenRectangle({ height = 5.2 }):set_fill(m.BLACK, 1):set_stroke(m.WHITE, 2)
  screen:move_to(m.DOWN * 0.9)
  scene:remove(planes)
  scene:add(bg, screen, planes)
  scene:play(m.FadeIn(bg), m.FadeIn(screen), planes:animate():set_width(screen:get_width() - 0.6):move_to(screen))
  local why = m.Text('Why', { font_size = 90 }):to_edge(m.UP)
  local what = m.Text('Wait, what does this even mean?', { font_size = 72 }):to_edge(m.UP)
  scene:play(m.FadeIn(why, { shift = m.UP }))
  scene:wait(2.5)
  scene:play(m.ReplacementTransform(why, what))
  local arrow = m.Arrow(what:get_bottom() + m.RIGHT * 2, exp_st:get_top(), { color = m.YELLOW })
  scene:play(m.GrowArrow(arrow), m.Indicate(exp_st))
  scene:wait()

  -- IntroduceEulersFormula
  scene:section("Euler's formula", { source = 67 })
  C.fresh(scene)
  local plane = m.ComplexPlane({ x_range = { -2, 2 }, y_range = { -2, 2 }, width = 6, height = 6,
    background_line_style = { stroke_color = m.BLUE, stroke_width = 1 } })
  plane:to_edge(m.LEFT)
  local unit = plane.x_axis:get_unit_size()
  local labels = m.VGroup(
    m.Tex('1', { font_size = 36 }):next_to(plane:n2p(1, 0), m.DR, m.SMALL_BUFF),
    m.Tex('-1', { font_size = 36 }):next_to(plane:n2p(-1, 0), m.DL, m.SMALL_BUFF),
    m.Tex('i', { font_size = 36 }):next_to(plane:n2p(0, 1), m.UL, m.SMALL_BUFF),
    m.Tex('-i', { font_size = 36 }):next_to(plane:n2p(0, -1), m.DL, m.SMALL_BUFF))
  plane:add(labels)
  scene:add(plane)

  local arc = m.Arc({ start_angle = 0, angle = C.PI, radius = unit, arc_center = plane:n2p(0, 0),
    color = m.RED, stroke_width = 5 })
  local t = m.ValueTracker(0)
  local t_dec = m.always_redraw(function()
    local v = t:get_value()
    return m.DecimalNumber(v, { color = m.RED }):move_to(plane:n2p(C.polar(1.3, 0.9 * v)))
  end)
  scene:play(m.Create(arc, { run_time = 2 }), m.ChangeValue(t, C.PI, { run_time = 2 }), m.VFadeIn(t_dec))
  local pi = m.Tex('\\pi', { font_size = 72, color = m.RED })
  pi:move_to(plane:n2p(C.polar(1.3, 0.9 * C.PI)))
  scene:play(m.VFadeOut(t_dec), m.FadeIn(pi), { run_time = 0.5 })

  -- Write formula
  local formula = m.Tex('e^{' .. C.c(m.RED, '\\pi') .. C.c(m.BLUE, 'i') .. '} = -1', { font_size = 90 })
  formula:set_x(m.FRAME_WIDTH / 4):to_edge(m.UP)
  local cliche = m.Text('Cliché?', { font_size = 72 }):next_to(formula, m.DOWN, m.LARGE_BUFF)
  local randy = m.Randolph({ height = 2 })
  randy:next_to(plane, m.RIGHT, m.LARGE_BUFF, m.DOWN)
  scene:play(m.TransformFromCopy(pi, formula, { run_time = 3 }))
  scene:wait()
  scene:play(m.FadeIn(cliche, { lag_ratio = 0.1, run_time = 3 }), m.FadeIn(randy),
    m.PiCreatureSays(randy, 'This again?', { target_mode = 'sassy' }))
  scene:play(m.Blink(randy))

  -- Show many thumbnails
  local channels = { 'Mathologer', 'Welch Labs', '3Blue1Brown', 'Khan Academy', 'Numberphile',
    '3Blue1Brown', 'Another video', 'Po-Shen Loh' }
  local thumbnails = m.VGroup()
  for i, name in ipairs(channels) do
    local card = C.card(name, "a video on $e^{\\pi i} = -1$", { height = 2.25 })
    thumbnails:add(card)
  end
  thumbnails:arrange(m.DOWN, -0.8)
  for i = 5, 8 do thumbnails[i]:shift(m.UP * (thumbnails[1]:get_y() - thumbnails[5]:get_y() - 0.5)) end
  thumbnails:to_corner(m.UL)
  for i, tn in ipairs(thumbnails.submobjects) do tn:shift(m.RIGHT * 0.4 * (i - 1)) end
  local plane_group = m.VGroup(plane, arc, pi)
  local target = plane_group:copy():set_width(3.5):next_to(formula, m.DOWN, m.MED_LARGE_BUFF)
  scene:play(m.RemovePiCreatureBubble(randy, { target_mode = 'raise_left_hand', look_at = thumbnails }),
    plane_group:animate({ run_time = 2 }):replace(target),
    m.FadeOut(cliche, { shift = m.RIGHT * 3 }),
    m.LaggedStartMap(m.FadeIn, thumbnails, { lag_ratio = 0.5, run_time = 3 }))

  -- Fail to explain
  local q_marks = m.Tex('???', { font_size = 90 })
  local ft = formula:copy()
  m.VGroup(ft, q_marks):arrange(m.DOWN, m.MED_LARGE_BUFF):center()
  local moves = {}
  for i, tn in ipairs(thumbnails.submobjects) do
    local angle = C.TAU * (i - 1) / 8
    local spot = m.vec(1.5 * 3 * math.cos(angle), 3 * math.sin(angle), 0)
    moves[#moves + 1] = tn:animate({ run_time = 2 }):set_height(1.75):move_to(spot)
  end
  moves[#moves + 1] = m.FadeOut(randy, { shift = m.DOWN })
  moves[#moves + 1] = m.FadeOut(plane_group, { shift = m.DOWN })
  moves[#moves + 1] = formula:animate():move_to(ft:get_center())
  moves[#moves + 1] = m.Write(q_marks)
  scene:play(unpack(moves))
  scene:wait()
  scene:play(m.LaggedStartMap(m.FadeOut, thumbnails, { lag_ratio = 0.5, run_time = 4 }))
  scene:wait()

  -- Show constant meanings
  local circle = m.Circle({ radius = 1, color = m.WHITE, stroke_width = 1 }):to_edge(m.UP, m.LARGE_BUFF)
  local half = m.Arc({ start_angle = 0, angle = C.PI, radius = 1, arc_center = circle:get_center(),
    color = m.RED, stroke_width = 5 })
  local radius = m.Line(circle:get_center(), circle:get_right(), { stroke_width = 1 })
  local radius_label = m.Tex('1', { font_size = 24 }):next_to(radius, m.DOWN, m.SMALL_BUFF)
  local pi_label = m.Tex('\\pi', { color = m.RED }):next_to(circle, m.UP, m.SMALL_BUFF)
  local circle_group = m.VGroup(circle, half, radius_label, radius, pi_label)
  local i_eq = m.Tex(C.c(m.BLUE, 'i') .. '^2 = -1', { font_size = 90 }):move_to(circle):set_x(5)
  local e_ghost = m.Tex('e', { font_size = 90 }):move_to(formula)
  scene:play(formula:animate():shift(m.DOWN), m.FadeOut(e_ghost, { shift = m.UP * 3 + m.LEFT * 5 }),
    m.FadeOut(q_marks, { shift = m.DOWN }))
  scene:play(m.FadeIn(pi_label), m.LaggedStartMap(m.FadeIn, m.VGroup(circle, radius, radius_label)), m.Create(half))
  scene:play(m.Write(i_eq))
  scene:wait()
  local i_rect = m.SurroundingRectangle(formula, { buff = 0.05, color = m.YELLOW, stroke_width = 2 })
  local q2 = m.Tex('???', { font_size = 24, color = m.YELLOW }):next_to(i_rect, m.UP, m.SMALL_BUFF)
  scene:play(m.Create(i_rect), m.FadeIn(q2, { shift = m.UP * 0.25 }))
  scene:wait()
  scene:play(m.FadeOut(circle_group), m.FadeOut(i_eq), m.FadeOut(i_rect), m.FadeOut(q2), { run_time = 2 })
  scene:wait()
end
