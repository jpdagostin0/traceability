-- IntroducePendulum (pendulum.py), FormulasAreLies (pi_scenes.py),
-- MediumAnglePendulum, MediumHighAnglePendulum, HighAnglePendulum
-- (LowAnglePendulum in pendulum.py): a pendulum and its angle graph,
-- the textbook period 2 pi sqrt(L/g), "Lies!", and real pendulums released
-- from 50, 90 and 175 degrees drifting from the cosine prediction.
--
-- Adapted from 3Blue1Brown's "Differential equations, a tourist's guide"
-- (_2019/diffyq/part1/ of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local PI = math.pi
local DEG = PI / 180

local function low_angle(scene, cfg, run)
  C.reset(scene)
  local pendulum = m.Pendulum({ initial_theta = cfg.theta, length = cfg.length or 2, damping = 0,
    top_point = cfg.top_point or m.ORIGIN })
  local axes = m.ThetaVsTAxes({ x_max = 25, x_unit = 0.5, y_unit = cfg.y_unit or 0.75, y_max = cfg.y_max or PI / 2,
    y_min = -(cfg.y_max or PI / 2), number_step = 2 })
  axes:center()
  axes:to_corner(m.UL, m.LARGE_BUFF)
  local L, g, th0 = pendulum.length, pendulum.gravity, cfg.theta
  local pts = {}
  for i = 0, 300 do
    local t = 25 * i / 300
    pts[#pts + 1] = axes:c2p(t, th0 * math.cos(t * math.sqrt(g / L)))
  end
  local prediction = C.dashed_curve(pts, 300, { color = m.WHITE, stroke_width = 1 })
  local formula = m.Tex('\\theta_0', '\\cos(\\sqrt{g / L} \\cdot t)'):scale(0.75)
  formula:next_to(prediction, m.UP, m.SMALL_BUFF)
  local brace = m.Brace(formula, m.UP, { buff = m.SMALL_BUFF })
  brace:stretch_to_fit_width(0.35):align_to(formula, m.LEFT):stretch(0.5, 2)
  local label = m.Tex(math.floor(th0 / DEG + 0.5) .. '^\\circ'):scale(0.75):next_to(brace, m.UP, m.SMALL_BUFF)
  local group = m.VGroup(brace, label, formula)
  group:shift_onto_screen(m.MED_SMALL_BUFF)
  scene:add(axes, prediction, pendulum)
  scene:play(m.Create(prediction, { run_time = 2 }), m.FadeInFromDown(formula), m.FadeInFromDown(brace),
    m.FadeInFromDown(label))
  scene:play(m.ShowCreationThenDestruction(m.SurroundingRectangle(label)),
    m.ShowCreationThenDestruction(m.SurroundingRectangle(pendulum.theta_label)))
  scene:wait()
  pendulum:start_swinging(scene)
  scene:add(axes:get_live_drawn_graph(pendulum, scene.time))
  scene:wait(run)
  pendulum:end_swinging(scene)
end

return function(scene)
  scene:section('A pendulum', { source = 350 })
  C.reset(scene)

  -- add_pendulum: the camera frame starts at half size on the pendulum.
  local pendulum = m.Pendulum({ length = 3, top_point = 4 * m.RIGHT, weight_diameter = 0.35, gravity = 20 })
  scene:add(pendulum)
  pendulum:start_swinging(scene)
  scene:set_camera_orientation({ zoom = 2, focus = pendulum.dashed_line:get_center() })
  local randy = m.Randolph({ color = m.BLUE_C })
  local morty = m.Mortimer({ color = m.MAROON_E })
  local creatures = m.VGroup(randy, morty):scale(0.5):arrange(m.RIGHT, 2.5):to_corner(m.DR)
  scene:add(creatures)

  -- label_pendulum
  scene:play(randy:animate():change('pondering', pendulum.weight))
  scene:play(morty:animate():change('pondering', pendulum.weight))
  scene:wait(3)
  local rect = m.always_redraw(function()
    local th = pendulum:get_theta()
    local top = pendulum:get_fixed_point()
    local mid = -PI / 2 + th / 2
    local p = top + m.vec(1.25 * math.cos(mid), 1.25 * math.sin(mid), 0)
    return m.Square({ side_length = 0.4, color = m.YELLOW, stroke_width = 3 }):move_to(p)
  end)
  scene:add(rect)
  scene:wait(1)
  scene:remove(rect)
  scene:wait()

  -- add_graph
  local axes = m.ThetaVsTAxes({ y_max = PI / 4, y_min = -PI / 4, y_unit = 2, x_max = 12 })
  -- manim's `y_axis.label.next_to(axes.y_axis, UP, buff=0)`: the y axis
  -- holds the label there, so the label rises by its own height.
  axes.y_axis_label:shift(m.UP * axes.y_axis_label:get_height())
  axes:to_corner(m.UL)
  local label_copy = m.Tex('\\theta'):move_to(pendulum:get_fixed_point() + m.vec(0.35, -1.2, 0))
  scene:move_camera({ zoom = 1, focus = m.ORIGIN, run_time = 3, added_anims = {
    m.DrawBorderThenFill(axes, { run_time = 3, lag_ratio = 0.9 }),
    m.Transform(label_copy, axes.y_axis_label:copy(), { run_time = 2.4 }),
  } })
  scene:remove(label_copy)
  scene:wait(1.5)
  scene:add(axes:get_live_drawn_graph(pendulum, scene.time))

  -- label_function
  scene:section('Simple harmonic motion', { source = 363 })
  local hm_word = m.TexText('Simple harmonic motion'):scale(1.25):to_edge(m.UP)
  local formula = m.Tex('=\\theta_0 \\cos(\\sqrt{g / L} t)'):next_to(axes.y_axis_label, m.RIGHT, m.SMALL_BUFF)
  scene:play(m.FadeIn(hm_word, { shift = m.DOWN }))
  scene:wait()
  scene:play(m.Write(formula), hm_word:animate():to_corner(m.UR))
  scene:wait(2)

  -- show_graph_period
  local period = 2 * PI * math.sqrt(pendulum.length / pendulum.gravity)
  local amp = pendulum.initial_theta
  local line = m.Line(axes:c2p(0, amp), axes:c2p(period, amp)):shift(m.SMALL_BUFF * m.RIGHT)
  local brace = m.Brace(line, m.UP, { buff = m.SMALL_BUFF })
  local period_formula = C.get_period_formula():next_to(brace, m.UP, m.SMALL_BUFF)
  scene:play(m.GrowFromCenter(brace), m.FadeInFromDown(period_formula))
  scene:wait(2)

  -- show_length_and_gravity
  local new_rod = m.always_redraw(function()
    local top = pendulum:get_fixed_point()
    return m.Line(top, pendulum:get_weight_center(), { color = m.BLUE, stroke_width = 7 })
  end)
  scene:play(m.ShowCreationThenDestruction(m.SurroundingRectangle(period_formula[2])), m.FadeIn(new_rod))
  scene:play(m.FadeOut(new_rod))
  local g_vect = m.GravityVector(pendulum, { length_multiple = 0.5 / 9.8 })
  scene:play(m.ShowCreationThenDestruction(m.SurroundingRectangle(period_formula[2], { color = m.YELLOW })),
    m.FadeIn(g_vect))
  local down = m.VGroup()
  for _ = 1, 10 * 45 do down:add(m.Vector(0.5 * m.DOWN)) end
  down:arrange_in_grid({ rows = 10, cols = 45, buff = m.MED_SMALL_BUFF })
  down:set_color_by_gradient(m.BLUE, m.RED)
  down:to_edge(m.RIGHT)
  down:set_color(m.YELLOW):set_opacity(0.5)
  local grows = {}
  for i, v in ipairs(down.submobjects) do grows[i] = m.GrowArrow(v, { rate_func = m.there_and_back }) end
  grows[#grows + 1] = { lag_ratio = 0.0005, run_time = 2 }
  scene:play(m.LaggedStart(unpack(grows)))
  scene:remove(down)
  scene:wait(1)
  pendulum:end_swinging(scene)

  -- FormulasAreLies
  scene:section('Formulas are lies', { source = 382 })
  C.reset(scene)
  local you = m.Randolph({ color = m.BLUE_C }):flip():to_corner(m.DR)
  local period_eq = m.Tex('\\text{Period} = 2\\pi', '\\sqrt{\\,' .. C.L .. ' / ' .. C.G .. '}')
  -- `\left(` and `\right)` in different parts are a MathJax error: `\Big`.
  local theta_eq = m.Tex('\\theta(t) = \\theta_0 \\cos\\Big(', '\\sqrt{\\,' .. C.L .. ' / ' .. C.G .. '}',
    '\\cdot t\\Big)')
  local equations = m.VGroup(theta_eq, period_eq):arrange(m.DOWN, m.LARGE_BUFF)
  local words = m.TexText('Starting angle')
  words:next_to(theta_eq, m.UL):shift(m.UP + 0.5 * m.RIGHT + m.RIGHT * 0.6)
  local theta0_point = theta_eq:get_left() + m.RIGHT * (0.36 * theta_eq:get_width()) + m.UP * 0.1
  local arrow = m.Arrow(words:get_bottom(), theta0_point, { color = m.WHITE, tip_length = 0.25 })
  scene:add(period_eq, you)
  scene:play(you:animate():change('pondering', period_eq))
  scene:play(m.TransformFromCopy(period_eq[2], theta_eq[2]), m.FadeIn(m.VGroup(theta_eq[1], theta_eq[3])))
  scene:play(m.FadeIn(words, { shift = m.LEFT }), m.GrowArrow(arrow))
  scene:wait()
  scene:play(you:animate():change('confused'))
  scene:play(m.PiCreatureSays(you, m.TexText('Lies!'):scale(2), { target_mode = 'angry', run_time = 1 }),
    equations:animate():to_edge(m.LEFT), m.FadeOut(arrow), m.FadeOut(words))
  scene:wait()

  -- MediumAnglePendulum, MediumHighAnglePendulum, HighAnglePendulum
  scene:section('Pulling it out farther', { source = 389 })
  low_angle(scene, { theta = 50 * DEG }, 2)
  scene:section('Ninety degrees', { source = 396 })
  low_angle(scene, { theta = 90 * DEG }, 1)
  scene:section('Pulled out really far', { source = 403 })
  low_angle(scene, { theta = 175 * DEG, top_point = 1.5 * m.DOWN, y_unit = 0.5, y_max = PI }, 7)
end
