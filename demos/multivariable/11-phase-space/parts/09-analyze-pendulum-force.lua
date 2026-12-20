-- AnalyzePendulumForce (pendulum.py): the arc length x = L theta,
-- gravity split along and across the rod, the angle between them, -g
-- sin(theta) and its sign, and the equation theta'' = -(g/L) sin(theta)
-- with an air resistance term.
--
-- Adapted from 3Blue1Brown's "Differential equations, a tourist's guide"
-- (_2019/diffyq/part1/ of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local PI = math.pi
local DEG = PI / 180

return function(scene)
  scene:section('Setting up the equation', { source = 414 })
  C.reset(scene)

  -- add_pendulum: the angle follows theta_tracker.
  local pendulum = m.Pendulum({ length = 5, top_point = 3.5 * m.UP, initial_theta = 60 * DEG,
    set_theta_label_height_cap = true })
  local theta_tracker = m.ValueTracker(pendulum:get_theta())
  scene:add(pendulum)
  pendulum:follow(scene, theta_tracker)
  local function set_theta(value, run_time, ...)
    scene:play(m.ChangeValue(theta_tracker, value, { run_time = run_time or 2 }), ...)
  end

  -- show_arc_length
  local angle = pendulum:get_theta()
  local top = pendulum:get_fixed_point()
  local L = pendulum.length
  local arc = m.always_redraw(function()
    local th = pendulum:get_theta()
    if math.abs(th) < 1e-3 then th = 1e-3 end
    return m.Arc({ start_angle = -PI / 2, angle = th, arc_center = top, radius = L, color = m.GREEN })
  end)
  local line = m.Line(top, top + L * m.DOWN, { stroke_width = 2 })
  local mid = -PI / 2 + angle / 2
  local radial = m.vec(math.cos(mid), math.sin(mid), 0)
  local brace = m.Brace(m.Line(m.ORIGIN, m.UP * (L * angle)), m.RIGHT)
  brace:rotate(mid + PI):move_to(top + radial * (L + m.MED_SMALL_BUFF + 0.15))
  local x_sym = m.Tex('x'):set_color(m.GREEN)
  x_sym:move_to(top + radial * (L + 0.85))
  local rhs = m.Tex('=', 'L', C.THETA):next_to(x_sym, m.RIGHT)
  local line_L = m.Tex('L'):next_to(m.Line(top, pendulum.weight:get_center()):get_center(), m.UR, m.SMALL_BUFF)
  scene:play(m.Create(arc), m.Rotate(line, angle, { about_point = top }),
    m.UpdateFromAlphaFunc(line, function(mob, a) mob:set_stroke({ width = 2 * m.there_and_back(a) }) end),
    m.GrowFromPoint(brace, line:get_end()))
  scene:play(m.FadeIn(x_sym, { shift = m.UP }))
  scene:wait()
  local blue_line = m.Line(top, pendulum.weight:get_center(), { color = m.BLUE, stroke_width = 5 })
  scene:play(m.ShowCreationThenDestruction(blue_line), m.FadeInFromDown(line_L))
  scene:play(m.TransformFromCopy(line_L, rhs[2]), m.Write(rhs[1]))
  scene:play(m.TransformFromCopy(pendulum.theta_label, rhs[3]))
  local x_eq = m.VGroup(x_sym, rhs)
  local x_target = x_eq:copy():rotate(angle / 2)
  x_target:next_to(top + radial * L, m.UL, -m.MED_SMALL_BUFF)
  scene:play(m.FadeOut(brace), m.Transform(x_eq, x_target))

  -- add_g_vect
  scene:section('Gravity', { source = 433 })
  local g_vect = m.GravityVector(pendulum, { length_multiple = 0.25 })
  local g_len = 0.25 * pendulum.gravity
  local g_word = m.always_redraw(function()
    local w = pendulum:get_weight_center()
    return m.TexText('Gravity'):rotate(-PI / 2):scale(0.75):next_to(m.Line(w, w + g_len * m.DOWN), m.RIGHT, -m.SMALL_BUFF)
  end)
  scene:play(m.FadeIn(g_vect), m.FadeIn(g_word, { shift = m.UP }))
  scene:wait()

  -- show_constraint
  local arcs = m.VGroup()
  for _, u in ipairs({ -1, 2, -1 }) do
    local d = 40 * DEG * u
    local a = m.Arc({ start_angle = theta_tracker:get_value() - PI / 2, angle = d, radius = L, arc_center = top,
      stroke_width = 2, color = m.YELLOW, stroke_opacity = 0.5 })
    scene:play(m.ChangeValue(theta_tracker, theta_tracker:get_value() + d), m.Create(a))
    arcs:add(a)
  end
  scene:play(m.FadeOut(arcs))

  -- break_g_vect_into_components
  scene:section('Components of gravity', { source = 439 })
  local function components()
    local th = pendulum:get_theta()
    local base = pendulum:get_weight_center()
    local tip = base + g_len * m.DOWN
    local x_new = m.vec(math.cos(th), math.sin(th), 0)
    local corner = base + x_new * (-g_len * math.sin(th))
    return base, corner, tip
  end
  local comp_style = { opacity = 1, width = 2 }
  local faded = { at = math.huge }
  local function faded_now() return C.now(scene) >= faded.at end
  local component_lines = m.always_redraw(function()
    local base, corner, tip = components()
    local o = faded_now() and 0.25 or 1
    local w = faded_now() and 0.5 or 2
    return m.VGroup(m.DashedLine(base, corner, { dash_length = 0.025, stroke_width = w, stroke_opacity = o }),
      m.DashedLine(corner, tip, { dash_length = 0.025, stroke_width = w, stroke_opacity = o }))
  end)
  local tangent = m.always_redraw(function()
    local base, corner = components()
    return m.Arrow(base, corner, { buff = 0, color = m.BLUE })
  end)
  local perp = m.always_redraw(function()
    local _, corner, tip = components()
    return m.Arrow(corner, tip, { buff = 0, color = m.PINK }):set_opacity(faded_now() and 0.25 or 1)
  end)
  scene:play(m.FadeIn(component_lines))
  scene:play(m.FadeIn(tangent))
  scene:wait()
  scene:play(m.FadeIn(perp))
  scene:wait()

  -- show_angle_geometry
  scene:section('The same angle', { source = 445 })
  local _, _, tip = components()
  local small_arc = m.Arc({ start_angle = PI / 2, angle = pendulum:get_theta(), radius = 0.5, arc_center = tip })
  local q_mark = m.Tex('?'):next_to(small_arc:get_center(), m.UL, m.SMALL_BUFF)
  local theta_label = m.Tex('\\theta'):move_to(q_mark)
  scene:play(m.Create(small_arc), m.Write(q_mark))
  scene:play(m.ShowCreationThenDestruction(m.SurroundingRectangle(q_mark)))
  scene:wait()
  local label_pos = top + m.vec(1.25 * math.cos(-PI / 2 + angle / 2), 1.25 * math.sin(-PI / 2 + angle / 2), 0)
  scene:play(m.ShowCreationThenDestruction(m.SurroundingRectangle(m.Square({ side_length = 0.3 }):move_to(label_pos))))
  scene:play(m.TransformFromCopy(m.Tex('\\theta'):set_height(0.25):move_to(label_pos), theta_label), m.FadeOut(q_mark))
  scene:wait()
  local base, corner = components()
  local wig = m.Arrow(base, corner, { buff = 0, color = m.BLUE })
  scene:play(m.ApplyWave(wig), { run_time = 1 })
  scene:remove(wig)
  local gwig = m.Arrow(base, tip, { buff = 0, color = m.YELLOW })
  scene:play(m.ApplyWave(gwig), { run_time = 1 })
  scene:remove(gwig)
  scene:wait()
  scene:play(m.FadeOut(small_arc), m.FadeOut(theta_label))

  -- show_gsin_formula
  scene:section('g sine theta', { source = 455 })
  local g_term = m.always_redraw(function()
    local w = pendulum:get_weight_center()
    return m.Tex('-g'):next_to(m.Line(w, w + g_len * m.DOWN), pendulum:get_theta() >= 0 and m.RIGHT or m.LEFT,
      m.SMALL_BUFF)
  end)
  local function vect_label(tex, a, b, direction)
    local label = m.Tex(tex):scale(0.7)
    label:add_background_rectangle()
    local d = b - a
    local len = math.sqrt(d[1] * d[1] + d[2] * d[2])
    if label:get_width() > 0.9 * len and len > 0.05 then label:set_width(0.9 * len) end
    local ang = math.atan2(d[2], d[1])
    ang = (ang + PI / 2) % PI - PI / 2
    label:next_to(m.ORIGIN, direction, m.SMALL_BUFF)
    label:rotate(ang, { about_point = m.ORIGIN })
    label:shift((a + b) / 2)
    return label
  end
  local g_sin = m.always_redraw(function()
    local base, corner = components()
    return vect_label('-g\\sin(\\theta)', base, corner, m.UP)
  end)
  local g_cos = m.always_redraw(function()
    local _, corner, tp = components()
    return vect_label('-g\\cos(\\theta)', corner, tp, m.DOWN):set_opacity(faded_now() and 0.25 or 1)
  end)
  scene:play(m.FadeOut(g_word), m.FadeIn(g_term))
  scene:wait()
  scene:play(m.FadeIn(g_sin, { shift = m.UP * 0.2 }))
  scene:wait()
  scene:play(m.FadeIn(g_cos, { shift = m.DOWN * 0.2 }))
  scene:wait()

  -- show_sign
  scene:section('The sign of theta', { source = 466 })
  local theta_decimal = m.always_redraw(function()
    local th = pendulum:get_theta()
    local p = top + m.vec(1.25 * math.cos(-PI / 2 + th / 2), 1.25 * math.sin(-PI / 2 + th / 2), 0)
    return m.DecimalNumber(th, { include_sign = true }):set_color(th > 0 and m.GREEN or m.RED)
      :next_to(p, m.DOWN, 0.35)
  end)
  scene:play(m.FadeIn(theta_decimal, { shift = m.UP }), m.FadeOut(x_eq), m.FadeOut(line_L))
  set_theta(-60 * DEG, 4)
  set_theta(60 * DEG, 4)
  scene:play(m.FadeOut(theta_decimal), m.FadeIn(x_eq))

  -- show_acceleration_formula
  scene:section('Acceleration', { source = 480 })
  local eq_parts = m.Tex('a =', '\\ddot' .. C.col(m.GREEN, 'x'), '=', '-g\\sin\\big(' .. C.THETA .. '\\big)')
  eq_parts:to_edge(m.LEFT)
  scene:play(m.TransformFromCopy(x_sym, eq_parts[2]), m.Write(eq_parts[1]))
  scene:wait()
  scene:play(m.Write(eq_parts[3]), m.TransformFromCopy(g_sin, eq_parts[4]))
  scene:wait()

  -- show_acceleration_at_different_angles
  scene:section('Checking it at other angles', { source = 487 })
  faded.at = scene.time
  scene:play(m.FadeOut(x_eq), { run_time = 1 })
  set_theta(0)
  scene:wait(2)
  set_theta(89.9 * DEG, 3)
  scene:wait(2)
  set_theta(60 * DEG, 2, m.FadeIn(x_eq))
  scene:wait()

  scene:section('Theta double dot', { source = 507 })
  local ddot_L = m.Tex('L\\ddot' .. C.THETA):move_to(eq_parts[2], m.DOWN)
  local eq3 = m.Tex('='):rotate(PI / 2):next_to(ddot_L, m.UP)
  local second_target = eq_parts[2]:copy():next_to(eq3, m.UP)
  scene:play(m.FadeInFromDown(ddot_L), m.Write(eq3), m.Transform(eq_parts[2], second_target))
  scene:wait(2)
  local final = m.Tex('\\ddot' .. C.THETA, '=', '-{g \\over L}\\sin\\big(' .. C.THETA .. '\\big)', { display = true })
  final:to_edge(m.LEFT)
  scene:play(m.FadeOut(m.VGroup(eq_parts[1], eq_parts[2], eq3)), m.ReplacementTransform(m.VGroup(ddot_L, eq_parts[3],
    eq_parts[4]), final))
  scene:wait()

  scene:section('Air resistance', { source = 516 })
  local mu_term = m.Tex('-\\mu\\dot' .. C.THETA)
  local with_mu = m.Tex('\\ddot' .. C.THETA, '=', '-\\mu\\dot' .. C.THETA,
    '-{g \\over L}\\sin\\big(' .. C.THETA .. '\\big)', { display = true })
  with_mu:to_edge(m.LEFT)
  local mu_brace = m.Brace(with_mu, m.UP)
  local lo, hi = with_mu:get_bounds()
  mu_brace = m.Brace(m.Line(m.vec(lo[1] + 0.28 * (hi[1] - lo[1]), hi[2], 0),
    m.vec(lo[1] + 0.47 * (hi[1] - lo[1]), hi[2], 0)), m.UP)
  local mu_word = m.TexText('Air resistance'):next_to(mu_brace, m.UP, m.SMALL_BUFF)
  scene:play(m.ReplacementTransform(final, with_mu))
  scene:play(m.GrowFromCenter(mu_brace), m.FadeInFromDown(mu_word))
  scene:wait(4)
  pendulum:unfollow(scene)
end
