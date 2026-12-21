-- HowDoesThisHelp: a student objects that one hard question became
-- another; the teacher concedes. The video adds a screen in the upper left
-- replaying the trip (only the speedometer to go on), then the area under
-- v(t); and ends on the antiderivative cycle (Antiderivative's still, with
-- Mortimer). Those are rebuilt here as stills.
--
-- Adapted from 3Blue1Brown's "Integration and the fundamental theorem of
-- calculus" (_2017/eoc/chapter8.py of github.com/3b1b/videos). CC BY-NC-SA
-- 4.0, see demos/LICENSE.
local m = require 'manim'
local V = require 'parts.velocity'
local A = require 'parts.antiderivative'

--- `content` (built on the whole frame) in a framed screen, upper left.
local function screen(content)
  local rect = m.ScreenRectangle({ height = 2.6 })
  rect:to_corner(m.UL, m.SMALL_BUFF)
  content:scale(rect:get_height() / m.FRAME_HEIGHT)
  content:move_to(rect)
  return m.VGroup(m.BackgroundRectangle(rect, { fill_opacity = 1 }), content, rect)
end

local function trip()
  local title = m.TexText('Your view'):to_corner(m.UL)
  local speedometer = m.Speedometer():next_to(title, m.DOWN)
  local time_label = m.TexText('Time (in seconds):', '0', { arg_separator = ' ' }):shift(m.UP * 2)
  local car = m.Car()
  car:move_to(V.car_spot(car, m.LEFT * 4 + m.DOWN))
  return m.VGroup(title, speedometer, time_label, car)
end

local function area_under_v()
  local axes = V.axes()
  local graph, label = V.get_v_graph_and_label(axes)
  local rects = axes:get_riemann_rectangles(graph, { x_min = 0, x_max = 8, dx = 0.08, stroke_width = 0,
    fill_opacity = 0.8 })
  return m.VGroup(axes, rects, graph, label)
end

return function(scene)
  scene:section('How does this help?', { source = 510 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  staging:student_says('How does this help?!', { target_mode = 'angry', run_time = 1 })
  staging:play_student_changes({ 'confused', 'angry', 'confused' })
  local inset = screen(trip())
  scene:play(m.FadeIn(inset, { run_time = 0.5 }))
  scene:wait(5.5)
  local inset2 = screen(area_under_v())
  scene:play(m.FadeOut(inset, { run_time = 0.5 }), m.FadeIn(inset2, { run_time = 0.5 }))
  scene:wait(3)
  staging:teacher_says("You're right.", { target_mode = 'shruggie', run_time = 1 })
  staging:play_student_changes({ 'sassy', 'sassy', 'sassy' })
  scene:wait(9)

  -- The video's closing still: the derivative/antiderivative cycle.
  local functions = A.get_functions('???', 't(8-t)')
  local arcs = A.get_arcs(functions)
  local labels = A.get_arc_labels(arcs)
  local cycle = m.VGroup(functions, arcs, labels)
  local morty = A.pi_creature()
  local anims = { m.FadeOut(m.VGroup(staging:get_pi_creatures(), inset2)), m.FadeIn(cycle), m.FadeIn(morty) }
  for _, bubble in pairs(staging.bubbles) do anims[#anims + 1] = m.FadeOut(bubble) end
  staging.bubbles = {}
  anims[#anims + 1] = { run_time = 0.5 }
  scene:play(unpack(anims))
  scene:wait(3)
end
