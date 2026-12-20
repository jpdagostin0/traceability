-- EigenvalueOne: a rotation's eigenvalue is 1.
--
-- Adapted from 3Blue1Brown's "Eigenvectors and eigenvalues" (_2016/eola/chapter10.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Eigenvalue 1', { source = 277 })
  scene:clear()
  local text = m.TexText('Eigenvalue $= 1$', { color = m.MAROON_B })
  scene:play(m.Write(text))
  scene:wait()
end
