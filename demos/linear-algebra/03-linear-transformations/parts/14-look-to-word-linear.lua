-- LookToWordLinear: from "transformation" (a function) to "linear": what
-- does it mean?
--
-- Adapted from 3Blue1Brown's "Linear transformations and matrices"
-- (_2016/eola/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
return function(scene)
  scene:section('What makes one linear', { source = 150 })
  scene:clear()
  local linear = m.TexText('Linear')
  local transformation = m.TexText('transformations')
  local title = m.VGroup(linear, transformation):arrange(m.RIGHT, 0.2)
  title:to_edge(m.UP)
  local faded_linear, faded_transformation = linear:copy():fade(), transformation:copy():fade()
  local linear_brace = m.Brace(linear, m.DOWN)
  local transformation_brace = m.Brace(transformation, m.DOWN)
  local func = m.TexText('function', { color = m.YELLOW })
  func:next_to(transformation_brace, m.DOWN)
  local new_sub_word = m.TexText('What does this mean?', { color = m.BLUE })
  new_sub_word:next_to(linear_brace, m.DOWN)

  scene:add(faded_linear, transformation, transformation_brace, func)
  scene:wait()
  scene:play(m.Transform(faded_linear, linear), m.Transform(transformation, faded_transformation),
    m.Transform(transformation_brace, linear_brace), m.Transform(func, new_sub_word))
  scene:wait()
end
