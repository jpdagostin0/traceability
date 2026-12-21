-- ShowSecondTerm: "Now for something fun!", a geometric view of the
-- second-order term. A TeacherStudentsScene with stand-in pi creatures.
--
-- Adapted from 3Blue1Brown's "Taylor series" (_2017/eoc/chapter10.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Something fun', { source = 866 })
  scene:clear()
  local colors = { m.BLUE, m.YELLOW, m.GREEN }
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  local teacher = staging:get_teacher()
  local polynomial = m.Tex('f(a)', '+', '\\frac{df}{dx}(a)', '(x - a)', '+', '\\frac{d^2 f}{dx^2}(a)', '(x - a)^2')
  polynomial[1]:set_color(colors[1])
  polynomial[3]:set_color(colors[2])
  polynomial[6]:set_color(colors[3])
  polynomial:next_to(teacher, m.UL)
  polynomial:shift(m.MED_LARGE_BUFF * m.UP)
  local second_term = m.VGroup(polynomial[6], polynomial[7])
  local box = m.Rectangle({ color = colors[3], stroke_color = colors[3], width = second_term:get_width() * 1.1,
    height = second_term:get_height() * 1.2 })
  box:move_to(second_term)
  local words = m.TexText('Geometric view')
  words:next_to(box, m.UP)
  local t0 = scene.time
  staging:teacher_says('Now for \\\\ something fun!', { target_mode = 'hooray' })
  scene:wait(2)
  scene:play(m.RemovePiCreatureBubble(teacher, { target_mode = 'raise_right_hand' }), m.Write(polynomial))
  staging.bubbles[teacher] = nil
  scene:play(m.Create(box), m.FadeIn(words))
  staging:play_student_changes({ 'pondering', 'pondering', 'pondering' }, { look_at = polynomial })
  scene:wait(3)

  -- The video cuts to chapter 8's integral picture here (an edit): a still
  -- of v(t) = t(8 - t) with the area s(T) and a sliver ds.
  scene:wait(math.max(0, t0 + 16 - scene.time))
  local title = m.TexText('Chapter 8: Integrals'):to_edge(m.UP)
  local screen = m.Screen({ height = 6, content = function()
    local axes = m.Axes({ x_range = { 0, 9, 1 }, y_range = { 0, 25, 5 }, width = 5.6, height = 2.8,
      axis_config = { color = m.GREY_B } })
    local v = function(t) return t * (8 - t) end
    local graph = axes:plot(v, { x_range = { 0, 8 }, color = m.GREEN_B, stroke_width = 2 })
    local T, dT = 6.25, 0.25
    local area = axes:get_riemann_rectangles(graph, { x_range = { 0, T }, dx = 0.05, stroke_width = 0,
      colors = { m.BLUE_E, m.GREEN_E }, fill_opacity = 0.8 })
    local sliver = axes:get_riemann_rectangles(graph, { x_range = { T, T + dT }, dx = dT, stroke_width = 0,
      colors = { 0xC0D850 }, fill_opacity = 1 })
    local nums = m.VGroup()
    for y = 5, 25, 5 do nums:add(m.Tex(tostring(y), { font_size = 16 }):next_to(axes:c2p(0, y), m.LEFT, 0.1)) end
    local t_label = m.Tex('t', { font_size = 20 }):next_to(axes:c2p(9, 0), m.RIGHT, 0.1)
    local s_label = m.Tex('s(T)', '= \\int_0^T v(t)\\,dt', { font_size = 20 }):move_to(axes:c2p(5.5, 23))
    s_label[1]:set_color(m.BLUE)
    local ds = m.Tex('ds', { font_size = 20, color = m.BLUE }):move_to(axes:c2p(7.4, 17))
    local v_label = m.Tex('v(t) = t(8 - t)', { font_size = 20 }):next_to(axes:c2p(7.6, 10), m.RIGHT, 0.1)
    local dT_label = m.Tex('dT', { font_size = 18 }):next_to(axes:c2p(T + dT / 2, 0), m.DOWN, 0.1)
    local arrows = m.VGroup(
      m.Arrow(s_label:get_bottom(), axes:c2p(4, 8), { color = m.WHITE, stroke_width = 2, buff = 0.05 }),
      m.Arrow(ds:get_bottom(), axes:c2p(T + dT / 2, 12), { color = m.WHITE, stroke_width = 2, buff = 0.05 }))
    return m.VGroup(axes, area, sliver, graph, nums, t_label, s_label, ds, v_label, dT_label, arrows)
  end })
  screen:next_to(title, m.DOWN)
  scene:play(m.FadeOut(m.VGroup(polynomial, box, words, staging:get_pi_creatures())), m.Write(title),
    m.FadeIn(screen))
  scene:wait(3)
end
