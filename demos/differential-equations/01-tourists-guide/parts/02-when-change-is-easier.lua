-- WhenChangeIsEasier, RabbitFoxPopulations, RabbitFoxEquation (staging.py;
-- ShowTwoPopulations and PhaseSpaceOfPopulationModel in _2018/div_curl.py): change
-- is easier to describe than amounts: foxes and rabbits whose counts follow
-- the predator-prey equations, then the love equations and Newton's force.
-- WhenChangeIsEasier is empty in the source (an edited title card); the
-- animal drawings (SVGs) are coloured dots here.
--
-- Adapted from 3Blue1Brown's "Differential equations, a tourist's guide"
-- (_2019/diffyq/part1/ of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local FOX_COLOR, RABBIT_COLOR = '#DF7F20', '#C6D6EF'

-- preditor_prey_vector_field (div_curl.py).
local function field(p)
  local x, y = p[1], p[2]
  local vx, vy = 0.05 * (30 * x - x * y), 0.05 * (x * y - 30 * y)
  local c, s = math.cos(math.rad(1)), math.sin(math.rad(1))
  return m.vec(c * vx - s * vy, s * vx + c * vy, 0)
end

-- A deterministic scatter (the original uses random positions).
local function scatter(n, seed, color, shape)
  local g = m.VGroup()
  local a = seed
  for i = 1, n do
    a = (a * 16807) % 2147483647
    local x = (a / 2147483647 * 2 - 1) * (m.FRAME_WIDTH / 2 - 2)
    a = (a * 16807) % 2147483647
    local y = (a / 2147483647 * 2 - 1) * (m.FRAME_HEIGHT / 2 - 2) - 0.3
    local mob
    if shape == 'fox' then
      mob = m.Triangle({ fill_color = color, fill_opacity = 1, stroke_width = 0 }):set_height(0.35)
    else
      mob = m.Circle({ radius = 0.17, fill_color = color, fill_opacity = 1, stroke_width = 0 })
    end
    g:add(mob:move_to(m.vec(x, y, 0)))
  end
  return g
end

return function(scene)
  scene:section('When change is easier to describe', { source = 44 })
  C.reset(scene)
  local words = m.TexText('When change is easier to describe', 'than absolute amounts', { arg_separator = ' ' })
  words:arrange(m.DOWN):scale(1.2)
  scene:play(m.FadeIn(words, { shift = m.UP }))
  scene:wait(2)
  scene:play(m.FadeOut(words))

  -- ShowTwoPopulations: introduce_animals and evolve_system.
  scene:section('Foxes and rabbits', { source = 49 })
  local total = 80
  local foxes = scatter(total, 7, FOX_COLOR, 'fox')
  local rabbits = scatter(total, 11, RABBIT_COLOR, 'rabbit')
  local fox_ex = foxes[1]:copy():set_height(2.4)
  local rabbit_ex = rabbits[1]:copy():set_height(2.4)
  local examples = m.VGroup(fox_ex, rabbit_ex):arrange(m.LEFT, 2)
  local predator = m.TexText('Predator'):scale(1.5):next_to(fox_ex, m.UP)
  local prey = m.TexText('Prey'):scale(1.5):next_to(rabbit_ex, m.UP)
  scene:play(m.FadeInFromDown(fox_ex), m.Write(predator, { run_time = 1 }))
  scene:play(m.FadeInFromDown(rabbit_ex), m.Write(prey, { run_time = 1 }))

  -- The populations follow the phase point (rabbits, foxes) = (20, 40).
  local path = m.flow_trajectory(field, m.vec(20, 40, 0), 12, 360)
  local t0 = scene.time + 1
  local function pop_at(t)
    local s = math.max(0, math.min(1, (t - t0) / 12)) * 360
    local k = math.floor(s)
    if k >= 360 then k = 359 end
    local f = s - k
    local i = 3 * k
    return path[i + 1] + (path[i + 4] - path[i + 1]) * f, path[i + 2] + (path[i + 5] - path[i + 2]) * f
  end
  local function now() return m.frame_time(scene.time) end
  local function animals(group, index)
    return m.always_redraw(function()
      local counts = { pop_at(now()) }
      local n = counts[index]
      local g = m.VGroup()
      for i = 1, total do
        local o = math.max(0, math.min(1, n - (i - 1)))
        if o > 0 then g:add(group[i]:copy():set_opacity(o)) end
      end
      return g
    end)
  end
  local labels = m.VGroup(m.Tex('\\#\\text{ Foxes: }'), m.Tex('\\#\\text{ Rabbits: }')):arrange(m.RIGHT, 2):to_edge(m.UP)
  local counts = m.always_redraw(function()
    local r, f = pop_at(now())
    local g = m.VGroup()
    for i, v in ipairs({ f, r }) do
      g:add(m.Integer(math.floor(v + 0.5)):set_color(m.interpolate_color(m.BLUE, m.RED,
        math.max(0, math.min(1, (v - 20) / 30)))):next_to(labels[i], m.RIGHT))
    end
    return g
  end)
  scene:play(m.FadeOut(predator), m.FadeOut(prey), m.FadeOut(examples), { run_time = 1 })
  scene:add(animals(foxes, 2), animals(rabbits, 1))
  scene:play(m.FadeIn(labels), m.FadeIn(counts))
  scene:wait(3)

  -- RabbitFoxEquation: the Lotka-Volterra equations.
  local eqs = m.Tex('{d' .. C.col(RABBIT_COLOR, 'R') .. ' \\over dt} = ' .. C.col(RABBIT_COLOR, 'R') ..
    ' \\cdot (\\alpha - \\beta ' .. C.col(FOX_COLOR, 'F') .. ')')
  local eqs2 = m.Tex('{d' .. C.col(FOX_COLOR, 'F') .. ' \\over dt} = ' .. C.col(FOX_COLOR, 'F') ..
    ' \\cdot (\\delta ' .. C.col(RABBIT_COLOR, 'R') .. ' - \\gamma)')
  local equations = m.VGroup(eqs, eqs2):arrange(m.DOWN, m.LARGE_BUFF)
  equations:add_background_rectangle({ opacity = 0.85, buff = 0.3 })
  equations:to_edge(m.DOWN, 0.6)
  scene:play(m.FadeIn(equations, { shift = m.UP }))
  scene:wait(4)

  -- Love and physics (the video's following beats). The video previews
  -- LoveExample (part 26) here: you and a green creature over two love
  -- number lines, the rule for the second love written out.
  scene:section('Love and force', { source = 59 })
  scene:clear()
  local you = m.Randolph({ color = m.BLUE_C })
  you:shift(m.FRAME_WIDTH * m.LEFT / 4):to_edge(m.DOWN)
  local tau = m.Randolph({ color = m.GREEN }):flip()
  tau:shift(m.FRAME_WIDTH * m.RIGHT / 4):to_edge(m.DOWN)
  you:look_at(tau)
  tau:look_at(you)
  local love_eyes = m.VGroup()
  for k = 1, 2 do
    love_eyes:add(C.heart(m.RED):set_height(0.3):move_to(you[3][k]):shift(m.UP * 0.12))
  end
  local love1, love2 = m.ValueTracker(6), m.ValueTracker(4.76)
  local rows = m.VGroup()
  local function love_row(index, tracker, color, x)
    local label = C.get_heart_var(index):move_to(x * m.RIGHT):to_edge(m.UP)
    local eq = m.Tex('='):next_to(label, m.RIGHT, m.SMALL_BUFF):shift(m.SMALL_BUFF * m.UP)
    local d = m.always_redraw(function()
      -- No "-0.00" as the value passes zero.
      local v = tracker:get_value()
      if math.abs(v) < 0.005 then v = 0 end
      return m.DecimalNumber(v, { include_sign = true }):next_to(eq, m.RIGHT, m.SMALL_BUFF)
    end)
    local nl = m.NumberLine({ x_range = { -8, 8, 2 }, length = 4, include_tip = false, stroke_width = 1 })
    nl:next_to(label, m.DOWN):shift(m.RIGHT * 0.6)
    for k = -6, 6, 2 do
      nl:add(m.Tex(tostring(k)):scale(0.4):next_to(nl:n2p(k), m.DOWN, m.SMALL_BUFF))
    end
    local dot = m.always_redraw(function() return m.Dot(nl:n2p(tracker:get_value()), { color = color }) end)
    rows:add(label, eq, d, nl, dot)
  end
  love_row(1, love1, m.BLUE_C, -3)
  love_row(2, love2, m.GREEN, 3)
  local eq1 = C.get_love_equation(1):scale(0.5):to_corner(m.UL)
  local eq2 = C.get_love_equation(2):shift(0.5 * m.UP)
  local love = m.VGroup(you, tau, love_eyes, rows, eq1, eq2)
  scene:play(m.FadeIn(love))
  -- The state point turns clockwise (love1, love2) -> rotated, as in part 26.
  local x0, y0 = 6, 4.76
  local function at(a, k)
    local ang = -1.2 * a
    return k == 1 and (x0 * math.cos(ang) - y0 * math.sin(ang)) or (x0 * math.sin(ang) + y0 * math.cos(ang))
  end
  scene:play(m.UpdateFromAlphaFunc(love1, function(t, a) t:set_value(at(a, 1)) end),
    m.UpdateFromAlphaFunc(love2, function(t, a) t:set_value(at(a, 2)) end), { run_time = 4, rate_func = m.linear })
  scene:section('Force and acceleration', { source = 65 })
  local newton = m.Tex('F', '=', 'm', '\\ddot{x}'):scale(2)
  newton[1]:set_color(m.YELLOW)
  newton[4]:set_color(m.RED)
  scene:play(m.FadeOut(love), m.Write(newton))
  local accel = m.TexText('acceleration'):set_color(m.RED):next_to(newton, m.DOWN, m.LARGE_BUFF)
  local arrow = m.Arrow(accel:get_top(), newton[4]:get_bottom(), { buff = 0.15 })
  scene:play(m.FadeIn(accel, { shift = m.UP }), m.GrowArrow(arrow))
  scene:wait(4)
end
