-- GoalOfRediscovery: the goal is to rediscover the trick; a quick recap.
--
-- Adapted from 3Blue1Brown's "A quick trick for computing eigenvalues"
-- (_2021/quick_eigen.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'The goal is rediscovery', 17)
  local staging = m.TeacherStudents(scene)
  local teacher = staging.teacher
  scene:add(staging:get_pi_creatures())
  C.play(scene,
    m.PiCreatureSays(teacher, m.TexText('The goal is\\\\ rediscovery')),
    C.change_students(staging, { 'happy', 'tease', 'hooray' }),
    { run_time = 1.5 })
  scene:wait()

  local recap_words = m.Text('Quick recap')
  recap_words:move_to(staging:get_screen(), m.UP)
  -- The video shows the recap's first frame in a small screen below the words.
  local screen = m.Screen({ height = 3.3, color = m.BLUE_B, buff = 0, content = function()
    local g = m.VGroup()
    for k = -7, 7 do
      g:add(m.Line(m.vec(k * 0.5, -1.98, 0), m.vec(k * 0.5, 1.98, 0), { color = k == 0 and m.WHITE or m.BLUE_D, stroke_width = 1 }))
    end
    for y = -3, 3 do
      g:add(m.Line(m.vec(-3.54, y * 0.5, 0), m.vec(3.54, y * 0.5, 0), { color = y == 0 and m.WHITE or m.BLUE_D, stroke_width = 1 }))
    end
    g:add(m.Arrow(m.ORIGIN, m.vec(-0.5, 0.5, 0), { color = m.YELLOW, buff = 0, stroke_width = 3, tip_length = 0.12 }))
    g:add(m.Arrow(m.ORIGIN, m.vec(0.5, 0, 0), { color = m.GREEN, buff = 0, stroke_width = 3, tip_length = 0.12 }))
    g:add(m.Arrow(m.ORIGIN, m.vec(0, 0.5, 0), { color = m.RED, buff = 0, stroke_width = 3, tip_length = 0.12 }))
    local mat = m.IntegerMatrix({ { 3, 1 }, { 0, 2 } }):scale(0.45)
    mat:set_column_colors(m.GREEN, m.RED)
    mat:move_to(m.vec(2, 1.4, 0))
    g:add(mat)
    return g
  end })
  screen:next_to(recap_words, m.DOWN, m.SMALL_BUFF)
  C.play(scene,
    m.FadeIn(screen),
    m.RemovePiCreatureBubble(teacher, { target_mode = 'raise_right_hand', look_at = recap_words }),
    C.change_students(staging, { 'pondering', 'hesitant', 'pondering' }, recap_words),
    m.GrowFromPoint(recap_words, teacher:get_corner(m.UL)))
  scene:wait(1.5)
end
