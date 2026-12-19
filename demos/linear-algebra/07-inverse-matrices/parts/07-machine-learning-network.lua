-- MachineLearningNetwork: a small network of parameters.
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (_2016/eola/chapter6.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Machine learning parameters', { source = 67 })
  scene:clear()
  scene:add(m.TexText('Machine learning parameters'):to_edge(m.UP))
  local layers = {}
  for i, num_nodes in ipairs({ 3, 4, 4, 1 }) do
    local layer = m.VGroup()
    for j = 1, num_nodes do
      local node = m.Circle({ radius = 0.5, color = m.YELLOW })
      local sym = m.Tex(string.format('x_{%d, %d}', i - 1, j - 1)):scale(0.6)
      sym:move_to(node)
      layer:add(m.VGroup(node, sym))
    end
    layer:arrange(m.DOWN, 0.5)
    layers[i] = layer
  end
  local all = m.VGroup(unpack(layers))
  all:arrange(m.RIGHT, 1.5)
  all:shift(m.DOWN * 0.4)
  local lines = m.VGroup()
  for k = 1, #layers - 1 do
    for a = 1, layers[k]:len() do
      for b = 1, layers[k + 1]:len() do
        local l, r = layers[k][a][1], layers[k + 1][b][1]
        lines:add(m.Line(l:get_right(), r:get_left()))
      end
    end
  end
  lines:set_color_by_gradient(m.BLUE_E, m.BLUE_A)
  for _, mob in ipairs({ all, lines }) do scene:play(m.Write(mob), { run_time = 2 }) end
  scene:wait()
end
