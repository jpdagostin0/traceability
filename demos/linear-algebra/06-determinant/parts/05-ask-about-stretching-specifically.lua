-- AskAboutStretchingSpecifically: how much are areas scaled? A blob's area becomes c times its area.
--
-- Adapted from 3Blue1Brown's "The determinant" (_2016/eola/chapter5.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('How much are areas scaled?', { source = 39 })
  scene:setup_linear_transformation()
  local title = m.TexText('How much are', 'areas', 'scaled?', { arg_separator = ' ' })
  title[2]:set_color(m.YELLOW)
  scene:add_title(title:scale(1.5))
  local scaled = title[4]
  local blob = m.Blob():shift(m.UP + m.RIGHT)

  local label = m.TexText('Area', { color = m.YELLOW })
  label:move_to(blob)
  local target_label = m.Tex('c \\cdot', '\\text{Area}')
  target_label[2]:set_color(m.YELLOW)

  scene:add_transformable_mobject(blob)
  scene:add_moving_mobject(label, target_label)
  scene:wait()
  scene:apply_transposed_matrix({ { 2, -1 }, { 1, 1 } })
  local arrow = m.Arrow(scaled:get_bottom(), target_label[1]:get_top(), { color = m.YELLOW_C })  -- 2016 Arrow default
  scene:play(m.Create(arrow))
  scene:wait()
end
