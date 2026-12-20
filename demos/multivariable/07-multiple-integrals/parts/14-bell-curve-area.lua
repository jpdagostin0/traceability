-- BellCurveArea: the area under e^{-x^2} as an integral, and no antiderivative.
--
-- Adapted from 3Blue1Brown's "Why pi is in the normal distribution (beyond
-- integral tricks)" (_2023/gauss_int/integral.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- The TeacherStudentsScene "Usually" (supplements.py) is a cutaway in the
-- middle, as in the video.
local m = require 'manim'
local C = require 'parts.common'
local exp = math.exp

--- supplements.py Usually: "At least, usually".
local function usually(scene)
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  staging:play_student_changes({ 'pondering', 'pondering', 'pondering' }, { look_at = m.UP * 2 })
  staging:teacher_says('At least, usually')
  staging:play_student_changes({ 'erm', 'confused', 'sassy' })
  scene:wait(3)
end

return function(scene)
  C.start(scene, 'The area under a bell curve', 231)
  local axes = m.NumberPlane({ x_range = { -4, 4, 1 }, y_range = { 0, 1.5, 0.5 }, width = 14, height = 5,
    background_line_style = { stroke_color = m.GREY_C, stroke_width = 2, stroke_opacity = 0.5 } })
  axes.x_axis:add_numbers(nil, { font_size = 24 })
  axes:to_edge(m.DOWN)
  local y_numbers = m.VGroup()
  for _, y in ipairs({ 0.5, 1.0, 1.5 }) do
    y_numbers:add(m.DecimalNumber(y, { num_decimal_places = 1, font_size = 36 }):next_to(axes:c2p(0, y), m.LEFT, m.SMALL_BUFF))
  end
  local f = function(x) return exp(-x * x) end
  local graph = axes:plot(f, { color = m.BLUE, stroke_width = 3, samples = 160 })
  local t2c = { tex_to_color_map = { x = m.BLUE } }
  local graph_label = C.ctex('e^{-{x}^2}', { font_size = 72 })
  graph_label:next_to(graph:point_from_proportion(0.6), m.UR)

  scene:add(axes, y_numbers)
  scene:play(m.Create(graph))
  scene:play(m.Write(graph_label))
  scene:wait()

  -- Show integral
  local integral = C.row(C.ctex('\\int_{-\\infty}^\\infty', { display = true }), C.ctex('e^{-{x}^2}', { display = true }),
    C.ctex('d{x}', { display = true }))
  integral:to_edge(m.UP)
  local int_sign, int_body, int_dx = integral[1], integral[2], integral[3]
  local area = axes:get_area_under_graph(graph, { x_range = { -4, 4 } }):set_fill(m.BLUE, 0.5):set_stroke(nil, 0)
  scene:play(m.FadeIn(area))
  scene:wait()
  scene:play(m.Write(int_sign), m.FadeTransform(graph_label:copy(), int_body))
  scene:play(m.FadeIn(int_dx))
  scene:wait()

  -- Show rectangles
  local colors = { m.BLUE_E, m.BLUE_D, m.TEAL_D, m.TEAL_E }
  local function riemann(dx)
    return axes:get_riemann_rectangles(graph, { dx = dx, colors = colors, stroke_color = m.WHITE, stroke_width = 1,
      fill_opacity = 0.75, x_range = { -4, 4 } })
  end
  local rects = riemann(0.2)
  local n = #rects.submobjects
  local rect = rects[math.floor(n / 2) - 2]:copy():set_opacity(1)
  local brace = m.Brace(rect, m.UP, { buff = m.SMALL_BUFF })
  local dx_label = C.ctex('d{x}'):next_to(brace, m.UP, m.SMALL_BUFF)

  scene:section('Rectangles of width dx', { source = 237 })
  scene:play(
    m.FadeIn(rects, { lag_ratio = 0.1, run_time = 3 }),
    m.FadeOut(area, { run_time = 2 }),
    m.ApplyMethod(graph_label, function(l) l:shift(m.SMALL_BUFF * m.UR) end, { run_time = 2 })
  )
  scene:wait()
  scene:play(
    m.ApplyMethod(rects, function(r) r:set_opacity(0.1) end),
    m.FadeOut(y_numbers),
    m.FadeIn(rect)
  )
  scene:wait()
  scene:play(m.ApplyMethod(graph_label, function(l) l:set_height(0.5):next_to(rect, m.LEFT, m.SMALL_BUFF) end))
  scene:play(m.FlashAround(int_body, { time_width = 1, run_time = 1.5 }))
  scene:wait()
  scene:section('The width dx', { source = 251 })
  scene:play(m.GrowFromCenter(brace), m.FadeIn(dx_label, { shift = 0.5 * m.UP }))
  scene:play(m.FlashAround(int_dx, { time_width = 1, run_time = 1.5 }))
  scene:wait()

  -- Show addition
  scene:section('Adding up the rectangles', { source = 254 })
  scene:play(
    m.ApplyMethod(graph_label, function(l) l:set_height(0.7):next_to(graph:point_from_proportion(0.4), m.UL) end),
    m.Transform(rects, riemann(0.2)),
    m.FadeOut(rect)
  )
  scene:wait()
  local bumps = {}
  for i, r in ipairs(rects.submobjects) do
    bumps[i] = m.ApplyMethod(r, function(c) c:shift(0.25 * m.UP):set_color(m.YELLOW) end, { rate_func = m.there_and_back })
  end
  bumps[#bumps + 1] = { run_time = 5, lag_ratio = 0.1 }
  scene:play(
    m.LaggedStart(unpack(bumps)),
    m.LaggedStart(m.FlashAround(m.VGroup(int_body, int_dx), { time_width = 1 }), m.FlashAround(int_sign, { time_width = 1 }),
      { lag_ratio = 0.25, run_time = 5 })
  )
  scene:wait()

  -- Thinner rectangles
  scene:section('Thinner and thinner', { source = 260 })
  local unit = axes.x_axis:get_unit_size()
  local corner = brace:get_corner(m.DL)
  -- manim's Transform splits each rectangle into the thinner ones it
  -- covers (align_submobjects); ours pairs leaves by index, which squeezes
  -- the old rectangles to the left. Split them first: slice i of k.
  local function split(old, k)
    local leaves, out = old.submobjects, m.VGroup()
    local n = #leaves
    for i = 1, n do
      local r = math.floor(i * k / n) - math.floor((i - 1) * k / n)
      local w = leaves[i]:get_width()
      for c = 0, r - 1 do
        out:add(leaves[i]:copy():stretch(1 / r, 1, { about_edge = m.LEFT }):shift((c * w / r) * m.RIGHT))
      end
    end
    return out
  end
  for _, dx in ipairs({ 0.1, 0.075, 0.05, 0.03, 0.02, 0.01, 0.005 }) do
    local new_rects = riemann(dx)
    new_rects:set_fill(nil, 0.7)
    local new_brace = m.Brace(m.Line(corner, corner + m.RIGHT * dx * unit), m.UP, { buff = 0 })
    new_brace:move_to(corner, m.DL)
    local pieces = split(rects, #new_rects.submobjects)
    scene:remove(rects)
    scene:add(pieces)
    rects = pieces
    scene:play(
      m.Transform(rects, new_rects),
      m.Transform(brace, new_brace),
      m.ApplyMethod(dx_label, function(l) l:next_to(new_brace, m.UP, m.SMALL_BUFF) end)
    )
  end
  scene:play(m.FadeOut(brace), m.FadeOut(dx_label), m.Create(graph:copy()))

  scene:section('Usually', { source = 276 })
  C.cutaway(scene, usually)

  -- Indefinite integral
  scene:section('An antiderivative?', { source = 280 })
  local equals = m.Tex('=')
  equals:move_to(integral):shift(0.5 * m.UP)
  local body = m.VGroup(int_body, int_dx)
  local box = m.SurroundingRectangle(body, { color = m.TEAL, stroke_width = 2, fill_color = m.GREY_E, fill_opacity = 1 })
  box:next_to(equals, m.RIGHT)
  local q_marks = m.Tex('???')
  q_marks:set_height(0.6 * box:get_height())
  q_marks:move_to(box)
  local answer_box = m.VGroup(box, q_marks)
  local body_target = body:copy():next_to(equals, m.LEFT)
  scene:move_camera({ zoom = 8 / 9, focus = 0.5 * m.UP, run_time = 1, added_anims = {
    m.ApplyMethod(body, function(b) b:next_to(equals, m.LEFT) end),
    m.ApplyMethod(int_sign, function(s) s:next_to(body_target, m.LEFT, m.SMALL_BUFF) end),
    m.FadeIn(equals),
    m.Write(answer_box),
  } })
  -- The integral sign squeezes away: an indefinite integral.
  scene:play(m.FadeOut(int_sign, { scale = 0.2 }))

  -- Arrows
  local int_box = m.SurroundingRectangle(body, { color = m.BLUE, stroke_width = 2 })
  local arc = -0.5 * math.pi
  local low_arrow = m.CurvedArrow(answer_box:get_bottom(), int_box:get_bottom(), { buff = 0.25, angle = arc })
  local top_arrow = m.CurvedArrow(int_box:get_top(), answer_box:get_top(), { buff = 0.25, angle = arc })
  local low_words = m.Text('Derivative', { font_size = 30 }):next_to(low_arrow, m.DOWN, m.MED_SMALL_BUFF)
  local top_words = m.Text('Antiderivative', { font_size = 30 }):next_to(top_arrow, m.UP, m.MED_SMALL_BUFF)
  scene:play(
    m.Create(low_arrow),
    m.FadeIn(low_words, { shift = 0.5 * m.LEFT }),
    m.FadeTransform(box:copy(), int_box)
  )
  scene:wait()
  scene:play(m.Create(top_arrow), m.FadeIn(top_words, { shift = 0.5 * m.RIGHT }))
  scene:wait()

  -- Impossible
  scene:section('Impossible', { source = 292 })
  local impossible = m.Text('Impossible!', { font_size = 72, color = m.RED })
  impossible:next_to(answer_box, m.RIGHT)
  local functions = m.VGroup(
    m.Tex('a_n x^n + \\cdots a_1 x + a_0', t2c),
    m.Tex('\\sin(x), \\cos(x), \\tan(x)', t2c),
    m.Tex('b^x', t2c),
    m.Tex('\\vdots')
  )
  functions:arrange(m.DOWN, m.MED_LARGE_BUFF, { aligned_edge = m.LEFT })
  functions:set_height(2.5)
  functions:next_to(impossible, m.RIGHT, m.LARGE_BUFF)
  scene:play(m.FadeIn(impossible, { scale = 0.5, rate_func = m.rush_into }))
  scene:wait()
  scene:move_camera({ focus = 0.5 * m.UP + 4 * m.RIGHT, run_time = 3,
    added_anims = { m.LaggedStartMap(m.FadeIn, functions, { shift = m.DOWN, lag_ratio = 0.5, run_time = 3 }) } })
  scene:wait()
end
