-- AreaIsDerivative (chapter8.py) as steps on one state, since the video
-- cuts to DirectInterpretationOfDsDt in the middle: the area under v from
-- 0 to a variable T, the integral as the distance s(T), a nudge dT adding
-- a sliver ds of height v(T), and ds/dT = v(T).
--
-- Adapted from 3Blue1Brown's "Integration and the fundamental theorem of
-- calculus" (_2017/eoc/chapter8.py of github.com/3b1b/videos). CC BY-NC-SA
-- 4.0, see demos/LICENSE.
local m = require 'manim'
local V = require 'parts.velocity'

local D = { dT = 0.25 }
local p = {}
D.state = p

--- AreaIsDerivative.setup: axes without a y label, the graph and its
--- label moved down a little. `config` overrides PlotVelocity's CONFIG.
function D.setup(scene, config)
  local c = { y_axis_label = '' }
  for k, v in pairs(config or {}) do c[k] = v end
  p.axes = V.axes(c)
  p.axes.x_axis_label_mob:shift(m.DOWN * m.MED_LARGE_BUFF)
  p.v_graph, p.v_graph_label = V.get_v_graph_and_label(p.axes)
  p.v_graph_label:shift(m.DOWN * m.MED_LARGE_BUFF)
  scene:add(p.axes, p.v_graph, p.v_graph_label)
  p.A = V.area(scene, p.axes, p.v_graph)
  return p
end

function D.pause(scene)
  p.saved = {}
  for i, mob in ipairs(scene.mobjects) do p.saved[i] = mob end
end

function D.resume(scene)
  scene.mobjects = {}
  for i, mob in ipairs(p.saved) do scene.mobjects[i] = mob end
  scene:_checkpoint()
end

function D.introduce_variable_area(scene)
  local A = p.A
  A.area = A:get_area(0, 6)
  scene:play(m.Write(A.area, { run_time = 2 }))
  scene:play(m.FadeOut(p.axes.x_axis.numbers))
  A:add_T_label(6)
  A:change_area_bounds(nil, 4, { rate_func = m.there_and_back, run_time = 2 })
  scene:wait()
end

function D.write_integral(scene)
  local A = p.A
  local integral = m.Tex('\\int', '^T', '_0', 'v(t)', '\\,dt')
  integral:to_corner(m.UR)
  integral:shift(m.LEFT * 2)
  local top_T = integral[2]
  local moving_T = A.T_label_group[1]
  local s_T = m.Tex('s(T)', '= ')
  s_T:set_color_by_tex('s', V.DISTANCE_COLOR)
  s_T:next_to(integral, m.LEFT)
  local int_arrow = m.Arrow(integral:get_left(), A.area:get_center(), { color = m.WHITE })
  local s_arrow = m.Arrow(s_T:get_left(), A.area:get_center(), { color = m.WHITE })
  local distance_word = m.TexText('Distance'):move_to(A.area)

  scene:play(m.Write(integral))
  scene:play(m.Create(int_arrow))
  A.foreground = { int_arrow }
  scene:wait()
  A:change_area_bounds(nil, 8, { rate_func = m.there_and_back, run_time = 3 })
  scene:play(m.Indicate(top_T))
  scene:play(m.ReplacementTransform(top_T:copy(), moving_T))
  A:change_area_bounds(nil, 3, { rate_func = m.there_and_back, run_time = 3 })
  scene:wait()
  scene:play(m.Write(distance_word, { run_time = 2 }))
  scene:play(m.ReplacementTransform(int_arrow, s_arrow), m.FadeIn(s_T))
  A.foreground = { s_arrow }
  scene:wait()
  scene:play(m.FadeOut(distance_word))
  A:change_area_bounds(nil, 0, { run_time = 2 })
  A:change_area_bounds(nil, 8, { rate_func = m.linear, run_time = 7.9 })
  scene:wait()
  A:change_area_bounds(nil, 5)
  scene:wait()
  p.integral, p.s_T, p.s_arrow = integral, s_T, s_arrow
end

