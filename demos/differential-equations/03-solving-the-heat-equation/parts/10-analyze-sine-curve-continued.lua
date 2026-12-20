-- AnalyzeSineCurve, second half (_2019/diffyq/part3/temperature_graphs.py),
-- with EquationAboveSineAnalysis (wordy_scenes.py) laid over it as in the
-- video: the curvature of sin x, its derivatives, the second derivative
-- matching minus the height (red vectors), the heat equation at t = 0, then
-- time steps scaling the wave by the same factor again and again, and the
-- smooth decay.
--
-- Adapted from 3Blue1Brown's "Solving the heat equation | DE3"
-- (github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local H = require 'parts.heat'
local A = require 'parts.sine-analysis'

local TAU = 2 * math.pi
local sin, exp = math.sin, math.exp

-- A flash around a fixed-in-frame mobject (its rectangle fixed too).
local function hud_flash(mob)
  return m.ShowCreationThenFadeOut(m.SurroundingRectangle(mob, { color = m.YELLOW }):fix_in_frame())
end

-- get_d1_equation is display style (manim's align*).
local D = { display = true }

-- EquationAboveSineAnalysis, played at its moment in the video.
local function equation_above(scene)
  local lhs = H.tex('{\\partial T \\over \\partial {t}}({x},', '{t}', ')', D)
  local rest = H.tex('= \\alpha \\cdot {\\partial^2 T \\over \\partial {x}^2}({x},', '{t}', ')', D)
  local equation = m.VGroup(lhs, rest):arrange(m.RIGHT, 0.15)
  equation:to_edge(m.UP, m.MED_SMALL_BUFF)
  -- manim shifts it 2 left; here that would cover the axis label.
  equation:shift(m.LEFT * 1.2)
  equation:fix_in_frame()
  local zero1 = H.tex('{\\partial T \\over \\partial {t}}({x},', '0', ')', D):move_to(lhs):fix_in_frame()
  local zero2 = H.tex('= \\alpha \\cdot {\\partial^2 T \\over \\partial {x}^2}({x},', '0', ')', D):move_to(rest):fix_in_frame()
  local new_rhs = H.tex('= -\\alpha \\cdot T({x}, 0)')
  new_rhs:next_to(equation, m.RIGHT)
  new_rhs:shift(m.DOWN * m.SMALL_BUFF)
  new_rhs:fix_in_frame()

  scene:add(equation)
  scene:play(hud_flash(rest))
  scene:wait()
  scene:play(m.FadeTransform(lhs, zero1), m.FadeTransform(rest, zero2))
  scene:wait()
  scene:play(m.FadeIn(new_rhs))
  scene:wait()
  scene:play(zero2:animate():fade(0.5))
  scene:play(hud_flash(zero1))
  scene:play(hud_flash(new_rhs))
  scene:wait(0.5)
  return m.VGroup(zero1, zero2, new_rhs)
end

return function(scene)
  H.begin(scene, 'How much the sine curve curves', 202)
  for _, mob in ipairs(H.ctx.sine_mobjects) do scene:add(mob) end
  local graph, graph_label = A.graph, A.graph_label

  -- reference_curvature
  local curve_x = m.ValueTracker(0)
  local curve_segment = A.curve_segment(curve_x)
  scene:add(curve_segment)
  scene:play(m.ChangeValue(curve_x, TAU, { run_time = 5, rate_func = m.smooth }))
  scene:play(m.FadeOut(curve_segment))

  -- show_derivatives (the camera moves 2 right; the formulas stay in frame)
  -- One Tex each: a multi-part Tex's edges are not its ink's (to_corner).
  local deriv1 = A.tex('{\\partial {T} \\over \\partial {x}}({x}, 0) = \\cos\\left({x}\\right)', { display = true })
  local deriv2 = A.tex('{\\partial^2 {T} \\over \\partial {x}^2}({x}, 0) = -\\sin\\left({x}\\right)', { display = true })
  deriv1:to_corner(m.UR)
  deriv2:next_to(deriv1, m.DOWN, 0.75, m.LEFT)
  -- World objects, as in manim: the camera's move brings them in.
  m.VGroup(deriv1, deriv2):shift(m.RIGHT * 1.4)
  scene:section('Derivatives of sine', { source = 211 })
  scene:move_camera({ focus = { 2, 0, 0 }, run_time = 1, added_anims = { m.FadeIn(deriv1, { shift = m.LEFT }) } })
  scene:wait()
  scene:play(m.FadeIn(deriv2, { shift = m.UP }))
  scene:wait()

  -- show_curvature_matching_height
  scene:section('Curvature matches height', { source = 215 })
  local d2_rect = m.Rectangle({ width = 1.9, height = 0.8, color = m.RED })
  d2_rect:move_to(deriv2:get_right() + m.LEFT * 1.05)
  local d2_graph = A.graph_at(-1, { color = m.RED, stroke_width = 2 })
  local dashed = m.DashedVMobject(d2_graph, { num_dashes = 50 })
  local x_tracker = m.ValueTracker(0)
  local vector = A.v_line(x_tracker, function(x) return -sin(x) end, function(p, q)
    return m.Arrow(p, q, { buff = 0, color = m.RED })
  end)
  local lil_vector = m.always_redraw(function() return A.lil_vector(x_tracker:get_value(), 1) end)
  local lil_vectors = A.many_lil_vectors(1)
  local rest = m.VGroup()
  for i = 2, #lil_vectors.submobjects do rest:add(lil_vectors[i]) end
  scene:play(m.Create(d2_rect))
  scene:add(vector, lil_vector, curve_segment)
  curve_x:set_value(0)
  scene:play(m.Create(dashed), m.ChangeValue(x_tracker, TAU), m.ChangeValue(curve_x, TAU),
    m.ShowIncreasingSubsets(rest), { run_time = 8, rate_func = m.linear })
  scene:remove(vector, lil_vector)
  local live_vectors = m.always_redraw(function() return A.many_lil_vectors(A.amp:get_value()) end)
  scene:remove(rest)
  scene:add(live_vectors)
  scene:play(m.FadeOut(curve_segment), m.FadeOut(d2_rect))

  -- EquationAboveSineAnalysis
  scene:section('At time zero', { source = 225 })
  -- The overlay takes the top of the frame (the video composites it over
  -- this scene): the first derivative makes room.
  scene:play(m.FadeOut(deriv1), m.FadeOut(A.z_label), graph_label:animate():shift(m.DOWN * 0.35), { run_time = 0.5 })
  local eq_group = equation_above(scene)

  -- show_time_step_scalings
  scene:section('One time step after another', { source = 238 })
  local factor = 0.9
  local new_label = A.tex('{T}({x}, \\Delta t) = c \\cdot \\sin\\left({x}\\right)')
  new_label:move_to(graph_label, m.LEFT)
  local h_lines = m.always_redraw(function()
    local a = A.amp:get_value()
    return m.VGroup(m.DashedLine(A.point(0, a), A.point(TAU, a)), m.DashedLine(A.point(0, -a), A.point(TAU, -a)))
  end)
  scene:play(m.FadeTransform(graph_label, new_label))
  scene:play(m.FadeOut(dashed), m.FadeIn(h_lines))
  scene:play(m.ChangeValue(A.amp, factor))
  scene:wait()
  local label = new_label
  for k = 2, 6 do
    local next_label = A.tex('{T}({x}, ' .. k .. '\\Delta t) = c^{' .. k .. '} \\cdot \\sin\\left({x}\\right)')
    next_label:move_to(new_label, m.RIGHT)
    scene:play(m.FadeTransform(label, next_label))
    scene:play(m.ChangeValue(A.amp, factor ^ k))
    label = next_label
  end
  local final_label = A.tex('{T}({x}, {t}) = (\\text{something}) \\cdot \\sin\\left({x}\\right)')
  final_label:move_to(new_label, m.RIGHT)
  final_label:shift(m.LEFT * 1.5)
  final_label:add_background_rectangle({ opacity = 1 })
  scene:play(m.FadeTransform(label, final_label))
  scene:wait()
  local a0 = factor ^ 6
  -- The wave keeps shrinking smoothly: a0 e^{-0.1 t} over ten seconds.
  scene:play(m.ChangeValue(A.amp, a0 * exp(-1),
    { rate_func = function(t) return (1 - exp(-t)) / (1 - exp(-1)) end }), { run_time = 9 })
end
