-- ManipulateSinExpSurface (_2019/diffyq/part3/temperature_graphs.py), with
-- HeatEquationFrame (wordy_scenes.py) laid over it where the video does: the
-- sine shifts to a cosine (flat at x = 0), cos(x) e^{-alpha t} still solves
-- the equation, a frequency omega bends the wave more sharply, its second
-- derivative picks up omega^2, and the decay rebalances to
-- e^{-alpha omega^2 t}.
--
-- Adapted from 3Blue1Brown's "Solving the heat equation | DE3"
-- (github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local H = require 'parts.heat'
local MS = require 'parts.manipulate-surface'

local PI, TAU = math.pi, 2 * math.pi

local SIDE = { phi = 90 * m.DEGREES, theta = -90 * m.DEGREES, zoom = 1, focus = { 0, 0, -0.3 } }
local TILT = { phi = 85 * m.DEGREES, theta = -80 * m.DEGREES, zoom = 0.6, focus = { 0, 6, -0.3 } }

local function hud(mob) mob:fix_in_frame() return mob end

-- HeatEquationFrame: the equation over the frame, its sides flashed.
local function heat_equation_frame(scene)
  local terms = m.VGroup(
    H.tex('{\\partial T \\over \\partial {t}}({x}, {t})', { display = true }),
    m.Tex('='), m.Tex('\\alpha \\cdot'),
    H.tex('{\\partial^2 T \\over \\partial {x}^2}({x}, {t})', { display = true })
  ):arrange(m.RIGHT, 0.15)
  terms:to_edge(m.UP, m.MED_SMALL_BUFF)
  local bg = hud(m.BackgroundRectangle(terms))
  hud(terms)
  -- HUD flashes need their rectangles fixed in the frame too.
  local function flash(mob, color)
    return m.ShowCreationThenFadeOut(hud(m.SurroundingRectangle(mob, { color = color or m.YELLOW })))
  end
  scene:play(m.FadeIn(bg), m.FadeIn(terms))
  scene:play(flash(terms[4], m.GREEN))
  scene:wait(0.5)
  scene:play(flash(terms[1]))
  scene:play(m.FadeOut(terms), m.FadeOut(bg))
end

return function(scene)
  H.begin(scene, 'From sine to cosine', 607, { three_d = true })
  local axes, y_axis = MS.setup_axes()
  scene:set_camera_orientation(SIDE)
  scene:add(axes)
  local tr = MS.trackers()

  -- add_sine_wave
  local graph = MS.graph(axes, tr)
  local sin_label = hud(MS.tex('\\sin\\left({x}\\right)'):move_to(m.vec(-2.6, 2.75, 0)))
  scene:play(m.Create(graph), m.Write(sin_label))
  scene:wait()

  -- shift_sine_to_cosine
  local cos_label = hud(MS.tex('\\cos\\left({x}\\right)'):move_to(sin_label):shift(m.LEFT))
  scene:play(m.ChangeValue(tr.phi, 0), m.FadeOut(sin_label, { shift = m.LEFT }), m.FadeIn(cos_label, { shift = m.RIGHT }),
    { run_time = 2 })
  local start = axes:c2p(0, 0, 1)
  local left_tangent = m.Line(start, start + m.RIGHT, { stroke_width = 5 })
  scene:play(m.Create(left_tangent))
  scene:play(m.FadeOut(left_tangent))

  -- show_derivatives_of_cos
  scene:section('Derivatives of cosine', { source = 619 })
  local ddx_group = hud(MS.ddx_group(cos_label, MS.tex('-\\sin\\left({x}\\right)'), MS.tex('-\\cos\\left({x}\\right)')))
  scene:play(m.FadeIn(ddx_group))
  scene:wait()
  local cos_exp_label = hud(MS.tex('\\cos\\left({x}\\right) e^{-\\alpha {t}}'):move_to(cos_label, m.LEFT))
  local ddx_exp_group = hud(MS.ddx_group(cos_exp_label, MS.tex('-\\sin\\left({x}\\right) e^{-\\alpha {t}}'),
    MS.tex('-\\cos\\left({x}\\right) e^{-\\alpha {t}}')))
  scene:play(m.FadeTransform(cos_label, cos_exp_label), m.FadeTransform(ddx_group, ddx_exp_group))

  -- show_cos_exp_surface
  scene:section('The cosine solution', { source = 623 })
  local max_t = m.ValueTracker(0)
  local surface = MS.surface(axes, tr, max_t)
  scene:add(surface)
  scene:move_camera({ phi = TILT.phi, theta = TILT.theta, zoom = TILT.zoom, focus = TILT.focus, run_time = 4,
    added_anims = { m.ChangeValue(max_t, 15, { run_time = 4 }), m.Write(y_axis) } })
  scene:wait()

  -- change_frequency
  scene:section('Changing the frequency', { source = 632 })
  local cos_omega = hud(MS.tex('\\cos\\left(\\omega \\cdot {x}\\right)'):move_to(cos_exp_label, m.LEFT))
  local omega_mark = MS.tex('\\omega')
  omega_mark:move_to(cos_omega:get_center() + m.vec(0.05, 0, 0))
  local brace = hud(m.Brace(omega_mark, m.UP, { buff = m.SMALL_BUFF }))
  local omega_decimal = m.always_redraw(function()
    local d = H.live_number(tr.omega:get_value(), { color = MS.OMEGA_HEX, font_size = 40 })
    d:next_to(brace, m.UP, m.SMALL_BUFF)
    d:fix_in_frame()
    return d
  end)
  scene:move_camera({ phi = SIDE.phi, theta = SIDE.theta, zoom = SIDE.zoom, focus = SIDE.focus, run_time = 1,
    added_anims = { m.FadeOut(surface), m.FadeOut(y_axis), m.FadeOut(cos_exp_label), m.FadeOut(ddx_exp_group),
      m.FadeIn(cos_omega), m.GrowFromCenter(brace), m.FadeInFromDown(omega_decimal) } })
  for _, n in ipairs({ 2, 6, 1, 4 }) do
    scene:play(m.ChangeValue(tr.omega, n * PI / 10, { run_time = 2 }))
    scene:wait()
  end
  scene:wait()

  -- talk_through_omega
  scene:section('Omega times x', { source = 652 })
  local x_tracker = m.ValueTracker(0)
  local v_line = m.always_redraw(function()
    local x = x_tracker:get_value()
    return m.DashedLine(axes:c2p(x, 0, 0), axes:c2p(x, 0, MS.func(tr)(x, 0)))
  end)
  local x_mark = MS.tex('{x}')
  x_mark:move_to(cos_omega:get_center() + m.vec(0.62, 0, 0))
  local x_brace = hud(m.Brace(x_mark, m.DOWN))
  local x_decimal = m.always_redraw(function()
    local d = H.live_number(x_tracker:get_value(), { color = m.GREEN, font_size = 40 })
    d:next_to(x_brace, m.DOWN, m.SMALL_BUFF)
    d:fix_in_frame()
    return d
  end)
  scene:add(v_line, x_brace, x_decimal)
  scene:play(m.ChangeValue(x_tracker, 5, { run_time = 5, rate_func = m.linear }))
  scene:play(m.FadeOut(v_line), m.FadeOut(x_brace), m.FadeOut(x_decimal))

  -- show_cos_omega_derivatives
  scene:section('The chain rule', { source = 661 })
  local d1 = MS.tex('-\\omega \\sin\\left(\\omega \\cdot {x}\\right)')
  local d2 = MS.tex('-\\omega^2 \\cos\\left(\\omega \\cdot {x}\\right)')
  local ddx_omega_group = hud(MS.ddx_group(cos_omega, d1, d2))
  local rect = hud(m.Rectangle({ width = 0.75, height = 0.6, color = m.YELLOW }))
  rect:move_to(d2:get_left() + m.vec(0.55, 0.05, 0))
  scene:play(m.FadeIn(ddx_omega_group))
  scene:wait()
  scene:play(m.ShowCreationThenFadeOut(rect))
  scene:wait()

  -- HeatEquationFrame
  scene:section('The right-hand side picks up omega squared', { source = 674 })
  -- The frame's equation takes the top: the formulas there make way.
  scene:play(m.FadeOut(ddx_omega_group), m.FadeOut(cos_omega), m.FadeOut(brace), m.FadeOut(omega_decimal),
    { run_time = 0.5 })
  heat_equation_frame(scene)

  -- show_rebalanced_exp
  scene:section('Rebalancing the exponential', { source = 681 })
  local cos_exp = hud(MS.tex('\\cos\\left(\\omega \\cdot {x}\\right) e^{-\\alpha \\omega^2 {t}}'))
  cos_exp:move_to(cos_omega, m.LEFT)
  scene:play(m.FadeIn(cos_exp), { run_time = 0.5 })
  brace:shift(m.RIGHT * 4)
  scene:move_camera({ phi = 80 * m.DEGREES, theta = -80 * m.DEGREES, zoom = TILT.zoom, focus = TILT.focus, run_time = 1,
    added_anims = { m.FadeIn(surface), m.FadeIn(y_axis), cos_exp:animate():shift(m.RIGHT * 4), m.FadeIn(brace),
      m.FadeIn(omega_decimal) } })
  scene:play(m.ChangeValue(tr.omega, TAU / 10, { run_time = 4 }))
end
