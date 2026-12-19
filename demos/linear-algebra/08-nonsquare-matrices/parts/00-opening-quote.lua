-- OpeningQuote: the quiz that asked for the determinant of a 2x3 matrix.
--
-- Adapted from 3Blue1Brown's "Nonsquare matrices as transformations between
-- dimensions" (_2016/eola/footnote2.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Opening quote', { source = 0 })
  scene:clear()
  C.flat(scene)
  local words = m.TexText('“On this quiz, I asked you to find the determinant of a ', '2x3 matrix.',
    ' \\\\ Some of you, to my great amusement, actually tried to do this.”')
  words:set_width(m.FRAME_WIDTH - 2)
  words:to_edge(m.UP)
  words[2]:set_color(m.GREEN)
  local author = m.TexText('-(Via mathprofessorquotes.com, no name listed)', { color = m.YELLOW })
  author:scale(0.7)
  author:next_to(words, m.DOWN, 0.5)

  scene:play(m.FadeIn(words))
  scene:wait(2)
  scene:play(m.Write(author, { run_time = 3 }))
  scene:wait()
end
