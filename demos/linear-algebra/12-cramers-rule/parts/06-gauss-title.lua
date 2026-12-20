-- GaussTitle: the faster method, Gaussian elimination.
--
-- Adapted from 3Blue1Brown's "Cramer's rule, explained geometrically"
-- (_2018/cramer.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Gaussian elimination', { source = 56 })
  scene:clear()
  local title = m.TexText('Gaussian Elimination')
  title:scale(1.5)
  title:to_edge(m.UP)
  local line = m.Line(m.LEFT, m.RIGHT):scale(7)
  line:next_to(title, m.DOWN)
  scene:play(m.FadeIn(title, { lag_ratio = 0.2 }), m.ShowCreation(line))
  scene:wait()
end
