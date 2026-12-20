-- SeekIdealized (_2019/diffyq/part3/wordy_scenes.py): "Seek realistic
-- problems" gives way to "Seek idealized problems"; idealized problems lead
-- to general solutions, and back down to realistic models.
--
-- Adapted from 3Blue1Brown's "Solving the heat equation | DE3"
-- (github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local H = require 'parts.heat'

return function(scene)
  H.begin(scene, 'Seek idealized problems', 812)
  -- The phrases as rows of words: "Seek", the coloured word, "problems".
  local function phrase(word, color)
    local g = m.VGroup(m.TexText('Seek'), m.TexText(word, { color = color }), m.TexText('problems'))
    g:arrange(m.RIGHT, 0.25)
    g:scale(1.6)
    g:center()
    return g
  end
  local realistic = phrase('realistic', m.GREEN)
  local idealized = phrase('idealized', m.YELLOW)
  local general = m.TexText('general', { color = m.BLUE }):scale(1.6)

  local arrow = m.Vector(m.DOWN, { stroke_width = 6 })
  local solutions = m.TexText('solutions'):scale(1.6)
  local models = m.TexText('models'):scale(1.6)

  scene:add(realistic)
  scene:wait()
  -- words[0] drops to the bottom, faded; "idealized" takes its place.
  local real_word = realistic[2]
  local real_home = real_word:get_center()
  scene:play(real_word:animate():to_edge(m.DOWN):set_opacity(0.5),
    m.Transform(realistic[1], idealized[1]), m.Transform(realistic[3], idealized[3]),
    m.FadeIn(idealized[2], { shift = m.UP }))
  scene:wait()
  -- Idealized problems over an arrow down to general solutions.
  local frame_words = m.VGroup(realistic[1], idealized[2], realistic[3])
  general:move_to(m.vec(-0.6, -0.6, 0))
  arrow:next_to(general, m.UP)
  solutions:next_to(general, m.RIGHT, 0.35)
  local up_target = frame_words:copy()
  up_target:next_to(arrow, m.UP)
  scene:play(m.Transform(frame_words, up_target), m.Create(arrow), m.FadeIn(solutions, { shift = m.LEFT }),
    m.FadeIn(general))
  scene:wait()
  -- And realistic models below.
  local low_arrow = arrow:copy()
  low_arrow:next_to(general, m.DOWN)
  local real_target = real_word:copy():set_opacity(1)
  real_target:next_to(low_arrow, m.DOWN)
  real_target:shift(m.LEFT * 0.8)
  models:next_to(real_target, m.RIGHT, 0.35)
  scene:play(m.Transform(real_word, real_target), m.Create(low_arrow), m.FadeIn(models, { shift = m.LEFT }))
  scene:wait(3)
end
