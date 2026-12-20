-- OpeningQuote: Lisa and Professor Frink on the third dimension.
--
-- Adapted from 3Blue1Brown's "Three-dimensional linear transformations"
-- (_2016/eola/footnote.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local S = require 'parts.space'

return function(scene)
  scene:section('Opening quote', { source = 0 })
  S.flat_camera(scene)
  local words = m.TexText(
    'Lisa:',
    "Well, where's my dad?\\\\ \\\\",
    'Frink:',
    'Well, it should be obvious to even the most \\\\ dimwitted individual who holds an advanced degree \\\\ in hyperbolic topology that Homer Simpson has stumbled \\\\ into...(dramatic pause)...',
    'the third dimension.',
    { arg_separator = ' ' })
  words:set_width(m.FRAME_WIDTH - 2)
  words:to_edge(m.UP)
  words[1]:set_color(m.YELLOW)
  words[3]:set_color(m.YELLOW)
  local three_d = words[5]
  three_d:set_color(m.BLUE)
  scene:play(m.FadeIn(m.VGroup(words[1], words[2], words[3], words[4])))
  scene:play(m.Write(three_d))
  scene:wait(2)
end
