-- Footnote: the on-screen note that the "exterior derivative" gives this
-- d a meaning of its own. manim shows it as a Scene of its own (the text
-- alone, full size): here a card over a dimmed screen.
--
-- Adapted from 3Blue1Brown's "Higher order derivatives" (_2017/eoc/footnote.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Footnote: the exterior derivative', { source = 229 })
  local note = m.TexText(
    'Interestingly, there is a notion in math \\\\',
    "called the “exterior derivative” which \\\\",
    "treats this “d” as having a more independent \\\\",
    "meaning, though it’s less related to the \\\\",
    "intuitions I’ve introduced in this series.")
  local fade = m.FullScreenFadeRectangle({ fill_opacity = 1 })
  scene:play(m.FadeIn(fade), m.FadeIn(note))
  scene:wait(5)
  scene:play(m.FadeOut(fade), m.FadeOut(note))
end
