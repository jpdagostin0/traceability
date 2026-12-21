-- IHatJHatOrientation: j-hat starts left of i-hat and ends on its right: orientation reversed.
--
-- Adapted from 3Blue1Brown's "The determinant" (_2016/eola/chapter5.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('i-hat and j-hat swap sides', { source = 255 })
  scene:setup_linear_transformation()
  local t_matrix = { { 1, 1 }, { 2, -1 } }
  local labels = scene:get_basis_vector_labels()
  scene:add_transformable_label(scene.i_hat, labels[1], { color = m.X_COLOR })
  scene:add_transformable_label(scene.j_hat, labels[2], { color = m.Y_COLOR })

  local function get_arc()
    local arc = m.Arc({ start_angle = 0, angle = math.pi / 2, color = m.YELLOW })
    arc:shift((m.RIGHT + m.UP) * 0.5):scale(1 / 1.6)
    return arc
  end
  local arc = get_arc():add_tip({ tip_length = 0.2 })
  local words1 = m.TexText('$\\hat{\\jmath}$', 'is to the', 'left', 'of', '$\\hat{\\imath}$', { arg_separator = ' ' })
  words1[1]:set_color(m.Y_COLOR)
  words1[3]:set_color(m.YELLOW)
  words1[5]:set_color(m.X_COLOR)
  words1:add_background_rectangle()
  words1:next_to(arc, m.UR)

  local words2 = m.TexText('$L(\\hat{\\jmath})$', 'is to the \\\\', 'right', 'of', '$L(\\hat{\\imath})$', { arg_separator = ' ' })
  words2[1]:set_color(m.Y_COLOR)
  words2[3]:set_color(m.YELLOW)
  words2[5]:set_color(m.X_COLOR)
  words2:add_background_rectangle()

  scene:play(m.Create(arc))
  scene:play(m.Write(words1))
  scene:wait()
  scene:remove(words1, arc)
  scene:apply_transposed_matrix(t_matrix)
  local arc2 = get_arc()
  arc2:apply_function(scene:get_matrix_transformation(C.transpose(t_matrix)))
  arc2:add_tip({ tip_length = 0.2 })
  words2:next_to(arc2, m.RIGHT)
  scene:play(m.Create(arc2), m.Write(words2, { run_time = 2 }))
  scene:wait()
  local title = m.TexText('Orientation has been reversed')
  title:to_edge(m.UP)
  title:add_background_rectangle()
  scene:play(m.Write(title, { run_time = 1 }))
  scene:wait()
  -- The video holds this longer, then plays AltWriteNegativeDeterminant
  -- (det = -5.0) before the -3 example.
  scene:wait(7)
  require('parts.26-write-negative-determinant').show(scene, { { 2, -1 }, { 1, -3 } })
end
