-- IntroduceCar, and ShowSpeedometer built on it: a car drives from A to B
-- over 10 s while a time label counts the seconds. Hooks add mobjects
-- before the drive and animations during it.
--
-- Adapted from 3Blue1Brown's "The paradox of the derivative"
-- (_2017/eoc/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local G = require 'parts.graph-car'

local C = {}

C.CONFIG = { should_transition_to_graph = true, show_distance = true,
  point_A = m.DOWN + m.LEFT * 4, point_B = m.DOWN + m.RIGHT * 5 }

--- chapter2.py's IncrementNumber: `num_mob` counts up from `start_num` (0)
--- once a second over `run_time` (11) seconds.
function C.IncrementNumber(num_mob, opts)
  opts = opts or {}
  local start, run_time = opts.start_num or 0, opts.run_time or 11
  local steps = {}
  for n = start, start + math.floor(run_time) - 1 do
    local new = m.Tex(tostring(n)):move_to(num_mob, m.LEFT)
    steps[#steps + 1] = m.Transform(num_mob, new, { run_time = 1, rate_func = m.squish_rate_func(m.smooth, 0, 0.5) })
  end
  steps[#steps + 1] = { run_time = run_time }
  return m.Succession(unpack(steps))
end

--- The speedometer of ShowSpeedometer: an arc with ticks 0..70 and a
--- yellow needle, under the title "Speedometer" in the upper left.
function C.speedometer(opts)
  opts = opts or {}
  local num_ticks, tick_length = 8, 0.2
  local start_angle, end_angle = -math.pi / 6, 7 * math.pi / 6
  local speedometer = m.VGroup(m.Arc({ start_angle = start_angle, angle = end_angle - start_angle }))
  for index = 0, num_ticks - 1 do
    local angle = end_angle + (start_angle - end_angle) * index / (num_ticks - 1)
    local v = m.vec(math.cos(angle), math.sin(angle), 0)
    speedometer:add(m.Line(v * (1 - tick_length), v))
    local label = m.Tex(tostring(10 * index))
    label:set_height(tick_length)
    label:move_to(v * (1 + tick_length))
    speedometer:add(label)
  end
  local needle = m.Polygon(m.LEFT, m.UP, m.RIGHT, { stroke_width = 0, fill_opacity = 1, fill_color = m.YELLOW })
  needle:stretch_to_fit_width(0.1)
  needle:stretch_to_fit_height(0.8)
  needle:move_to(m.ORIGIN, m.DOWN)
  needle:rotate(end_angle - math.pi / 2, { about_point = m.ORIGIN })
  speedometer:add(needle)
  speedometer.needle = needle
  local title = m.TexText(opts.title or 'Speedometer'):to_corner(m.UL)
  local pivot = m.Dot(m.ORIGIN, { radius = 0.001, fill_opacity = 0 })
  speedometer:add(pivot)
  speedometer.pivot = pivot
  speedometer:next_to(title, m.DOWN)
  return speedometer, title
end

--- The needle sweeping up to 35 and back over the 10 s drive.
function C.speedometer_anim(speedometer, opts)
  opts = opts or {}
  return m.Rotating(speedometer.needle, -math.pi / 2, { about_point = speedometer.pivot:get_center(),
    run_time = opts.run_time or 10, rate_func = opts.rate_func or m.there_and_back })
end

--- IntroduceCar.construct with `cfg` over CONFIG; `cfg.introduce_added`
--- (scene, car) and `cfg.added_movement_anims` () are the hooks.
function C.play(scene, cfg)
  local c = {}
  for k, v in pairs(C.CONFIG) do c[k] = v end
  for k, v in pairs(cfg or {}) do c[k] = v end
  local point_A, point_B = c.point_A, c.point_B
  local A, B = m.Dot(point_A), m.Dot(point_B)
  local line = m.Line(point_A, point_B)
  m.VGroup(A, B, line):set_color(m.WHITE)
  A:add(m.Tex('A'):next_to(A, m.DOWN))
  B:add(m.Tex('B'):next_to(B, m.DOWN))

  local car = m.Car()
  car:move_to(point_A)
  local front_line = car:get_front_line()
  local time_label = m.TexText('Time (in seconds):', '0', { arg_separator = ' ' })
  time_label:shift(m.UP * 2)
  local distance_brace = m.Brace(line, m.UP)
  local distance = distance_brace:get_text('100m')

  scene:add(A, B, line, car, time_label)
  scene:play(m.Create(front_line))
  scene:play(m.FadeOut(front_line))
  if c.introduce_added then c.introduce_added(scene, car) end
  local anims = { m.MoveCar(car, point_B, { run_time = 10 }), C.IncrementNumber(time_label[2], { run_time = 11 }) }
  for _, a in ipairs(c.added_movement_anims and c.added_movement_anims() or {}) do anims[#anims + 1] = a end
  scene:play(unpack(anims))
  front_line = car:get_front_line()
  scene:play(m.Create(front_line))
  scene:play(m.FadeOut(front_line))

  if c.show_distance then
    scene:play(m.GrowFromCenter(distance_brace), m.Write(distance))
    scene:wait()
  end

  if c.should_transition_to_graph then
    scene:play(car:animate():move_to(point_A), m.FadeOut(time_label), m.FadeOut(distance_brace),
      m.FadeOut(distance))
    local g = G.new()
    local origin = g.axes:c2p(0, 0)
    local top = g.axes:c2p(0, 100)
    local new_point_B = point_A + m.RIGHT * (top[2] - origin[2])
    local group = m.VGroup(car, A, B, line)
    group:generate_target()
    local target = group.target
    target[3]:shift(new_point_B - point_B)
    target[4]:put_start_and_end_on(point_A, new_point_B)
    target:rotate(math.pi / 2, { about_point = point_A })
    target:shift(origin - point_A)
    scene:play(m.MoveToTarget(group, { path_arc = math.pi / 2 }))
    scene:wait()
  end
  return car
end

return C
