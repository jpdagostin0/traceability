-- CramerOpeningQuote: Picasso on computers.
--
-- Adapted from 3Blue1Brown's "Cramer's rule, explained geometrically"
-- (_2018/cramer.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Opening quote', { source = 0 })
  scene:clear()
  m.play_opening_quote(scene, {
    quote = { 'Computers are useless. They \\\\ can only give you answers.' },
    author = 'Pablo Picasso',
  })
end
