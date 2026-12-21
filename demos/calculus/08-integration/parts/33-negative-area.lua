-- NegativeArea: where the velocity is negative the car goes backwards,
-- ds = v(t) dt is negative, and the area below the axis counts negatively:
-- integrals measure signed area.
--
-- Adapted from 3Blue1Brown's "Integration and the fundamental theorem of
-- calculus" (_2017/eoc/chapter8.py of github.com/3b1b/videos). CC BY-NC-SA
-- 4.0, see demos/LICENSE.
local m = require 'manim'
local V = require 'parts.velocity'

local CONFIG = { small_dx = 0.02, sample_input = 5 }

local function get_car_nose_line(car)
  local line = m.DashedLine(car:get_top(), car:get_bottom())
  line:move_to(car:get_right())
  return line
end

return function(scene)
  scene:section('Negative area', { source = 1066 })
  scene:clear()
  local axes = m.GraphAxes({ x_axis_label = 'Time', y_axis_label = 'Velocity', graph_origin = m.DOWN * 1.5 + m.LEFT * 5,
    y_min = -3, y_max = 7 })
  scene:add(axes)

  -- add_graph_and_area
  local graph = axes:get_graph(function(x) return -0.02 * (x + 1) * (x - 3) * (x - 7) * (x - 10) end,
    { x_range = { 0, 8 }, color = V.VELOCITY_COLOR })
  local area = axes:get_riemann_rectangles(graph, { x_min = 0, x_max = 8, dx = CONFIG.small_dx,
    start_color = m.BLUE_D, end_color = m.BLUE_D, fill_opacity = 0.75, stroke_width = 0 })
  -- The video's render colours the area below the axis red.
  for _, rect in ipairs(area.submobjects) do
    if rect:get_center()[2] < axes:c2p(0, 0)[2] then rect:set_fill(m.RED_E) end
  end
  scene:play(m.Create(graph), m.FadeIn(area, { run_time = 2, lag_ratio = 0.5 }))

  -- write_negative_area
  local words = m.TexText('Negative area'):set_color(m.RED)
  words:next_to(axes:c2p(7, -2), m.RIGHT)
  local arrow = m.Arrow(words:get_left(), axes:c2p(CONFIG.sample_input, -1), { color = m.YELLOW_C })
  scene:play(m.Write(words, { run_time = 2 }), m.Create(arrow))
  scene:wait(2)
  scene:play(m.FadeOut(area), m.FadeOut(arrow))

  -- show_negative_point
  scene:section('Going backwards', { source = 1073 })
  local v_line = axes:get_vertical_line_to_graph(CONFIG.sample_input, graph, { color = m.RED, stroke_width = 2 })
  scene:play(m.Create(v_line))
  scene:wait()

  -- show_car_going_backwards
  local car = m.Car()
  local start_point = m.RIGHT * 3 + m.UP * 2
  local end_point = start_point + m.LEFT
  car:move_to(V.car_spot(car, start_point))
  local back_arrow = m.Arrow(m.RIGHT, m.LEFT, { color = m.RED })
  back_arrow:next_to(car, m.UL)
  back_arrow:shift(m.RIGHT * m.MED_LARGE_BUFF)
  scene:play(m.FadeIn(car))
  scene:play(m.Create(back_arrow))
  scene:play(m.MoveCar(car, V.car_spot(car, end_point), { run_time = 3 }))
  scene:wait()
  local ghost_car = car:copy():fade()
  local right_nose_line = get_car_nose_line(car)
  scene:play(m.Create(right_nose_line))
  scene:add(ghost_car, car)
  scene:play(m.MoveCar(car, V.car_spot(car, end_point + m.LEFT * m.MED_SMALL_BUFF)))
  local left_nose_line = get_car_nose_line(car)
  scene:play(m.Create(left_nose_line))
  local nose_lines = m.VGroup(left_nose_line, right_nose_line)

  -- write_v_dt
  scene:section('ds = v(t) dt is negative', { source = 1078 })
  local brace = m.Brace(nose_lines, m.DOWN)
  local equation = m.Tex('ds', '=', 'v(t)', 'dt')
  equation:next_to(brace, m.DOWN, m.SMALL_BUFF, m.LEFT)
  equation:set_color_by_tex('ds', V.DISTANCE_COLOR)
  equation:set_color_by_tex('dt', V.TIME_COLOR)
  local negative = m.TexText('Negative'):set_color(m.RED)
  negative:next_to(equation:get_corner(m.UR), m.UP, m.LARGE_BUFF)
  local ds_arrow = m.Arrow(negative:get_bottom(), equation[1]:get_top(), { color = m.RED })
  local v_arrow = m.Arrow(negative:get_bottom(), equation[3]:get_top(), { color = m.RED })
  scene:play(m.GrowFromCenter(brace), m.Write(equation))
  scene:wait()
  scene:play(m.FadeIn(negative))
  scene:play(m.Create(v_arrow))
  scene:wait(2)
  scene:play(m.ReplacementTransform(v_arrow:copy(), ds_arrow))
  scene:wait(2)

  -- show_rectangle
  scene:section('A rectangle below the axis', { source = 1096 })
  local rect_list = axes:get_riemann_rectangles_list(graph, 6, { x_min = 0, x_max = 8,
    start_color = m.BLUE_D, end_color = m.BLUE_D, fill_opacity = 0.75 })
  -- As the area: the video's render colours rectangles below the axis red.
  local zero_y = axes:c2p(0, 0)[2]
  for _, list in ipairs(rect_list) do
    for _, r in ipairs(list.submobjects) do
      if r:get_center()[2] < zero_y then r:set_fill(m.RED_E) end
    end
  end
  local rects = rect_list[1]
  local rect = rects[math.floor(rects:len() * CONFIG.sample_input / 8) + 1]
  local dt_brace, v_brace = m.Brace(rect, m.UP), m.Brace(rect, m.LEFT)
  local dt_label = dt_brace:get_text('$dt$'):set_color(m.YELLOW)
  local v_label = v_brace:get_text('$v(t)$')
  v_label:add_background_rectangle()
  scene:play(m.FadeOut(v_line), m.FadeIn(rect))
  scene:play(m.GrowFromCenter(dt_brace), m.GrowFromCenter(v_brace), m.Write(dt_label), m.Write(v_label))
  scene:wait(2)
  local others = {}
  for _, r in ipairs(rects.submobjects) do
    if r ~= rect then others[#others + 1] = m.FadeIn(r) end
  end
  others[#others + 1] = m.FadeOut(m.VGroup(dt_brace, v_brace, dt_label, v_label))
  scene:play(unpack(others))
  scene:add(rects)
  scene:wait()
  for k = 2, #rect_list do rects = V.refine(scene, rects, rect_list[k]) end
  scene:wait()

  -- write_signed_area
  scene:section('Signed area', { source = 1115 })
  local signed = m.TexText("``Signed area''")
  signed:next_to(axes:c2p(CONFIG.sample_input, 0), m.UP)
  local symbols = m.VGroup()
  for _, pair in ipairs({ { '+', 1, 2 }, { '-', 5, -1 }, { '+', 7.6, 0.5 } }) do
    symbols:add(m.Tex(pair[1]):move_to(axes:c2p(pair[2], pair[3])))
  end
  scene:play(m.Write(signed))
  scene:play(m.Write(symbols))
  scene:wait()
end
