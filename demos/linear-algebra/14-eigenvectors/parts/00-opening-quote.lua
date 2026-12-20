-- OpeningQuote: Serge Lang on what mathematics means.
--
-- Adapted from 3Blue1Brown's "Eigenvectors and eigenvalues" (_2016/eola/chapter10.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Opening quote', { source = 0 })
  scene:clear()
  -- One long line in the source, wrapped here into four.
  local lines = m.VGroup(
    C.text('“Last time, I asked: ‘What does', 'mathematics', 'mean to you?’,'),
    C.text('and some people answered: ‘The manipulation of numbers,'),
    C.text('the manipulation of structures.’ And if I had asked what'),
    C.text('music', 'means to you, would you have answered:'),
    C.text('‘The manipulation of notes?’ ”')
  ):arrange(m.DOWN, 0.2)
  lines[1][2]:set_color(m.BLUE)
  lines[4][1]:set_color(m.BLUE)
  lines:set_width(m.FRAME_WIDTH - 2)
  lines:to_edge(m.UP)
  local author = m.TexText('-Serge Lang', { color = m.YELLOW })
  author:next_to(lines, m.DOWN, 0.5)
  scene:play(m.Write(lines, { run_time = 10 }))
  scene:wait()
  scene:play(m.FadeIn(author))
  scene:wait(3)
end
