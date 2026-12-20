-- OkayToIgnoreFormalProperties: additivity and scaling, which we'll ignore.
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Formal linearity properties', { source = 287 })
  scene:clear()
  local title = m.TexText('Formal linearity properties')
  title:to_edge(m.UP)
  local h_line = m.Line(m.LEFT, m.RIGHT):scale(C.FRAME_X_RADIUS)
  h_line:next_to(title, m.DOWN)
  local additivity, scaling = C.additivity(), C.scaling()
  additivity:next_to(h_line, m.DOWN, m.MED_SMALL_BUFF)
  scaling:next_to(additivity, m.DOWN, m.MED_SMALL_BUFF)
  local words = m.TexText("We'll ignore these")
  words:set_color(m.RED)
  local arrow = m.Arrow(m.DOWN, m.UP, { color = m.RED })
  arrow:next_to(scaling, m.DOWN)
  words:next_to(arrow, m.DOWN)
  local randy = m.Randolph():to_corner(m.DL)
  local morty = m.Mortimer():to_corner(m.DR)

  scene:add(randy, morty, title)
  scene:play(m.ShowCreation(h_line))
  for _, tex in ipairs({ additivity, scaling }) do
    scene:play(m.Write(tex, { run_time = 2 }))
  end
  scene:play(m.FadeIn(words), m.ShowCreation(arrow))
  scene:play(m.ApplyMethod(randy, function(r) r:look(m.LEFT) end),
    m.ApplyMethod(morty, function(r) r:look(m.RIGHT) end))
  scene:wait()
end
