-- CrossBasisVectors: i-hat cross j-hat is +1; the order of the basis vectors
-- defines orientation.
--
-- Adapted from 3Blue1Brown's "Cross products" (_2016/eola/chapter8.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('i-hat cross j-hat is +1', { source = 98 })
  scene:clear()
  C.flat(scene)
  scene:setup_linear_transformation()
  scene.plane:fade()
  local i_label = scene:get_vector_label(scene.i_hat, '\\hat{\\imath}', { direction = 'right', color = m.X_COLOR })
  local j_label = scene:get_vector_label(scene.j_hat, '\\hat{\\jmath}', { direction = 'left', color = m.Y_COLOR })
  for _, label in ipairs({ i_label, j_label }) do
    scene:play(m.Write(label))
    label.target = label:copy()
  end
  i_label.target:scale(1.5)
  j_label.target:scale(1.2)
  scene:wait()

  local times = m.Tex('\\times')
  local cross = m.VGroup(i_label.target, times, j_label.target)
  cross:arrange(m.RIGHT)
  cross:next_to(m.ORIGIN, m.RIGHT):shift(m.UP * 1.5)
  local cross_rect = m.BackgroundRectangle(cross)
  local eq = m.Tex('= + 1')
  eq:add_background_rectangle()
  eq:next_to(cross, m.RIGHT)

  scene:play(m.Create(cross_rect), m.TransformFromCopy(i_label, i_label.target),
    m.TransformFromCopy(j_label, j_label.target), m.Write(times))
  scene:play(m.Write(eq))
  scene:wait()
  local arc = C.get_arc(scene.i_hat, scene.j_hat, 1)
  scene:play(m.Create(arc))
  scene:wait()
end
