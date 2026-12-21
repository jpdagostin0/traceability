-- ExponentialDecay (_2019/diffyq/part3/staging.py), with ExpVideoWrapper
-- (wordy_scenes.py) cut in where the narration points to the video on e:
-- df/dt = -0.2 f, the value falling at a rate proportional to itself, the
-- graph Ce^{-0.2t} traced over time, and d/dt of the exponential.
--
-- Adapted from 3Blue1Brown's "Solving the heat equation | DE3"
-- (github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local H = require 'parts.heat'

local exp, max, min = math.exp, math.max, math.min

local Y_HEX, G_HEX = '#FFFF00', '#83C167'

return function(scene)
  H.begin(scene, 'Exponential decay', 269)
  local k = 0.2
  local T0 = scene:duration()

  -- Pi creature and bubble.
  local randy = m.Randolph({ height = 2.5 })
  randy:flip()
  randy:move_to(m.RIGHT * 3)
  randy:to_edge(m.DOWN)
  local exp_tex = m.Tex('Ce^{', '\\textcolor{' .. G_HEX .. '}{-0.2}', 't}')
  local bubble = m.ThoughtBubble(exp_tex, { at = randy:get_corner(m.UL) + m.RIGHT * 0.3, direction = m.LEFT,
    kind = 'thought' })
  bubble.shape:set_fill(m.GREY_E, 1)

  -- Axes.
  local axes = m.Axes({ x_range = { 0, 13, 1 }, y_range = { -4, 4, 1 }, axis_config = { color = m.GREY_B } })
  axes:scale(0.9)
  axes:to_edge(m.LEFT, m.LARGE_BUFF)
  local x_extra = m.VGroup(m.TexText('Time'):next_to(axes.x_axis:get_end(), m.DR):shift_onto_screen())
  for x = 1, 12 do x_extra:add(m.Tex(tostring(x), { font_size = 24 }):next_to(axes:c2p(x, 0), m.DOWN, 0.1)) end
  local y_extra = m.VGroup(m.Tex('f', { color = m.YELLOW }):next_to(axes.y_axis:get_corner(m.UR), m.RIGHT))
  for y = -4, 4 do
    if y ~= 0 then y_extra:add(m.Tex(tostring(y), { font_size = 24 }):next_to(axes:c2p(0, y), m.LEFT, 0.1)) end
  end
  local x_axis = m.VGroup(axes.x_axis, x_extra)
  local y_axis = m.VGroup(axes.y_axis, y_extra)

  -- The value: it decays from 3 from the start; reset to 3 over one second
  -- at R0, after which the tip also moves right at one unit per second.
  local R0, R1
  local function state(t)
    if not R0 or t < R0 then return 0, 3 * exp(-k * (t - T0)) end
    if t < R1 then
      local y0 = 3 * exp(-k * (R0 - T0))
      return 0, y0 + (3 - y0) * m.smooth(t - R0)
    end
    return t - R1, 3 * exp(-k * (t - R1))
  end
  local function now() return m.frame_time(T0) end
  local tip_group = m.always_redraw(function()
    local x, y = state(now())
    local p = axes:c2p(x, y)
    local tip = m.Triangle({ color = m.YELLOW, fill_opacity = 1, stroke_width = 0 })
    tip:rotate(-90 * H.DEG)
    tip:set_width(0.25)
    tip:move_to(p, m.LEFT)
    local decimal = H.live_number(y, { font_size = 36 })
    decimal:next_to(tip, m.RIGHT, m.SMALL_BUFF)
    local len = 2.5 * k * y
    local g = m.VGroup(tip, decimal)
    if len > 0.02 then
      g:add(m.Arrow(p, p + m.DOWN * len, { buff = 0, color = m.RED, stroke_width = 4,
        max_tip_length_to_length_ratio = 0.2 }))
    end
    -- TracedPath: the graph drawn so far.
    if x > 0.01 then
      local pts = {}
      for i = 0, 60 do
        local u = x * i / 60
        pts[#pts + 1] = axes:c2p(u, 3 * exp(-k * u))
      end
      g:add(m.VMobject(pts, { color = m.YELLOW, stroke_width = 3 }))
    end
    return g
  end)

  local ode = m.Tex('{d\\textcolor{' .. Y_HEX .. '}{f} \\over dt}(t)', '=', '\\textcolor{' .. G_HEX .. '}{-0.2}',
    '\\cdot \\textcolor{' .. Y_HEX .. '}{f}(t)')
  ode:to_edge(m.UP)

  scene:add(y_axis, tip_group, randy, ode)
  local rect = m.Rectangle({ width = 1.5, height = 1.2, color = m.YELLOW })
  rect:move_to(ode[1]:get_center())
  local rect2 = m.Rectangle({ width = 1.25, height = 0.8, color = m.YELLOW })
  rect2:move_to(ode[4]:get_center())
  scene:play(m.Create(rect))
  scene:wait()
  scene:play(m.Transform(rect, rect2))
  scene:wait(3)

  -- Show graph over time.
  randy:change_mode('thinking')
  scene:play(m.DrawBorderThenFill(bubble.shape), m.Write(exp_tex), m.FadeOut(rect))
  R0 = scene:duration()
  R1 = R0 + 1
  scene:play(m.Create(x_axis))
  scene:wait(4)

  -- ExpVideoWrapper: "Need a refresher?" the video on e.
  scene:section('A refresher on e', { source = 283 })
  -- The veil and screen sit in front of the graph (coplanar fills in the
  -- chapter's ThreeDScene drew the graph through them). The screen shows a
  -- still of the e video: "What is e?", a^t and d(a^t)/dt = a^t ln(a).
  local veil = m.FullScreenFadeRectangle({ fill_color = m.GREY_E, fill_opacity = 1 })
  veil:shift(m.OUT * 0.5)
  local screen = m.Screen({ height = 6, content = function()
    local g = m.VGroup()
    local axes = m.Axes({ x_range = { -1, 4, 1 }, y_range = { 0, 8, 2 }, x_length = 6, y_length = 3.4,
      axis_config = { stroke_opacity = 0.5 } })
    g:add(axes, axes:plot(function(t) return 2 ^ t end, { x_range = { -1, 3 }, color = m.YELLOW }))
    local q = m.TexText('What is $e$?'):scale(1.5)
    q:move_to(m.vec(0, 1.3, 0))
    local d = m.Tex('{d(a^t) \\over dt} = a^t \\ln(a)')
    d:move_to(m.vec(1.2, -1.2, 0))
    g:add(q, d)
    return g
  end })
  screen:center()
  screen:shift(m.OUT * 0.6)
  scene:play(m.FadeIn(veil), m.FadeIn(screen, { shift = m.DOWN }))
  scene:wait(1.5)
  scene:play(m.FadeOut(veil), m.FadeOut(screen), { run_time = 0.5 })

  -- Show derivative of exponential.
  scene:section('The derivative of an exponential', { source = 286 })
  local eq = m.Tex('=')
  eq:next_to(ode[2], m.DOWN, m.LARGE_BUFF)
  local exp_target = exp_tex:copy()
  exp_target:next_to(eq, m.LEFT)
  local d_dt = m.Tex('{d \\over dt}')
  d_dt:next_to(exp_target, m.LEFT)
  local const = m.Tex('-0.2', { color = m.GREEN })
  const:next_to(eq, m.RIGHT)
  local dot = m.Tex('\\cdot')
  dot:next_to(const, m.RIGHT, 2 * m.SMALL_BUFF)
  local exp_copy = exp_tex:copy()
  exp_copy:next_to(dot, m.RIGHT, 2 * m.SMALL_BUFF)
  scene:play(m.Transform(exp_tex, exp_target), m.FadeOut(bubble.shape), m.FadeIn(d_dt), m.FadeIn(eq))
  scene:wait(1.5)
  scene:play(m.FadeTransform(exp_target[2]:copy(), const))
  scene:wait()
  local brect = m.SurroundingRectangle(exp_target, { color = m.BLUE, stroke_width = 2 })
  scene:play(m.FadeIn(brect))
  scene:play(m.Write(dot), m.TransformFromCopy(exp_tex, exp_copy), brect:animate():move_to(exp_copy))
  scene:play(m.FadeOut(brect))
  scene:wait(0.5)
end
