-- ShowShear: a shear fixes i-hat and smooshes j-hat to the right.
--
-- Adapted from 3Blue1Brown's "Matrix multiplication as composition"
-- (_2016/eola/chapter4.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local S = {}

function S.show(scene, title_text, title_color, t_matrix)
  local lt = C.lt(scene)
  local title = m.TexText(title_text)
  title:scale(1.5):to_edge(m.UP)
  title:set_color(title_color)
  title:add_background_rectangle()
  lt:add_foreground_mobject(title)
  scene:wait()
  lt:apply_transposed_matrix(t_matrix)
  scene:wait()
end

function S.run(scene)
  scene:section('A shear', { source = 457 })
  S.show(scene, 'Shear', m.PINK, C.SHEAR)
end

return S
