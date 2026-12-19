-- CompareTwoTimes (and CompareTwoVerySimilarTimes): the car at two moments,
-- one above the other, and velocity as change in distance over change in
-- time between them.
--
-- Adapted from 3Blue1Brown's "The paradox of the derivative"
-- (_2017/eoc/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local G = require 'parts.graph-car'

local T = {}

T.CONFIG = { start_distance = 30, start_time = 4, end_distance = 50, end_time = 5, fade_at_the_end = true }

local function str(x) return (string.format('%g', x)) end

--- The road with the car `distance` metres along it at `time` seconds.
function T.get_car_state(distance, time)
  local line = m.Line(m.LEFT * 3, m.RIGHT * 3)
  local dots = { m.Dot(line:get_start()), m.Dot(line:get_end()) }
  line:add(dots[1], dots[2])
  local car = m.Car()
  car:move_to(line:get_start())
  car:shift(m.RIGHT * (distance / 10))
  local front_line = car:get_front_line()
  local brace = m.Brace(m.VGroup(dots[1], front_line), m.DOWN)
  local distance_label = m.TexText(str(distance), 'meters', { arg_separator = ' ' })
  distance_label:next_to(brace, m.DOWN, m.SMALL_BUFF)
  distance_label[1]:set_color(G.DISTANCE_COLOR)
  brace:add(distance_label)
  local time_label = m.TexText('Time:', str(time), 'seconds', { arg_separator = ' ' })
  time_label[2]:set_color(G.TIME_COLOR)
  time_label:next_to(m.VGroup(line, car), m.UP, nil, m.LEFT)
  return m.VGroup(line, car, front_line, brace, time_label)
end

--- A state table with CONFIG and `opts` over it.
function T.new(opts)
  local t = {}
  for k, v in pairs(T.CONFIG) do t[k] = v end
  for k, v in pairs(opts or {}) do t[k] = v end
  return t
end

function T.introduce_states(scene, t)
  local state1 = T.get_car_state(t.start_distance, t.start_time)
  local state2 = T.get_car_state(t.end_distance, t.end_time)
  state1:to_corner(m.UL)
  state2:to_corner(m.DL)
  local dividers = m.VGroup(m.Line(m.LEFT * (m.FRAME_WIDTH / 2), m.RIGHT),
    m.Line(m.RIGHT + m.UP * 4, m.RIGHT + m.DOWN * 4))
  dividers:set_color(m.GREY)
  scene:add(dividers, state1)
  scene:wait()
  local copied_state = state1:copy()
  scene:play(copied_state:animate():move_to(state2))
  scene:play(m.Transform(copied_state, state2))
  scene:wait(2)
  t.keeper, t.dividers, t.copied_state = state1, dividers, copied_state
end

function T.show_equation(scene, t)
  local velocity = m.TexText('Velocity')
  local change_over_change = m.Tex('\\frac{\\text{Change in distance}}{\\text{Change in time}}')
  local formula = m.Tex('{(', str(t.end_distance), '-', str(t.start_distance), ')\\text{ meters}',
    '\\over', '(', str(t.end_time), '-', str(t.start_time), ')\\text{ seconds}}')
  for _, i in ipairs({ 2, 4 }) do formula[i]:set_color(G.DISTANCE_COLOR) end
  for _, i in ipairs({ 8, 10 }) do formula[i]:set_color(G.TIME_COLOR) end
  local group = m.VGroup(velocity, m.Tex('\\Downarrow'), change_over_change, m.Tex('\\Downarrow'), formula)
  group:arrange(m.DOWN)
  group:to_corner(m.UR)
  scene:play(m.FadeIn(group, { lag_ratio = 0.5, run_time = 3 }))
  scene:wait(3)
  t.formula, t.equation = formula, group
end

function T.fade_all_but_one_moment(scene, t)
  local everything = m.VGroup(t.dividers, t.keeper, t.copied_state, t.equation)
  local keeper = t.keeper:copy()
  scene:play(everything:animate():fade(0.5))
  scene:add(keeper)
  scene:wait()
end

--- CompareTwoTimes.construct.
function T.play(scene, t)
  T.introduce_states(scene, t)
  T.show_equation(scene, t)
  if t.fade_at_the_end then T.fade_all_but_one_moment(scene, t) end
end

return T
