-- FormalVsVisual: the formal definition of linearity beside the visual
-- intuition of evenly spaced dots.
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Formal definition, visual intuition', { source = 293 })
  scene:clear()
  local title = m.TexText('Linearity')
  title:set_color(m.BLUE)
  title:to_edge(m.UP)
  local line = m.Line(m.LEFT, m.RIGHT):scale(C.FRAME_X_RADIUS)
  line:next_to(title, m.DOWN)
  local v_line = m.Line(line:get_center(), m.DOWN * C.FRAME_Y_RADIUS)
  local formal = m.TexText('Formal definition')
  local visual = m.TexText('Visual intuition')
  formal:next_to(line, m.DOWN):shift(m.LEFT * (C.FRAME_X_RADIUS / 2))
  visual:next_to(line, m.DOWN):shift(m.RIGHT * (C.FRAME_X_RADIUS / 2))
  local additivity, scaling = C.additivity(), C.scaling()
  local visual_statement = m.TexText('Line of dots evenly spaced \\\\ dots remains evenly spaced')
  visual_statement:set_color_by_gradient(m.YELLOW, m.MAROON_B)
  local properties = m.VGroup(additivity, scaling)
  properties:arrange(m.DOWN, m.MED_SMALL_BUFF)
  for _, pair in ipairs({ { formal, properties }, { visual, visual_statement } }) do
    pair[2]:scale(0.75)
    pair[2]:next_to(pair[1], m.DOWN, m.MED_SMALL_BUFF)
  end

  scene:add(title)
  scene:play(m.ShowCreation(line), m.ShowCreation(v_line))
  for _, mob in ipairs({ formal, visual, additivity, scaling, visual_statement }) do
    scene:play(m.Write(mob, { run_time = 2 }))
    scene:wait()
  end
end
