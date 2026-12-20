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
  local function now() return require('manim.shared').I.drawing and require('manim.shared').I.drawing.time or scene.time end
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
    ' \\cdot (\\alpha - \\beta ' .. C.col(FOX_COLOR, 'F') .. ')', { display = true })
  local eqs2 = m.Tex('{d' .. C.col(FOX_COLOR, 'F') .. ' \\over dt} = ' .. C.col(FOX_COLOR, 'F') ..
    ' \\cdot (\\delta ' .. C.col(RABBIT_COLOR, 'R') .. ' - \\gamma)', { display = true })
  local equations = m.VGroup(eqs, eqs2):arrange(m.DOWN, m.LARGE_BUFF)
  equations:add_background_rectangle({ opacity = 0.85, buff = 0.3 })
  equations:to_edge(m.DOWN, 0.6)
  scene:play(m.FadeIn(equations, { shift = m.UP }))
  scene:wait(4)

  -- Love and physics (the video's following beats).
  scene:section('Love and force', { source = 59 })
  scene:clear()
  local love = m.VGroup(C.get_love_equation(1), C.get_love_equation(2)):arrange(m.DOWN, m.LARGE_BUFF)
  love:scale(0.8)
  scene:play(m.FadeIn(love, { lag_ratio = 0.2 }))
  scene:wait(4)
  scene:section('Force and acceleration', { source = 65 })
  local newton = m.Tex('F', '=', 'm', '\\ddot{x}'):scale(2)
  newton[1]:set_color(m.YELLOW)
  newton[4]:set_color(m.RED)
  scene:play(love:animate():scale(0.6):to_edge(m.LEFT), m.Write(newton))
  local accel = m.TexText('acceleration'):set_color(m.RED):next_to(newton, m.DOWN, m.LARGE_BUFF)
  local arrow = m.Arrow(accel:get_top(), newton[4]:get_bottom(), { buff = 0.15 })
  scene:play(m.FadeIn(accel, { shift = m.UP }), m.GrowArrow(arrow))
  scene:wait(4)
end
