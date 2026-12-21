-- TechnicalDefinitionOfBasis: a basis is a set of linearly independent
-- vectors that span the full space.
--
-- Adapted from 3Blue1Brown's "Linear combinations, span, and basis vectors"
-- (_2016/eola/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Technical definition of basis', { source = 552 })
  scene:clear()
  local title = m.TexText('Technical definition of basis:')
  -- 2016 text set larger: the title's width measured on the video.
  title:set_width(7.2)
  title:to_edge(m.UP)
  -- 2016 TexText wrapped at LaTeX's text width, after "linearly
  -- independent": set_width scaled two lines, not one long line.
  local definition = m.TexText('The', ' basis', ' of a vector space is a set of', ' linearly',
    ' independent \\\\', ' vectors that', ' span', ' the full space')
  definition[2]:set_color(m.BLUE)
  definition[4]:set_color(m.GREEN)
  definition[5]:set_color(m.GREEN)
  definition[7]:set_color(m.YELLOW)
  definition:set_width(m.FRAME_WIDTH - 1)
  scene:add(title)
  scene:play(m.Write(definition))
  scene:wait()
end
