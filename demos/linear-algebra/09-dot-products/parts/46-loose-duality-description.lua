-- LooseDualityDescription: duality, a natural-but-surprising
-- correspondence.
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('A natural but surprising correspondence', { source = 742 })
  scene:clear()
  local duality = m.TexText('Duality')
  duality:set_color_by_gradient(m.BLUE, m.YELLOW)
  local arrow = m.Tex('\\Leftrightarrow')
  local words = m.TexText('Natural-but-surprising', 'correspondence', { arg_separator = ' ' })
  words[2]:set_color_by_gradient(m.BLUE, m.YELLOW)
  m.VGroup(duality, arrow, words):arrange(m.RIGHT, m.MED_SMALL_BUFF)
  scene:add(duality)
  scene:play(m.Write(arrow))
  scene:play(m.Write(words))
  scene:wait()
end
