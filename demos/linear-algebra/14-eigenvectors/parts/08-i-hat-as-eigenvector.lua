-- IHatAsEigenVector: i-hat lands on 3 times itself, still on the x-axis.
--
-- Adapted from 3Blue1Brown's "Eigenvectors and eigenvalues" (_2016/eola/chapter10.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('i-hat stays on its span', { source = 129 })
  C.example_scene(scene)
  -- set_color_first_column
  local faders = m.VGroup(scene.plane, scene.i_hat, scene.j_hat)
  faders:save_state()
  local column1 = C.column(scene.matrix, 1)
  scene:play(faders:animate():fade(0.7))
  scene:play(column1:animate():scale(1.3), { rate_func = m.there_and_back })
  scene:wait()
  scene:play(m.Restore(faders))
  scene:wait()
  -- set_color_x_axis
  local w = m.FRAME_X_RADIUS
  local prev = scene.i_hat:get_end()
  local lines = {}
  for _, val in ipairs({ -w, w, 1 }) do
    local target = m.Vector({ val, 0 }, { color = scene.i_hat:get_color(), stroke_width = 6 })
    local line = m.Line(prev, target:get_end(), { color = m.YELLOW })
    lines[#lines + 1] = line
    scene:play(m.Create(line), m.Transform(scene.i_hat, target))
    prev = target:get_end()
  end
  scene:wait()
  scene:remove(unpack(lines))
  local x_line = m.Line(m.LEFT * w, m.RIGHT * w, { color = m.YELLOW, stroke_width = 3 })
  scene:add_transformable_mobject(x_line)
  scene:add(scene.i_hat, scene.j_hat)
  scene:apply_transposed_matrix(scene.t_matrix, { path_arc = 0 })
  -- label_i_hat_landing_spot
  local array = C.coords(scene.t_matrix[1], m.X_COLOR)
  local brace = m.Brace(scene.i_hat, m.DOWN, { buff = 0 })
  array:next_to(brace, m.DOWN, m.SMALL_BUFF)
  scene:play(m.GrowFromCenter(brace))
  local mx = scene.matrix
  scene:play(m.Transform(mx.rect:copy(), array.rect), m.Transform(mx:get_brackets():copy(), array:get_brackets()),
    m.Transform(C.column(mx, 1):copy(), array:get_entries()))
  scene:wait()
end
