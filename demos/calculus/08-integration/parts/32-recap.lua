-- The recap. The video replays the chapter's earlier footage here and
-- chapter8.py has no Scene class for it, so this part rebuilds what the
-- video shows from the chapter's own scenes: the trip with only the
-- speedometer to go on; the piecewise constant approximation, one
-- rectangle of width 1s, rectangles narrowing into the area, "Area =
-- Distance traveled" and the integral as dt -> 0; the area up to a variable
-- T as s(T), a sliver dT with ds/dT = v(T); the derivative/antiderivative
-- cycle; and the integral as an antiderivative difference whose lower part
-- cancels when T = 0.
--
-- Adapted from 3Blue1Brown's "Integration and the fundamental theorem of
-- calculus" (_2017/eoc/chapter8.py of github.com/3b1b/videos). CC BY-NC-SA
-- 4.0, see demos/LICENSE.
local m = require 'manim'
local V = require 'parts.velocity'
local A = require 'parts.antiderivative'

--- LowerBound.get_antiderivative_difference, next to `integral`.
local function antiderivative_difference(lower_bound, upper_bound, integral)
  local parts = {}
  for k, bound in ipairs({ upper_bound, lower_bound }) do
    local s = tonumber(bound) and ('(' .. bound .. ')') or bound
    local part = m.Tex('\\bigg(', '4', s, '^2', '-', '\\frac{1}{3}', s, '^3', '\\bigg)')
    part:set_color_by_tex(s, m.YELLOW, { substring = false })
    parts[k] = part
  end
  local result = m.VGroup(m.Tex('='), parts[1], m.Tex('-'), parts[2])
  result:arrange(m.RIGHT)
  result:scale(0.9)
  result:next_to(integral, m.RIGHT)
  return result
end

