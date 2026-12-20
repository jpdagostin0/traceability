-- IntroduceVectorField (phase_space.py): the state as a vector, its
-- derivative (theta-dot, theta-double-dot) drawn at the state's point, the
-- meaning of each coordinate, and the whole field of such vectors.
--
-- Adapted from 3Blue1Brown's "Differential equations, a tourist's guide"
-- (_2019/diffyq/part1/phase_space.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local P = require 'parts.phase'

local PI = math.pi
local DEG = PI / 180

local TH, THD, THDD = C.col(m.BLUE, '\\theta'), C.col(m.YELLOW, '\\dot\\theta'), C.col(m.RED, '\\ddot\\theta')

local function vector_symbol(a, b) return C.get_vector_symbol(a, b):scale(0.9) end

return function(scene)
  scene:section('A vector field', { source = 805 })
  C.reset(scene)
  local plane = P.plane()
  scene:add(plane)
  local cfg = {}
  for k, v in pairs(P.BIG) do cfg[k] = v end
  cfg.initial_theta, cfg.omega = -80 * DEG, 1
  local th_tr, om_tr = m.ValueTracker(cfg.initial_theta), m.ValueTracker(cfg.omega)
  local driver = P.driver(scene, th_tr, om_tr, cfg)
  driver:track()
  local state = P.state_picture(scene, driver, cfg)
  P.show_state(scene, state, driver)
  local field_func = P.field_func(plane, cfg)
  local field = m.VectorField(field_func, { max_magnitude = 3 })

  -- add_equation
  local ode = m.Tex(THDD .. '(t)', '=', '-\\mu ' .. THD .. '(t)', '-{g \\over L}\\sin\\big(' .. TH .. '(t)\\big)')
  ode:set_width(state.rect:get_width() - m.MED_LARGE_BUFF)
  ode:next_to(state.rect:get_top(), m.DOWN, m.SMALL_BUFF)
  local ode_word = m.TexText('Differential equation'):match_width(ode):next_to(ode, m.DOWN)
  scene:play(m.FadeIn(ode, { shift = 0.5 * m.DOWN }), m.FadeIn(ode_word, { shift = 0.5 * m.UP }))

  -- preview_vector_field
  scene:play(m.FadeIn(field, { run_time = 2, lag_ratio = 0.002 }))
  scene:wait(2)
  scene:play(m.FadeOut(field))
  scene:wait(4)

  -- write_vector_derivative
  scene:section('The state as a vector', { source = 811 })
  local dot_color = { white_at = math.huge }
  local dot = m.always_redraw(function()
    return m.Dot(plane:c2p(driver:get()), { color = C.now(scene) >= dot_color.white_at and m.WHITE or m.PINK })
  end)
  local p0 = plane:c2p(driver:get(scene.time))
  local vect = m.Arrow(plane:c2p(0, 0), p0, { buff = 0, color = m.PINK })
  local vect_sym = vector_symbol(TH .. '(t)', THD .. '(t)'):next_to(p0, m.UP, m.MED_LARGE_BUFF)
  local d_vect_sym = vector_symbol(THD .. '(t)', THDD .. '(t)')
  local ddt = m.Tex('{d \\over dt}', { display = true })
  ddt:set_height(0.9 * vect_sym:get_height()):next_to(vect_sym, m.LEFT)
  local equals = m.Tex('='):next_to(vect_sym, m.RIGHT, m.SMALL_BUFF)
  equals:add_background_rectangle()
  d_vect_sym:next_to(equals, m.RIGHT, m.SMALL_BUFF)
  scene:play(m.TransformFromCopy(state.rect, vect))
  scene:play(m.FadeInFromDown(vect_sym))
  scene:wait(3)
  scene:play(m.ReplacementTransform(vect, m.Dot(p0, { color = m.PINK })))
  scene:add(dot)
  scene:wait()
  scene:play(m.ShowCreationThenDestruction(m.SurroundingRectangle(vect_sym)))
  scene:wait(6)

  scene:section('Its derivative', { source = 823 })
  scene:play(m.Write(ddt))
  scene:play(plane.y_numbers:animate():set_opacity(0), m.FadeIn(equals, { shift = m.LEFT }),
    m.TransformFromCopy(vect_sym, d_vect_sym))
  scene:wait()
  local equation = m.VGroup(ddt, vect_sym, equals, d_vect_sym)
  local angle_tr, mag_tr = m.ValueTracker(0), m.ValueTracker(0.75)
  local d_vect = m.always_redraw(function()
    local base = plane:c2p(driver:get())
    local a, r = angle_tr:get_value(), mag_tr:get_value()
    return m.Arrow(base, base + m.vec(r * math.cos(a), r * math.sin(a), 0), { buff = 0, color = m.WHITE })
  end)
  local eq_target = equation:copy():to_edge(m.RIGHT, m.LARGE_BUFF)
  scene:play(m.Transform(equation, eq_target), m.FadeIn(d_vect))
  scene:wait()
  scene:play(m.ChangeValue(angle_tr, 120 * DEG))
  scene:play(m.ChangeValue(mag_tr, 1.5))
  scene:wait()

  scene:section('Attached to the point', { source = 833 })
  local factor = m.ValueTracker(2)
  local real_d_vect = m.always_redraw(function()
    local base = plane:c2p(driver:get())
    local v = field:get_vector(base)
    if not v then return m.VGroup() end
    return v:scale(factor:get_value(), { about_point = base })
  end)
  scene:play(m.ShowCreationThenDestruction(m.SurroundingRectangle(d_vect_sym)), m.FadeOut(d_vect))
  scene:wait()
  dot_color.white_at = scene.time
  scene:play(m.TransformFromCopy(d_vect_sym, field:get_vector(p0):scale(2, { about_point = p0 })))
  scene:add(real_d_vect)
  scene:wait()

  -- Take a walk along the field for 1.3 units of time.
  local seg = driver:flow(2)
  scene:wait(1.3)
  driver:track()
  scene:wait(3.7)

  -- interpret_first_coordinate
  scene:section('The first coordinate', { source = 846 })
  local first = m.VGroup(vect_sym:get_entries()[1], d_vect_sym:get_entries()[1]):copy()
  local rect = m.SurroundingRectangle(first, { color = m.YELLOW, stroke_width = 2 })
  scene:play(m.Create(rect), equation:animate():fade(0.5))
  scene:wait()
  local om0 = om_tr:get_value()
  scene:play(m.ChangeValue(om_tr, om0 + 2))
  scene:wait()
  scene:play(m.ChangeValue(om_tr, om0 - 4))
  scene:wait()
  scene:play(m.ChangeValue(om_tr, om0))
  scene:wait()
  scene:play(equation:animate():set_opacity(1), m.FadeOut(rect))

  -- interpret_second_coordinate
  scene:section('The second coordinate', { source = 864 })
  local second = m.VGroup(vect_sym:get_entries()[2], d_vect_sym:get_entries()[2])
  local rect2 = m.SurroundingRectangle(second, { color = m.YELLOW, stroke_width = 2 })
  local expanded = vector_symbol(THD .. '(t)', '-\\mu ' .. THD .. '(t) - (g / L)\\sin\\big(' .. TH .. '(t)\\big)')
  expanded:move_to(d_vect_sym):to_edge(m.RIGHT, m.MED_SMALL_BUFF)
  local equals2 = m.Tex('='):next_to(expanded, m.LEFT, m.SMALL_BUFF)
  scene:play(m.Create(rect2))
  scene:wait()
  local eq2_target = equation:copy():next_to(equals2, m.LEFT, m.SMALL_BUFF)
  scene:play(m.FadeIn(expanded, { shift = m.LEFT }), m.FadeIn(equals2), m.Transform(equation, eq2_target),
    m.FadeOut(rect2))
  scene:wait(8)

  -- show_full_vector_field
  scene:section('The whole field', { source = 881 })
  local full = m.VGroup(equation, equals2, expanded)
  local full_target = full:copy():scale(0.7):to_edge(m.DOWN, m.LARGE_BUFF):to_edge(m.LEFT, m.MED_SMALL_BUFF)
  local backing = m.BackgroundRectangle(full_target)
  scene:play(m.FadeIn(field, { run_time = 3, lag_ratio = 0.002 }), m.FadeIn(backing),
    m.Transform(full, full_target), m.ChangeValue(factor, 1))
  scene:add(state.rect, state.pendulum.live, ode, ode_word, backing, full, dot, real_d_vect)
  scene:wait(6)

  scene.phase = { saved = C.stash(scene), plane = plane, field = field, state = state, driver = driver, dot = dot, ode = ode,
    ode_word = ode_word, full = full, backing = backing, real_d_vect = real_d_vect, cfg = cfg }
end
