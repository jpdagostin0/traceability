-- ShowGravityAcceleration (staging.py): a field of downward
-- arrows, 9.8 m/s per second, a thrown ball whose velocity gains the same
-- downward step every second, and the symbol g.
--
-- Adapted from 3Blue1Brown's "Differential equations, a tourist's guide"
-- (_2019/diffyq/part1/ of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local P = require 'parts.projectile'

return function(scene)
  scene:section('Gravitational acceleration', { source = 133 })
  C.reset(scene)

  -- add_gravity_field
  local field = m.VectorField(function() return m.DOWN end, { opacity = 0.5 })
  scene:add(field)

  -- add_title
  local title = m.TexText('Gravitational acceleration'):scale(1.5):to_edge(m.UP)
  title:add_background_rectangle({ buff = 0.05, opacity = 1 })
  scene:play(m.FadeInFromDown(title))

  -- pulse_gravity_down
  scene:play(field:animate({ rate_func = m.there_and_back, run_time = 2 }):set_opacity(1))

  -- show_g_value
  local g_eq = m.Tex('-9.8', '{\\text{m/s}', '\\over', '\\text{s}}', { display = true })
  g_eq:scale(2):center()
  local num, ms, per, s = g_eq[1], g_eq[2], g_eq[3], g_eq[4]
  scene:add(num)
  scene:wait(0.75)
  scene:play(m.FadeIn(ms, { shift = 0.25 * m.DOWN, run_time = 0.5 }))
  scene:wait(0.25)
  scene:play(m.LaggedStart(m.GrowFromPoint(per, per:get_left()), m.FadeIn(s, { shift = 0.5 * m.UP }),
    { lag_ratio = 0.7, run_time = 0.75 }))
  scene:wait()
  local target = g_eq:copy():scale(0.5):next_to(title, m.DOWN)
  scene:play(m.Transform(g_eq, target))

  -- show_trajectory
  scene:section('Velocity every second', { source = 146 })
  local total_time = 6
  local p0 = 3 * m.DOWN + 5 * m.LEFT
  local v0 = 2.8 * m.UP + 1.5 * m.RIGHT
  local g = 0.9 * m.DOWN
  local function pos(t) return p0 + v0 * t + g * (0.5 * t * t) end
  local function vel(t) return v0 + g * t end
  local tracker = m.ValueTracker(0)
  local ball_template = P.get_ball()
  local function ball_at(t)
    return ball_template:copy():rotate(t, { about_point = ball_template:get_center() }):move_to(pos(t))
  end
  local function v_vect_at(t)
    local v = vel(t) * 0.5
    local start = pos(t)
    return m.Arrow(start, start + v, { buff = 0, color = m.RED, tip_length = 0.2, stroke_width = 2 })
  end
  local function trajectory(t1)
    local pts = {}
    local n = math.max(2, math.floor(t1 * 20))
    for i = 0, n do pts[#pts + 1] = pos(t1 * i / n) end
    local d = m.VMobject(pts, { color = m.WHITE, stroke_width = 1 })
    d.dash_length = 0.08
    return d
  end
  local dashed = m.always_redraw(function()
    local t = tracker:get_value()
    if t <= 0.01 then return m.VGroup() end
    return trajectory(t)
  end)
  local ball = m.always_redraw(function() return ball_at(tracker:get_value()) end)
  local v_vect = m.always_redraw(function() return v_vect_at(tracker:get_value()) end)
  local time_label = m.TexText('Time = '):shift(m.MED_SMALL_BUFF * m.LEFT)
  local time = m.always_redraw(function()
    return m.DecimalNumber(tracker:get_value(), { num_decimal_places = 2 }):next_to(time_label, m.RIGHT)
  end)
  local time_group = m.VGroup(time_label, time)
  time_label:to_edge(m.DOWN):shift(m.LEFT * 0.6)
  scene:add(time_label, time, dashed, v_vect, ball)

  local v_vect_copies = m.VGroup()
  local ball_copies = m.VGroup()
  for t1 = 0, total_time - 1 do
    local vc = v_vect_at(t1)
    v_vect_copies:add(vc)
    local bc = ball_at(t1)
    ball_copies:add(bc)
    scene:add(vc, bc)
    local flash_rect = m.Rectangle({ width = 60, height = 40, stroke_width = 0, fill_color = m.WHITE,
      fill_opacity = 0.2 })
    scene:play(m.ChangeValue(tracker, t1 + 1, { rate_func = m.linear }),
      m.FadeOut(flash_rect, { rate_func = function(a) return m.smooth(math.min(1, a * 10)) end }),
      { run_time = 1 })
  end
  scene:play(m.FadeOut(m.VGroup(time_label, time)))
  scene:wait()

  -- combine_v_vects
  scene:section('The same downward step', { source = 158 })
  local v_vects = v_vect_copies:copy()
  local new_center = 2 * m.DOWN + 2 * m.LEFT
  local targets = m.VGroup()
  for i, vect in ipairs(v_vects.submobjects) do
    local s0, e0 = vect:get_start(), vect:get_end()
    local d = (e0 - s0) * 1.5
    targets:add(m.Arrow(new_center, new_center + d, { buff = 0, color = m.RED, tip_length = 0.2, stroke_width = 2 }))
  end
  scene:play(m.Transform(v_vects, targets))
  local delta_vects, braces, amounts = m.VGroup(), m.VGroup(), m.VGroup()
  for i = 1, targets:len() - 1 do
    local a = m.Arrow(targets[i]:get_end(), targets[i + 1]:get_end(), { buff = 0.01, color = m.YELLOW })
    a:set_opacity(0.5)
    delta_vects:add(a)
    local brace = m.Brace(m.Line(a:get_start(), a:get_end()), m.RIGHT)
    brace:next_to(a, m.RIGHT, 0.2 * m.SMALL_BUFF)
    braces:add(brace)
    amounts:add(m.TexText('9.8 m/s'):scale(0.5):next_to(brace, m.RIGHT, m.SMALL_BUFF))
  end
  scene:play(m.FadeOut(field), m.FadeIn(delta_vects, { lag_ratio = 0.1 }))
  scene:play(m.LaggedStartMap(m.GrowFromCenter, braces),
    m.LaggedStart(unpack((function()
      local l = {}
      for i, a in ipairs(amounts.submobjects) do l[i] = m.FadeIn(a, { shift = m.RIGHT * 0.3 }) end
      l[#l + 1] = { lag_ratio = 0.05 }
      return l
    end)())))
  scene:wait()

  -- show_g_symbol
  local gsym = m.Tex('g'):scale(1.5):set_color(m.YELLOW)
  local brace = m.Brace(g_eq, m.UP, { buff = m.SMALL_BUFF })
  gsym:next_to(brace, m.UP)
  scene:play(m.FadeOut(title), m.GrowFromCenter(brace), m.FadeIn(gsym, { shift = m.UP }))
  scene:wait()
end
