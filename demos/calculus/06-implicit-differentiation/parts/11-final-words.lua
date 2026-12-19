-- FinalWords: a peek into multivariable calculus, f(x, y) = sin(x) y^2;
-- next in the series, limits.
--
-- Adapted from 3Blue1Brown's "Implicit differentiation, what's going on
-- here?" (_2017/eoc/chapter6.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('A peek into multivariable calculus', { source = 872.6 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging.creatures)
  local teacher = staging:get_teacher()
  local first = m.TexText('This is a peek into')
  local mvc = m.TexText('Multivariable', ' calculus')
  mvc[1]:set_color(m.YELLOW)
  local words = m.VGroup(first, mvc):arrange(m.DOWN, m.SMALL_BUFF)
  local formula = m.Tex('f(x, y) = \\sin(x)y^2')
  formula:next_to(teacher:get_corner(m.UL), m.UP)

  local bubble = staging:teacher_says(words)
  staging:play_student_changes({ 'erm', 'hooray', 'sassy' })
  staging.bubbles = {}
  teacher:change_mode('raise_right_hand')
  scene:play(m.FadeOut(bubble.shape), m.FadeOut(first), mvc:animate():to_corner(m.UL),
    teacher:animate():look_at(formula), m.Write(formula, { run_time = 2 }))
  staging:play_student_changes({ 'pondering', 'confused', 'thinking' }, { look_at = formula })
  scene:wait(3)

  -- Show series
  scene:section('Next up: limits', { source = 894.5 })
  local series = m.VideoSeries()
  series:to_edge(m.UP)
  local video = series[6]
  local lim = m.Tex('\\lim_{h \\to 0} \\frac{f(x+h)-f(x)}{h}')
  teacher:change_mode('plain')
  scene:play(m.FadeOut(mvc), m.FadeOut(formula), m.FadeIn(series, { run_time = 2, lag_ratio = 0.5 }))
  scene:play(video:animate():set_color(m.YELLOW):shift(m.DOWN * (video:get_height() / 2)))
  lim:next_to(video, m.DOWN)
  scene:play(m.Write(lim))
  for _, c in ipairs(staging:get_students()) do c:change_mode('pondering') end
  staging:look_at(lim)
  scene:wait(3)
end