return function(scene)
  scene:section('Recap: only the speedometer', { source = 986 })
  scene:clear()
  -- InCarRestrictedView's view (part 02): the boxed speedometer, the time
  -- label and the car's trip from 4 left, 1 down to 5 right.
  local car = m.Car()
  car:move_to(V.car_spot(car, m.LEFT * 4 + m.DOWN))
  local speedometer = m.Speedometer()
  local speedometer_title = m.TexText('Your view'):to_corner(m.UL)
  speedometer:next_to(speedometer_title, m.DOWN)
  local box = m.Square()
  box:replace(m.VGroup(speedometer, speedometer_title))
  box:scale(1.5)
  local square = m.VMobject({ box:get_corner(m.UR), box:get_corner(m.DR), box:get_corner(m.DL) },
    { stroke_color = m.WHITE })
  local time_label = m.TexText('Time (in seconds):', '0', { arg_separator = ' ' })
  time_label:shift(m.UP * 2)
  scene:add(car, speedometer, speedometer_title, square, time_label)
  local digits = {}
  for k = 0, 8 do digits[k] = m.Tex(tostring(k)):move_to(time_label[2], m.LEFT) end
  scene:play(m.MoveCar(car, V.car_spot(car, m.RIGHT * 5 + m.DOWN), { rate_func = V.s_rate_func }),
    m.RotateNeedle(speedometer, -(16 / 70) * 4 * math.pi / 3, { rate_func = V.v_rate_func }),
    m.UpdateFromAlphaFunc(time_label[2], function(mob, a) mob:become(digits[math.floor(8 * a)]) end),
    { run_time = 8 })

  scene:section('Recap: constant on each interval', { source = 995 })
  scene:clear()
  local axes = V.axes({ y_axis_label = '' })
  local graph, label = V.get_v_graph_and_label(axes)
  scene:play(m.FadeIn(m.VGroup(axes, graph, label)))
  scene:wait(4)
  -- PiecewiseConstantPlot: constant on each one-second interval.
  local pw = m.VGroup()
  for left_x = 0, 7 do
    local y = V.v_func(left_x)
    pw:add(m.Line(axes:c2p(left_x, y), axes:c2p(left_x + 1, y), { color = V.VELOCITY_COLOR }))
  end
  scene:play(graph:animate():set_stroke(nil, nil, 0.3), label:animate():set_fill(nil, 0.3), m.Create(pw))
  scene:wait(4)
  -- One rectangle: 1s wide, 7 m/s tall.
  local rects = axes:get_riemann_rectangles(graph, { x_min = 0, x_max = 8, dx = 1, fill_opacity = 0.75 })
  local rect = rects[2]
  local width_brace = m.Brace(rect, m.UP, { buff = m.SMALL_BUFF })
  local width_label = width_brace:get_tex('1\\text{s}'):scale(0.8)
  local height_brace = m.Brace(rect, m.RIGHT, { buff = m.SMALL_BUFF })
  local height_label = height_brace:get_tex('7\\frac{\\text{m}}{\\text{s}}'):scale(0.8)
  scene:play(m.FadeIn(rect), m.GrowFromCenter(width_brace), m.Write(width_label), m.GrowFromCenter(height_brace),
    m.Write(height_label))
  scene:wait(3)
  local others = m.VGroup()
  for i, r in ipairs(rects.submobjects) do if i ~= 2 then others:add(r) end end
  scene:play(m.FadeIn(others, { lag_ratio = 0.5 }))
  scene:remove(others, rect)
  scene:add(rects)
  scene:wait(1)
  scene:play(m.FadeOut(m.VGroup(width_brace, width_label, height_brace, height_label, pw)),
    graph:animate():set_stroke(nil, nil, 1), label:animate():set_fill(nil, 1))
  local rect_list = axes:get_riemann_rectangles_list(graph, 6, { max_dx = 1, x_min = 0, x_max = 8 })
  for k = 2, #rect_list do
    rects = V.refine(scene, rects, rect_list[k], { foreground = { graph }, run_time = 1 })
  end
  -- The area, the integral it is as dt -> 0, and Mortimer.
  local integral = m.Tex('\\int', '^8', '_0', 'v(t)', '\\,dt'):to_corner(m.UR)
  local int_brace = m.Brace(integral, m.DOWN)
  local dt_to_0 = int_brace:get_tex('dt \\to 0')
  local morty = m.Mortimer({ height = 2.2 }):flip():to_corner(m.DL)
  morty:shift(m.LEFT * 0.3)
  scene:play(m.FadeIn(morty), m.Write(integral), m.GrowFromCenter(int_brace), m.Write(dt_to_0))
  local words = m.TexText('Area = Distance traveled')
  words:move_to(m.vec(-0.4, 1.8, 0))
  local arrow = m.Arrow(words:get_bottom() + m.LEFT * 1.2, axes:c2p(4, 7), { color = m.WHITE })
  scene:play(m.Write(words), m.GrowArrow(arrow))
  scene:wait(2)

  scene:section('Recap: the area as a function of T', { source = 1028 })
  scene:wait(5)
  -- AreaIsDerivative fades the axis numbers out before the T label comes.
  local area = V.area(scene, axes, graph)
  area.area = area:get_area(0, 0.01)
  scene:play(m.FadeOut(m.VGroup(rects, morty, words, arrow, integral, int_brace, dt_to_0, axes.x_axis.numbers)))
  scene:add(area.area)
  area:add_T_label(0.01)
  local s_label = m.Tex('s(T)', '=', '\\int_0^T v(t)\\,dt')
  s_label[1]:set_color(V.DISTANCE_COLOR)
  s_label:move_to(axes:c2p(5.5, 23))
  area:change_area_bounds(0, 6, { run_time = 3 })
  local s_arrow = m.Arrow(s_label[1]:get_bottom(), axes:c2p(3.2, 6), { color = m.WHITE })
  scene:play(m.Write(s_label), m.GrowArrow(s_arrow))
  scene:wait(2)
  area:change_area_bounds(0, 4.8, { run_time = 1 })
  -- A nudge dT: a sliver of height v(T), so ds/dT = v(T).
  local T, dT = 4.8, 0.25
  local sliver = axes:get_riemann_rectangles(graph, { x_min = T, x_max = T + dT, dx = dT, fill_opacity = 1,
    stroke_width = 0, colors = { m.YELLOW, m.YELLOW } })
  local dT_brace = m.Brace(sliver, m.DOWN, { buff = 0 })
  local dT_label = dT_brace:get_tex('dT')
  local v_brace = m.Brace(sliver, m.LEFT, { buff = 0 })
  local v_label = v_brace:get_tex('v(T)')
  scene:play(m.FadeOut(area.T_label_group), m.FadeIn(sliver), m.GrowFromCenter(dT_brace), m.Write(dT_label),
    area.area:animate():set_fill(nil, 0.4))
  scene:play(m.GrowFromCenter(v_brace), m.Write(v_label))
  local formula = m.Tex('{ds', '\\over\\,', 'dT}', '=', 'v(T)')
  formula[1]:set_color(V.DISTANCE_COLOR)
  formula:next_to(label, m.UP, m.LARGE_BUFF)
  scene:play(m.Write(formula))
  scene:wait(4)

  scene:section('Recap: antiderivatives', { source = 1042 })
  scene:wait(8)
  -- The cycle: s is an antiderivative of v.
  local functions = A.get_functions('4t^2 - \\frac{1}{3}t^3', '8t - t^2')
  local arcs = A.get_arcs(functions)
  local arc_labels = A.get_arc_labels(arcs)
  local mort = A.pi_creature()
  local everything = {}
  for i, mob in ipairs(scene.mobjects) do everything[i] = mob end
  scene:play(m.FadeOut(m.VGroup(unpack(everything))), m.FadeIn(m.VGroup(functions, arcs, arc_labels, mort)))
  scene:wait(5)
  -- The integral up to T: the antiderivative at T minus at 0.
  local axes2 = V.axes({ y_axis_label = '' })
  axes2.x_axis.numbers:set_fill(nil, 0)
  local graph2, label2 = V.get_v_graph_and_label(axes2)
  local area2 = V.area(scene, axes2, graph2)
  area2.area = area2:get_area(0, 4.6)
  local int2 = m.Tex('\\int', '^T', '_0', 't(8-t)', '\\,dt')
  int2:next_to(axes2.graph_origin, m.RIGHT, m.MED_LARGE_BUFF)
  int2:to_edge(m.UP)
  local diff = antiderivative_difference('0', 'T', int2)
  local zero = m.Tex('0'):next_to(axes2.graph_origin, m.DOWN)
  scene:play(m.FadeOut(m.VGroup(functions, arcs, arc_labels, mort)),
    m.FadeIn(m.VGroup(axes2, graph2, label2, area2.area, zero, int2, diff)))
  area2:add_T_label(4.6, { run_time = 0 })
  local rhs_brace = m.Brace(m.VGroup(diff[2], diff[4]), m.DOWN)
  local rhs_words = rhs_brace:get_text('Antiderivative')
  scene:play(m.GrowFromCenter(rhs_brace), m.Write(rhs_words))
  scene:wait(2)
  local cancels = rhs_brace:get_text('Cancels when $T = 0$')
  scene:play(m.Transform(rhs_words, cancels))
  scene:wait(3)
end
