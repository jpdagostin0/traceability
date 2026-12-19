-- Chapter6OpeningQuote: Errett Bishop on knowing what a statement means.
--
-- Adapted from 3Blue1Brown's "Implicit differentiation, what's going on
-- here?" (_2017/eoc/chapter6.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Opening quote', { source = 0 })
  scene:clear()
  m.play_opening_quote(scene, {
    quote = { 'Do not ask whether a ', 'statement is true until', 'you know what it means.' },
    author = 'Errett Bishop',
  })
end
