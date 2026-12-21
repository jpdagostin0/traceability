-- FirstShearThenRotation: i-hat ends at (0, 1), j-hat at (-1, 1).
--
-- Adapted from 3Blue1Brown's "Matrix multiplication as composition"
-- (_2016/eola/chapter4.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local F = {}

function F.show(scene, title_text, t_matrix1, t_matrix2, opts)
  local lt = C.lt(scene, { foreground_plane_kwargs = C.WIDE })
  local words = {}
  for w in title_text:gmatch('%S+') do words[#words + 1] = w end
  words[#words + 1] = { arg_separator = ' ' }
  local title = m.TexText(unpack(words))
  for i, w in ipairs(words) do
    if w == 'rotation' then title[i]:set_color(m.YELLOW) elseif w == 'shear' then title[i]:set_color(m.PINK) end
  end
  title:scale(1.5)
  lt:add_title(title)

  lt:apply_transposed_matrix(t_matrix1)
  lt:apply_transposed_matrix(t_matrix2)
  lt.i_hat:rotate(-0.01, { about_point = m.ORIGIN }) -- Laziness (the original's)
  scene:wait()
  if opts and opts.no_coordinates then return end
  lt:write_vector_coordinates(lt.i_hat, { color = m.X_COLOR })
  scene:wait()
  lt:write_vector_coordinates(lt.j_hat, { color = m.Y_COLOR })
  scene:wait()
end

function F.run(scene)
  scene:section('First shear, then rotation', { source = 463 })
  F.show(scene, 'First shear then rotation', C.SHEAR, C.ROTATION)
end

return F
