-- NextVideoWrapper: a frame for the next chapters' preview. The video shows
-- footage of chapters 2 and 3 in it; stills of them are drawn here (a
-- distance graph with the derivative's definition, the square x^2 growing
-- by dx).
--
-- Adapted from 3Blue1Brown's "The essence of calculus" (_2017/eoc/chapter1.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

-- Chapter 2: s(t) with a secant step and the derivative's definition.
local function chapter2()
  -- Built at twice the screen's size so the tick numbers come out small.
  local axes = m.GraphAxes({
    x_min = 0, x_max = 10, x_axis_width = 11.2, x_labeled_nums = { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10 },
    y_min = 0, y_max = 100, y_axis_height = 6.4, y_tick_frequency = 10,
    y_labeled_nums = { 10, 20, 30, 40, 50, 60, 70, 80, 90, 100 }, graph_origin = m.DOWN * 3.4 + m.LEFT * 6,
    x_axis_label = '', y_axis_label = '',
  })
  local function s(t) return 45 * m.sigmoid_smooth(t / 4) + 45 * m.sigmoid_smooth((t - 5.5) / 4) end
  local graph = axes:get_graph(s, { x_range = { 0, 10 }, color = m.BLUE })
  local label = m.Tex('s(t)'):set_color(m.BLUE):next_to(axes:c2p(10, s(10)), m.RIGHT, m.SMALL_BUFF)
  local t, dt = 7, 1
  local p1, p2 = axes:c2p(t, s(t)), axes:c2p(t + dt, s(t + dt))
  local c = m.RIGHT * p2[1] + m.UP * p1[2]
  local dt_line = m.Line(p1, c, { color = m.YELLOW })
  local ds_line = m.Line(c, p2, { color = m.BLUE })
  local dt_label = m.Tex('dt'):set_color(m.YELLOW):next_to(dt_line, m.DOWN, m.SMALL_BUFF)
  local ds_label = m.Tex('ds'):set_color(m.BLUE):next_to(ds_line, m.RIGHT, m.SMALL_BUFF)
  local title = m.TexText('Derivative')
  local formula = m.Tex('\\frac{ds}{dt}(t) = \\frac{s(t + dt) - s(t)}{dt}')
  local limit = m.Tex('dt \\to 0')
  local def = m.VGroup(title, formula, limit):arrange(m.DOWN, m.SMALL_BUFF):scale(0.8)
  local box = m.SurroundingRectangle(def, { color = m.WHITE, buff = m.SMALL_BUFF, stroke_width = 2 })
  local card = m.VGroup(box, def):next_to(axes:c2p(0, 100), m.RIGHT, m.MED_LARGE_BUFF, m.UP)
  return m.VGroup(axes, graph, label, dt_line, ds_line, dt_label, ds_label, card)
end

-- Chapter 3: the square of side x, nudged by dx, and Morty.
local function chapter3()
  local x, dx = 1.6, 0.15
  local square = m.Square({ side_length = x, stroke_width = 0, fill_color = m.GREEN, fill_opacity = 0.75 })
  square:move_to(m.LEFT * 2.2 + m.UP * 0.3)
  local style = { stroke_width = 0, fill_color = m.YELLOW, fill_opacity = 0.9 }
  local function rect(w, h)
    local o = { width = w, height = h }
    for k, v in pairs(style) do o[k] = v end
    return m.Rectangle(o)
  end
  local right = rect(dx, x):next_to(square, m.RIGHT, 0)
  local bottom = rect(x, dx):next_to(square, m.DOWN, 0)
  local corner = rect(dx, dx):next_to(square, m.DR, 0)
  local x2 = m.Tex('x^2'):scale(0.6):move_to(square)
  local b_brace = m.Brace(bottom, m.DOWN)
  local b_label = b_brace:get_tex('x'):scale(0.6)
  local d_brace = m.Brace(corner, m.DOWN)
  local d_label = d_brace:get_tex('dx'):scale(0.6)
  local r_brace = m.Brace(right, m.RIGHT)
  local r_label = r_brace:get_tex('x'):scale(0.6)
  local formula = m.Tex('f(x) = x^2'):scale(0.6):move_to(m.UP * 1.4 + m.RIGHT * 0.6)
  local morty = m.Mortimer():set_height(1.6):move_to(m.RIGHT * 2.3 + m.DOWN * 1)
  morty:look_at(square)
  return m.VGroup(square, right, bottom, corner, x2, b_brace, b_label, d_brace, d_label, r_brace, r_label, formula,
    morty)
end

return function(scene)
  scene:section('Next: derivatives', { source = 868 })
  scene:clear()
  local titles = {}
  for k, entry in ipairs({ { 2, 'The paradox of the derivative' }, { 3, 'Derivative formulas through geometry' } }) do
    titles[k] = m.TexText('Chapter ' .. entry[1] .. ':', entry[2], { arg_separator = ' ' }):to_edge(m.UP)
  end
  local screens = {
    m.Screen({ height = 1.5 * m.FRAME_HEIGHT / 2, content = chapter2 }),
    m.Screen({ height = 1.5 * m.FRAME_HEIGHT / 2, content = chapter3 }),
  }
  for _, screen in ipairs(screens) do screen:next_to(m.VGroup(titles[1], titles[2]), m.DOWN) end
  scene:add(titles[1])
  scene:play(m.Create(screens[1].frame), m.FadeIn(screens[1].content))
  scene:wait(3)
  scene:play(m.Transform(titles[1], titles[2]), m.FadeOut(screens[1].content), m.FadeIn(screens[2].content))
  scene:wait(3)
end
