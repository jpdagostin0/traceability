-- Introduction: the series, the rules calculus is usually taught as, and
-- the goal of inventing calculus yourself. A TeacherStudentsScene: the pi
-- creatures are stand-ins (see manim/creatures.lua).
--
-- Adapted from 3Blue1Brown's "The essence of calculus" (_2017/eoc/chapter1.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Introduction', { source = 14 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  local teacher, students = staging:get_teacher(), staging:get_students()
  scene:add(staging:get_pi_creatures())

  -- show_series
  local series = m.VideoSeries()
  series:to_edge(m.UP)
  local this_video = series[1]
  this_video:set_color(m.YELLOW)
  this_video:save_state()
  this_video:set_fill(nil, 0)
  this_video:center()
  this_video:set_height(m.FRAME_HEIGHT)
  local words = m.TexText('Welcome to \\\\', 'Essence of calculus')
  words:set_color_by_tex('Essence of calculus', m.YELLOW)
  scene:play(m.FadeIn(series, { lag_ratio = 0.5, run_time = 2 }), m.Blink(teacher))
  staging:teacher_says(words, { target_mode = 'hooray' })
  scene:play(m.Restore(this_video, { run_time = 3 }))
  local waves = {}
  for i = 1, series:len() do
    local alpha = 0.7 * (i - 1) / (series:len() - 1)
    local video = series[i]
    waves[#waves + 1] = video:animate({ run_time = 3, rate_func = m.squish_rate_func(m.there_and_back, alpha, alpha + 0.3) })
      :shift(m.DOWN * (0.5 * video:get_height()))
  end
  scene:play(unpack(waves))
  local essence_words = words:get_part_by_tex('Essence'):copy()
  local bubble = staging.bubbles[teacher]
  staging.bubbles[teacher] = nil
  scene:play(m.FadeOut(bubble), essence_words:animate():next_to(series, m.DOWN))
  scene:wait(3)

  -- show_many_facts
  scene:section('Rules to memorize', { source = 36 })
  local rules = {
    m.Tex('\\frac{d(x^2)}{dx}', '=', '2', 'x'),
    m.Tex('d(', 'f', 'g', ')', '=', 'f', 'dg', '+', 'g', 'df'),
    m.Tex('F(x)', '=', '\\int_0^x', '\\frac{dF}{dg}(t)\\,', 'dt'),
    m.Tex('f(x)', '=', '\\sum_{n = 0}^\\infty', 'f^{(n)}(a)', '\\frac{(x-a)^n}{n!}'),
  }
  for _, rule in ipairs(rules) do
    for _, pair in ipairs({ { 'x', m.BLUE }, { 'f', m.BLUE }, { 'df', m.BLUE }, { 'g', m.YELLOW },
      { 'dg', m.YELLOW }, { 'f(x)', m.BLUE }, { 'f^{(n)}(a)', m.BLUE } }) do
      rule:set_color_by_tex(pair[1], pair[2], { substring = false })
    end
    rule:next_to(teacher:get_corner(m.UL), m.UP)
    if rule:get_left()[1] < -6.6 then rule:shift(m.RIGHT * (-6.6 - rule:get_left()[1])) end
  end
  staging:play_student_changes({ 'pondering', 'sassy', 'pondering' }, { look_at = teacher })
  scene:wait(2)
  scene:play(m.Write(rules[1]))
  scene:wait()
  local video_indices = { 3, 4, 8, 11 }
  for k = 1, #rules do
    local video = series[video_indices[k]]
    local nxt = rules[k + 1]
    local anims = { rules[k]:animate():replace(video) }
    if nxt then anims[#anims + 1] = m.FadeIn(nxt) end
    scene:play(unpack(anims))
    scene:wait()
  end
  staging:look_at(students[2])

  -- invent_calculus
  scene:section('Invent calculus', { source = 52 })
  local student = students[2]
  local calculus = essence_words
  local invent = m.TexText('Invent')
  local target_calculus = m.TexText('calculus')
  local invent_calculus = m.VGroup(invent, target_calculus):arrange(m.RIGHT, m.MED_SMALL_BUFF)
  invent_calculus:next_to(student, m.UP, 1.5 * m.LARGE_BUFF):shift(m.RIGHT)
  local arrow = m.Arrow(invent_calculus:get_bottom(), student:get_top(), { color = m.YELLOW })
  local fader = m.Rectangle({ width = m.FRAME_WIDTH, height = m.FRAME_HEIGHT, stroke_width = 0,
    fill_color = m.BLACK, fill_opacity = 0.5 })
  scene:play(m.FadeIn(fader))
  scene:add(student, calculus)
  scene:play(m.Write(invent), m.ReplacementTransform(calculus, target_calculus),
    student:animate():change('erm', target_calculus))
  scene:play(m.Create(arrow))
  scene:wait(2)
end
