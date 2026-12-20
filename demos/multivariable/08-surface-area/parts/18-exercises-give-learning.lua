-- ExercisesGiveLearning and NobodyLikesHomework: exercises, not lectures,
-- light the bulb, so the proof comes as guided exercises; the students
-- groan.
--
-- Adapted from 3Blue1Brown's "But why is a sphere's surface area four times
-- its shadow?" (_2018/sphere_area.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local DEG = m.DEGREES

--- A light bulb stand-in (manim's Lightbulb is an SVG).
local function lightbulb()
  local glass = m.Circle({ radius = 0.35, stroke_color = m.YELLOW, stroke_width = 3, fill_color = m.YELLOW, fill_opacity = 0.3 })
  local base = m.Rectangle({ width = 0.3, height = 0.25, stroke_color = m.GREY_B, stroke_width = 3 })
  base:next_to(glass, m.DOWN, 0)
  return m.VGroup(glass, base)
end

--- The 3Blue1Brown logo stand-in: a blue iris with a brown pupil.
local function logo()
  local iris = m.Circle({ radius = 0.5, stroke_width = 0, fill_color = m.BLUE_E, fill_opacity = 1 })
  local pupil = m.Circle({ radius = 0.22, stroke_width = 0, fill_color = m.GREY_BROWN, fill_opacity = 1 })
  pupil:shift(0.12 * m.UR)
  return m.VGroup(iris, pupil)
end

return function(scene)
  scene:section('Exercises, not lectures', { source = 702 })
  scene:clear()
  C.flat_camera(scene, { zoom = 1 / 0.7 })
  local bulb = lightbulb()
  local arrow1 = m.Arrow(m.ORIGIN, m.RIGHT, { buff = 0 })
  local lectures = m.TexText('Lectures')
  local exercises = m.TexText('Exercises')
  bulb:next_to(arrow1, m.RIGHT)
  for _, word in ipairs({ lectures, exercises }) do word:next_to(arrow1, m.LEFT) end
  local cross = C.Cross(lectures)

  scene:add(lectures)
  scene:play(m.GrowArrow(arrow1))
  scene:play(m.DrawBorderThenFill(bulb))
  scene:play(m.Create(cross))
  scene:play(m.VGroup(lectures, cross):animate():shift(m.DOWN), m.FadeIn(exercises, { shift = 0.5 * m.UP }))
  scene:wait()

  -- Show self
  local arrow2 = arrow1:copy()
  arrow2:next_to(lectures, m.LEFT)
  local me = logo()
  me:set_height(1)
  me:next_to(arrow2, m.LEFT)
  scene:move_camera({ phi = 0, theta = -90 * DEG, zoom = 1 / 0.7, focus = 1.5 * m.LEFT,
    added_anims = { m.Write(me, { run_time = 1.5 }) }, run_time = 1.5 })
  scene:play(m.GrowArrow(arrow2), m.FadeOut(cross))
  scene:wait()
  local pair = m.VGroup(me, arrow2)
  local target = pair:copy():next_to(exercises, m.LEFT)
  scene:play(m.Transform(pair, target))
  scene:wait(2)

  scene:section('Nobody likes homework', { source = 717 })
  scene:clear()
  C.flat_camera(scene)
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  scene:play(staging:get_teacher():animate():change_mode('guilty'))
  staging:play_student_changes({ 'angry', 'pleading', 'angry' })
  scene:wait()
  scene:play(staging:get_teacher():animate():change_mode('tease'))
  staging:play_student_changes({ 'tired', 'tired', 'tired' })
  staging:look_at(8 * m.RIGHT + 4 * m.DOWN)
  scene:wait(2)
end
