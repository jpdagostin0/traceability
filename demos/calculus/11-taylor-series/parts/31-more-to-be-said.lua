-- MoreToBeSaid: Lagrange error bounds, convergence tests, ...; more to
-- learn about everything. A TeacherStudentsScene with stand-in pi creatures.
--
-- Adapted from 3Blue1Brown's "Taylor series" (_2017/eoc/chapter10.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('More to learn', { source = 1256 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  local randy = staging:get_students()[2]
  local words = m.TexText('Lagrange error bounds, ', 'convergence tests, ', '$\\dots$')
  words[1]:set_color(m.BLUE)
  words[2]:set_color(m.GREEN)
  words:to_edge(m.UP)
  local fade_rect = m.Rectangle({ width = m.FRAME_WIDTH, height = m.FRAME_HEIGHT, stroke_width = 0,
    fill_color = m.BLACK, fill_opacity = 0.7 })
  -- The screen shows clips of earlier chapters in the video: the limit
  -- behind the derivative of x^3 at 2, then cos(x) and its quadratic
  -- approximation (stills here).
  local function limit_still()
    local axes = m.Axes({ x_range = { -8, 6, 2 }, y_range = { 0, 22, 5 }, width = 4.6, height = 3.4,
      axis_config = { color = m.GREY_B } })
    local q = function(h) return h * h + 6 * h + 12 end
    local graph = axes:plot(q, { x_range = { -7.6, 1.2 }, color = m.BLUE, stroke_width = 2 })
    local lines = m.VGroup()
    for _, h in ipairs({ 0, 1 }) do
      lines:add(m.DashedLine(axes:c2p(h, 0), axes:c2p(h, 22), { stroke_width = 1 }))
      lines:add(m.DashedLine(axes:c2p(-6, q(h)), axes:c2p(5, q(h)), { stroke_width = 1 }))
    end
    local lim = m.Tex('\\lim_{h \\to 0} \\frac{(2+h)^3 - (2)^3}{h} = 12', { font_size = 20 })
    lim:next_to(axes:c2p(0.4, 21), m.RIGHT, 0.1)
    local h_label = m.Tex('h', { font_size = 20 }):next_to(axes:c2p(4.5, 0), m.UP, 0.2)
    return m.VGroup(axes, lines, graph, lim, h_label)
  end
  local function cos_still()
    local axes = m.Axes({ x_range = { -7, 7, 1 }, y_range = { -1.5, 1.5, 1 }, width = 6.4, height = 2.2,
      axis_config = { color = m.GREY_B } })
    local cos = axes:plot(math.cos, { color = m.BLUE, stroke_width = 2 })
    local quad = axes:plot(function(x) return 1 - x * x / 2 end, { x_range = { -2.3, 2.3 }, color = m.GREEN,
      stroke_width = 2 })
    local lines = m.VGroup(m.DashedLine(axes:c2p(-0.6, -1.5), axes:c2p(-0.6, 1.5), { stroke_width = 1 }),
      m.DashedLine(axes:c2p(0.6, -1.5), axes:c2p(0.6, 1.5), { stroke_width = 1 }))
    local dot = m.Dot(axes:c2p(0, 1), { radius = 0.05, color = m.YELLOW })
    local labels = m.VGroup()
    for _, pair in ipairs({ { -math.pi, '-\\pi' }, { math.pi, '\\pi' }, { 2 * math.pi, '2\\pi' } }) do
      labels:add(m.Tex(pair[2], { font_size = 18 }):next_to(axes:c2p(pair[1], 0), m.DOWN, 0.08))
    end
    local left = m.TexText('Derivative \\\\ information \\\\ at a point', { font_size = 18 })
    local right = m.TexText('Output \\\\ information \\\\ near that point', { font_size = 18 })
    local arrow = m.Arrow(m.LEFT, m.RIGHT, { color = m.YELLOW, stroke_width = 2, buff = 0, tip_length = 0.1 })
    arrow:set_width(0.8)
    local words = m.VGroup(left, arrow, right):arrange(m.RIGHT, 0.15)
    words:next_to(axes, m.UP, 0.05)
    return m.VGroup(axes, lines, cos, quad, dot, labels, words)
  end
  local rect = m.Screen({ height = m.FRAME_HEIGHT / 2, content = limit_still })
  rect:to_corner(m.UR)
  local rect2 = m.Screen({ height = m.FRAME_HEIGHT / 2, content = cos_still })
  rect2:move_to(rect)
  staging:teacher_says("There's still \\\\ more to learn!", { target_mode = 'surprised' })
  for i = 1, 3 do
    scene:play(m.FadeIn(words[i]))
    scene:wait()
  end
  staging:teacher_says('About everything')
  staging:play_student_changes({ 'pondering', 'pondering', 'pondering' })
  scene:wait()
  staging:remove_bubbles()
  scene:play(m.FadeOut(words), m.FadeIn(fade_rect))
  scene:add(randy)
  scene:play(randy:animate():change('happy', rect))
  scene:play(m.Create(rect))
  scene:wait(4)
  scene:section('The fundamental intuition', { source = 1288 })
  scene:play(m.Blink(randy), m.FadeIn(rect2))
  scene:wait(2)
end
