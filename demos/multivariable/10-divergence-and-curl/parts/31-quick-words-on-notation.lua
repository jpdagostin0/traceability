-- QuickWordsOnNotation: a title card.
--
-- Adapted from 3Blue1Brown's "Divergence and curl" (_2018/div_curl.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Notation', { source = 637 })
  scene:clear()
  local words = m.TexText('Quick words on notation:')
  words:scale(1.5)
  scene:play(m.FadeInFromDown(words))
  scene:wait()
end
