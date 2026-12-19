-- VectorAdditionNumerically: (1, 2) + (3, -1) as a four-step walk,
-- reordered into all the rightward steps and then all the vertical ones:
-- the sum's coordinates are the sums of the coordinates. The pi creature is
-- a stand-in (see manim/creatures.lua).
--
-- Adapted from 3Blue1Brown's "Vectors" (_2016/eola/chapter1.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Addition, numerically', { source = 362 })
  scene:clear()
  local plus, equals = m.Tex('+'), m.Tex('=')
  local randy = m.Randolph()
  randy:set_height(1)
  randy:shift(-randy:get_bottom())

  local axes = scene:add_axes()
  local y_axis = axes.y_axis

  local v1 = scene:add_vector({ 1, 2 })
  local coords1, x_line1, y_line1 = scene:vector_to_coords(v1, { clean_up = false })
  scene:play(m.ApplyFunction(function(c) return c:next_to(y_axis, m.RIGHT):to_edge(m.UP) end, coords1))
  plus:next_to(coords1, m.RIGHT)

  local v2 = scene:add_vector({ 3, -1 }, { color = m.MAROON_B })
  local coords2, x_line2, y_line2 = scene:vector_to_coords(v2, { clean_up = false })
  scene:wait()
  local shift = v1:get_end()
  scene:play(coords2:animate():next_to(plus, m.RIGHT), m.Write(plus, { run_time = 1 }),
    v2:animate():shift(shift), x_line2:animate():shift(shift), y_line2:animate():shift(shift))
  equals:next_to(coords2, m.RIGHT)
  scene:wait()

  scene:section('A four-step path', { source = 377 })
  scene:play(m.FadeIn(randy))
  for _, step in ipairs({ m.RIGHT, m.UP * 2, m.RIGHT * 3, m.DOWN }) do
    scene:play(randy:animate({ run_time = 1.5 }):shift(step))
  end
  scene:wait()
  scene:play(randy:animate():shift(-randy:get_bottom()))

  scene:section('Rightward first, then vertical', { source = 386 })
  scene:play(x_line2:animate():shift(m.DOWN * 2))
  scene:play(y_line1:animate():shift(m.RIGHT * 3))
  for _, step in ipairs({ m.RIGHT * 4, m.UP * 2, m.DOWN }) do
    scene:play(randy:animate():shift(step))
  end
  scene:play(m.FadeOut(randy))
  scene:remove(randy)
  local one_brace = m.Brace(x_line1)
  local three_brace = m.Brace(x_line2)
  local one = m.Tex('1'):next_to(one_brace, m.DOWN)
  local three = m.Tex('3'):next_to(three_brace, m.DOWN)
  scene:play(m.GrowFromCenter(one_brace), m.GrowFromCenter(three_brace), m.Write(one), m.Write(three),
    { run_time = 1 })
  scene:wait()

  local two_brace = m.Brace(y_line1, m.RIGHT)
  local two = m.Tex('2'):next_to(two_brace, m.RIGHT)
  local new_y_line = m.Line(m.RIGHT * 4, m.RIGHT * 4 + m.UP, { color = m.Y_COLOR })
  local two_minus_one_brace = m.Brace(new_y_line, m.RIGHT)
  local two_minus_one = m.Tex('2+(-1)'):next_to(two_minus_one_brace, m.RIGHT)
  scene:play(m.GrowFromCenter(two_brace), m.Write(two, { run_time = 1 }))
  scene:wait()
  scene:play(m.Transform(two_brace, two_minus_one_brace), m.Transform(two, two_minus_one),
    m.Transform(y_line1, new_y_line), m.Transform(y_line2, new_y_line:copy()))
  scene:wait()
  scene:add_vector(v2:get_end(), { color = m.PINK })

  scene:section('The sum, numerically', { source = 400 })
  local sum_coords = m.Matrix({ '1+3', '2+(-1)' })
  sum_coords:set_height(coords1:get_height())
  sum_coords:next_to(equals, m.RIGHT)
  local brackets = sum_coords:get_brackets()
  local e1, e2, es = coords1:get_mob_matrix(), coords2:get_mob_matrix(), sum_coords:get_mob_matrix()
  local x1, y1, x2, y2 = e1[1][1], e1[2][1], e2[1][1], e2[2][1]
  local sum_x, sum_y = es[1][1], es[2][1]
  local sum_x_start = m.VGroup(x1, x2):copy()
  local sum_y_start = m.VGroup(y1, y2):copy()
  scene:play(m.Write(brackets), m.Write(equals), m.Transform(sum_x_start, sum_x), { run_time = 1 })
  scene:play(m.Transform(sum_y_start, sum_y))
  scene:wait(2)

  scene:section('Add matching terms', { source = 405 })
  local starters = { x1, y1, x2, y2 }
  -- The source writes x_1+y_1 for the sum's first entry; the video shows
  -- the sums of matching terms.
  local variables = {}
  for i, tex in ipairs({ 'x_1', 'y_1', 'x_2', 'y_2', 'x_1+x_2', 'y_1+y_2' }) do
    local var = m.Tex(tex, { color = i % 2 == 1 and m.X_COLOR or m.Y_COLOR })
    var:scale(m.VECTOR_LABEL_SCALE_FACTOR)
    var:move_to(i <= 4 and starters[i] or (i == 5 and sum_x or sum_y))
    variables[i] = var
  end
  scene:play(m.Transform(m.VGroup(x1, y1, x2, y2), m.VGroup(variables[1], variables[2], variables[3], variables[4])),
    m.FadeOut(sum_x_start), m.FadeOut(sum_y_start))
  scene:wait(2)
  scene:play(m.Transform(m.VGroup(x1, x2):copy(), variables[5]))
  scene:play(m.Transform(m.VGroup(y1, y2):copy(), variables[6]))
  scene:wait(3)
end
