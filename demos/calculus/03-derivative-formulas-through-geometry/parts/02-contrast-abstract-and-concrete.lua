-- ContrastAbstractAndConcrete: abstract functions on the left, what they
-- model on the right: a moving car, an oscillating spring and a growing
-- population.
--
-- Adapted from 3Blue1Brown's "Derivative formulas through geometry"
-- (_2017/eoc/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local X_RADIUS = m.FRAME_WIDTH / 2

local function get_car_anim(alignment_mob)
  local car = m.Car()
  local point = m.RIGHT * 2 + m.UP * alignment_mob:get_bottom()[2]
  car:move_to(point)
  return car, m.MoveCar(car, point + m.RIGHT * 5, { run_time = 5 })
end

local function get_spring_anim(alignment_mob)
  local springs = {}
  for k, denom in ipairs({ 12.0, 4.0 }) do
    local spring = m.ParametricCurve(function(t)
      return m.vec(t / denom, math.sin(t), math.cos(t))
    end, { t_range = { 0, 12 * math.pi }, samples = 720, color = m.GREY })
    spring:scale(0.5)
    spring:rotate(math.pi / 6, { axis = m.UP })
    spring:next_to(m.ORIGIN, m.RIGHT)
    spring:shift(m.UP * alignment_mob:get_center()[2] + m.RIGHT * m.SMALL_BUFF - spring:get_start())
    local weight = m.Square({ side_length = 0.5, stroke_width = 0, fill_color = m.GREY_B, fill_opacity = 1 })
    weight:move_to(spring:get_end())
    springs[k] = m.VGroup(spring, weight)
  end
  return springs[1], m.Transform(springs[1], springs[2], {
    rate_func = function(t) return 1 + math.sin(6 * math.pi * t) end, run_time = 5 })
end

--- 200 pi creatures in a 20 x 10 jumble; the first two fade in, then each
--- generation (2^k of them) is born from pairs of earlier ones.
local function get_population_anim()
  local random = C.random(3)
  local colors = m.color_gradient({ m.BLUE_B, m.BLUE_E }, 12)
  local pis = m.VGroup()
  for x = 0, 19 do
    for y = 0, 9 do
      local pi = m.Randolph({ mode = 'happy', color = colors[math.floor(random() * 12) + 1] })
      pi:shift(m.RIGHT * (4 * x + 2 * random()) + m.UP * (4 * y + 2 * random()))
      pis:add(pi)
    end
  end
  pis:set_height(3)
  pis:center()
  pis:to_edge(m.DOWN, m.SMALL_BUFF)
  pis:shift(m.RIGHT * X_RADIUS / 2)
  local n = pis:len()
  local steps = {}
  local first = m.VGroup(pis[1], pis[2])
  steps[1] = function(scene) scene:play(m.FadeIn(first)) end
  local exp = 1
  while 2 ^ exp < n do
    local low, high = 2 ^ exp, math.min(2 ^ (exp + 1), n)
    local parents, children = m.VGroup(), m.VGroup()
    for index = low, high - 1 do
      local mom = math.floor(random() * index) + 1
      local dad = math.floor(random() * index) + 1
      local pair = m.VGroup(pis[mom], pis[dad]):copy()
      pair:set_fill(nil, 0)
      parents:add(pair)
      children:add(m.VGroup(pis[index + 1], pis[index + 1]:copy()))
    end
    steps[#steps + 1] = function(scene)
      scene:play(m.Transform(parents, children, { lag_ratio = 0.5, run_time = 2, rate_func = m.linear }))
    end
    exp = exp + 1
  end
  return pis, steps
end

return function(scene)
  scene:section('Abstract functions and applications', { source = 42 })
  scene:clear()
  local v_line = m.Line(m.UP, m.DOWN):scale(m.FRAME_HEIGHT / 2)
  local l_title = m.TexText('Abstract functions'):shift(m.LEFT * X_RADIUS / 2):to_edge(m.UP)
  local r_title = m.TexText('Applications'):shift(m.RIGHT * X_RADIUS / 2):to_edge(m.UP)
  local h_line = m.Line(m.LEFT, m.RIGHT):scale(X_RADIUS)
  h_line:shift(m.UP * (r_title:get_bottom()[2] - m.MED_SMALL_BUFF))
  local functions = m.VGroup(
    m.Tex('f(x) = 2x^2 - x^3'), m.Tex('f(x) = \\sin(x)'), m.Tex('f(x) = e^x'), m.Tex('\\vdots'))
  functions:arrange(m.DOWN, m.LARGE_BUFF, { aligned_edge = m.LEFT })
  functions:shift(m.LEFT * X_RADIUS / 2)
  functions[4]:shift(m.RIGHT * m.MED_LARGE_BUFF)

  scene:add(l_title, r_title)
  scene:play(m.Create(h_line), m.Create(v_line))
  scene:play(m.Write(functions))
  scene:wait()

  local car, car_anim = get_car_anim(functions[1])
  scene:play(m.FadeIn(car))
  scene:play(car_anim)
  scene:play(m.FadeOut(car))

  scene:section('Oscillation', { source = 50 })
  local spring, spring_anim = get_spring_anim(functions[2])
  scene:play(m.FadeIn(spring))
  scene:play(spring_anim)
  scene:play(m.FadeOut(spring))

  scene:section('Population growth', { source = 57 })
  local pis, steps = get_population_anim()
  for _, step in ipairs(steps) do step(scene) end
  scene:play(m.FadeOut(pis))
end
