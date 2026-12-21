-- EigenvalueOne: a rotation's eigenvalue is 1 (written beside the axis of the video's cube render).
--
-- Adapted from 3Blue1Brown's "Eigenvectors and eigenvalues" (_2016/eola/chapter10.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Eigenvalue 1', { source = 277 })
  scene:clear()
  local R = require 'parts.rotation'
  local view = R.new(scene)
  view.shown:set_value(1)
  view.axis_on:set_value(1)
  local text = m.TexText('Eigenvalue $= 1$', { color = m.MAROON_B })
  text:set_width(5.1):next_to(R.axis_tip(), m.RIGHT, 0.3):shift(m.UP * 0.1)
  scene:play(m.Write(text), m.ChangeValue(view.turn, 2 * math.pi, { run_time = 5 }))
  scene:wait()
end
