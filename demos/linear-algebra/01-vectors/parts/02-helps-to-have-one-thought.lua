-- HelpsToHaveOneThought: "Think of some vector..." and the arrow-or-list
-- question it raises. Pi creatures are stand-ins (see manim/creatures.lua).
--
-- Adapted from 3Blue1Brown's "Vectors" (_2016/eola/chapter1.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('One thought for "vector"', { source = 118 })
  scene:clear()
  local morty = m.Mortimer()
  morty:to_corner(m.DR)
  morty:look(m.DL)

  local randys = m.VGroup()
  for _, color in ipairs({ m.BLUE_D, m.BLUE_C, m.BLUE_E }) do
    randys:add(m.Randolph({ color = color }):scale(0.8))
  end
  randys:arrange(m.RIGHT)
  randys:to_corner(m.DL)
  local randy = randys[2]

  local words = m.TexText('Think of some vector...')
  local speech_bubble = morty:get_bubble(words)
  local arrow = m.Vector({ 2, 1 }, { color = m.YELLOW }):scale(0.7)
  local or_word = m.TexText('or')
  local array = m.Matrix({ '2', '1' }):scale(0.5)
  local q_mark = m.TexText('?')
  local thought = m.VGroup(arrow, or_word, array, q_mark)
  thought:arrange(m.RIGHT, 0.2)
  local thought_bubble = randy:get_bubble(thought, { kind = 'thought', fill_opacity = 1 })

  scene:add(morty, randys)
  morty:change_mode('speaking')
  scene:play(m.ShowCreation(speech_bubble.shape), m.Write(words), m.Blink(morty))
  scene:wait(2)
  randy:change_mode('pondering')
  scene:play(m.FadeOut(speech_bubble), m.ShowCreation(thought_bubble.shape), m.Write(thought))
  scene:wait(2)
end