--- The nudge's pieces for a step `dT` from the current T.
local function nudge_layout(dT)
  local A, axes = p.A, p.axes
  local T = p.curr_T
  local l = {}
  local top = axes:i2gp(T, p.v_graph)
  l.rect = m.Rectangle({ stroke_width = 0, fill_color = m.YELLOW, fill_opacity = 0.75 })
  l.rect:replace(m.VGroup(m.VectorizedPoint(axes:c2p(T + dT, 0)), m.VectorizedPoint(axes:c2p(T, 0)),
    m.VectorizedPoint(top)), nil, true)
  l.area = A:get_area(0, T + dT)
  l.v_line = axes:get_vertical_line_to_graph(T + dT, p.v_graph, { color = m.YELLOW, stroke_width = 2 })
  l.dT_brace = m.Brace(l.rect, m.DOWN)
  l.dT_label = l.dT_brace:get_text('$dT$')
  l.ds_label = m.Tex('ds'):set_color(V.DISTANCE_COLOR)
  l.ds_label:next_to(l.rect, m.RIGHT, m.LARGE_BUFF, m.UP)
  l.ds_arrow = m.Arrow(l.ds_label:get_left(), l.rect:get_left(), { color = m.WHITE })
  l.v_brace = m.Brace(l.rect, m.LEFT)
  l.v_T_label = l.v_brace:get_text('$v(T)$')
  return l
end

function D.nudge_input(scene)
  local A = p.A
  local dark_area = A.area:copy()
  dark_area:set_fill(m.BLACK, 0.5)
  p.curr_T = A.t_max
  local l = nudge_layout(D.dT)
  A:change_area_bounds(nil, p.curr_T + D.dT)
  scene:play(m.FadeIn(dark_area))
  scene:add(unpack(A.foreground))
  local dT_group = m.VGroup(l.dT_label, l.dT_brace)
  scene:play(m.FadeOut(A.T_label_group), m.FadeIn(dT_group))
  scene:wait()
  scene:play(m.Write(l.ds_label))
  scene:play(m.Create(l.ds_arrow))
  scene:wait(2)
  scene:play(m.GrowFromCenter(l.v_brace))
  scene:play(m.ReplacementTransform(p.v_graph_label[1]:copy(), l.v_T_label, { run_time = 2 }))
  scene:wait()
  scene:play(m.Indicate(l.dT_label))
  scene:wait()
  p.l, p.dark_area = l, dark_area
end

function D.show_rectangle_approximation(scene)
  local l = p.l
  local formula1 = m.Tex('ds', '=', 'v(T)', 'dT')
  local formula2 = m.Tex('{ds', '\\over\\,', 'dT}', '=', 'v(T)')
  for _, formula in ipairs({ formula1, formula2 }) do
    formula:next_to(p.v_graph_label, m.UP, m.LARGE_BUFF)
    formula:set_color_by_tex('ds', V.DISTANCE_COLOR)
  end
  scene:play(m.DrawBorderThenFill(l.rect))
  scene:add(l.ds_arrow)
  scene:wait()
  local ds_arrow = l.ds_arrow
  scene:play(m.ReplacementTransform(l.ds_label, formula1[1], { run_time = 2 }),
    m.ReplacementTransform(ds_arrow, formula1[2], { run_time = 2 }),
    m.ReplacementTransform(l.v_T_label:copy(), formula1[3], { run_time = 2 }),
    m.ReplacementTransform(l.dT_label:copy(), formula1[4], { run_time = 2 }))
  -- The video holds ds = v(T) dT about 15 s before ds/dT = v(T).
  scene:wait(3)
  -- transition_to_alt_config(dT = dT / 5), which returns to the original
  -- configuration afterwards (ReconfigurableScene's default).
  local small = nudge_layout(D.dT / 5)
  local movers = { l.rect, p.A.area, p.A.right_v_line, l.dT_brace, l.dT_label, l.v_brace, l.v_T_label }
  local saved = {}
  for i, mob in ipairs(movers) do saved[i] = mob:copy() end
  scene:play(m.Transform(l.rect, small.rect), m.Transform(p.A.area, small.area),
    m.Transform(p.A.right_v_line, small.v_line), m.Transform(l.dT_brace, small.dT_brace),
    m.Transform(l.dT_label, small.dT_label), m.Transform(l.v_brace, small.v_brace),
    m.Transform(l.v_T_label, small.v_T_label), { run_time = 2 })
  scene:wait()
  local back = {}
  for i, mob in ipairs(movers) do back[i] = m.Transform(mob, saved[i]) end
  back[#back + 1] = { run_time = 2 }
  scene:play(unpack(back))
  scene:wait(5)
  scene:play(m.ReplacementTransform(formula1[1], formula2[1]), m.ReplacementTransform(formula1[2], formula2[4]),
    m.ReplacementTransform(formula1[3], formula2[5]), m.ReplacementTransform(formula1[4], formula2[3]),
    m.Write(formula2[2]))
  scene:wait()
  p.formula = formula2
end

return D
