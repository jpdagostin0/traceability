-- The recap. The video replays earlier footage here and chapter8.py has no
-- Scene class for it, so this part reprises the chapter's own scenes: the
-- speedometer, rectangles approaching the area under v, the area up to a
-- variable T, and the antiderivative minus its value at the lower bound.
--
-- Adapted from 3Blue1Brown's "Integration and the fundamental theorem of
-- calculus" (_2017/eoc/chapter8.py of github.com/3b1b/videos). CC BY-NC-SA
-- 4.0, see demos/LICENSE.
local m = require 'manim'
local V = require 'parts.velocity'

return function(scene)
  scene:section('Recap: only the speedometer', { source = 986 })
  scene:clear()
  local car = m.Car():move_to(m.LEFT * 5 + m.DOWN * 2)
  local speedometer = m.Speedometer():to_corner(m.UL, 0.8)
  scene:add(car, speedometer)
  scene:play(m.MoveCar(car, m.RIGHT * 5 + m.DOWN * 2, { rate_func = V.s_rate_func }),
    m.RotateNeedle(speedometer, -(16 / 70) * 4 * math.pi / 3, { rate_func = V.v_rate_func }), { run_time = 8 })

  scene:section('Recap: constant on each interval', { source = 995 })
  scene:clear()
  local axes = V.axes({ y_axis_label = '' })
  local graph, label = V.get_v_graph_and_label(axes)
  scene:add(axes, graph, label)
  local rect_list = axes:get_riemann_rectangles_list(graph, 6, { max_dx = 1, x_min = 0, x_max = 8 })
  local rects = rect_list[1]
  scene:play(m.FadeIn(rects))
  for k = 2, #rect_list do
    rects = V.refine(scene, rects, rect_list[k], { foreground = { graph } })
    scene:wait(1.5)
  end

  scene:section('Recap: the area as a function of T', { source = 1028 })
  -- AreaIsDerivative fades the axis numbers out before the T label comes.
  scene:play(m.FadeOut(rects), m.FadeOut(axes.x_axis.numbers))
  local A = V.area(scene, axes, graph)
  A.area = A:get_area(0, 0.01)
  scene:add(A.area)
  A:add_T_label(0.01)
  A:change_area_bounds(0, 6, { run_time = 3 })
  local formula = m.Tex('{ds', '\\over\\,', 'dT}', '=', 'v(T)')
  formula:set_color_by_tex('ds', V.DISTANCE_COLOR)
  formula:next_to(label, m.UP, m.LARGE_BUFF)
  scene:play(m.Write(formula))
  A:change_area_bounds(0, 3, { run_time = 3, rate_func = m.there_and_back })
  scene:wait(12)

  scene:section('Recap: antiderivatives', { source = 1042 })
  local ftc = m.Tex('\\int_0^T v(t)\\,dt', '=', 's(T)', '-', 's(0)')
  ftc:set_color_by_tex('s(', V.DISTANCE_COLOR)
  ftc:to_corner(m.UR)
  scene:play(m.Write(ftc))
  local plus_c = m.TexText('$s(t) + C$ works too')
  plus_c:set_color(m.YELLOW):next_to(ftc, m.DOWN)
  scene:play(m.FadeIn(plus_c))
  scene:play(m.Indicate(ftc[5]))
  scene:wait(2)
end
