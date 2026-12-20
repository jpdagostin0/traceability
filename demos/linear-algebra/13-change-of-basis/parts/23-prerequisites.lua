-- Prerequisites: linear transformations and matrix multiplication
-- (chapters 3 and 4).
--
-- Adapted from 3Blue1Brown's "Change of basis" (_2016/eola/chapter9.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
return function(scene)
  scene:section('Prerequisites', { source = 535 })
  scene:clear()
  local title = m.TexText('Prerequisites')
  title:to_edge(m.UP)
  local h_line = m.Line(m.LEFT, m.RIGHT):scale(m.FRAME_X_RADIUS)
  h_line:next_to(title, m.DOWN)
  scene:add(title, h_line)
  local prereqs = { m.TexText('Linear transformations'), m.TexText('Matrix multiplication') }
  -- Stills of the two chapters the screens play: a sheared grid with its
  -- basis vectors, and a product of two matrices.
  local stills = {
    function()
      local plane = m.NumberPlane({ x_range = { -3, 3, 0.5 }, y_range = { -1.5, 1.5, 0.5 } })
      local t = { { 1, 0.5 }, { 0, 1 } }
      plane:apply_matrix(t)
      local i_hat = m.Vector({ t[1][1], t[2][1] }, { color = m.X_COLOR })
      local j_hat = m.Vector({ t[1][2], t[2][2] }, { color = m.Y_COLOR })
      return m.VGroup(m.Rectangle({ width = 7.11, height = 4, stroke_width = 0 }), plane, i_hat, j_hat)
    end,
    function()
      local m2 = m.Matrix({ { 0, 2 }, { 1, 0 } }):set_column_colors(m.X_COLOR, m.Y_COLOR)
      local m1 = m.Matrix({ { 1, -2 }, { 1, 0 } }):set_column_colors(m.X_COLOR, m.Y_COLOR)
      return m.VGroup(m2, m1):arrange(m.RIGHT, 0.15)
    end,
  }
  for i, direction in ipairs({ m.LEFT, m.RIGHT }) do
    local words = prereqs[i]
    local rect = m.Screen({ height = 3.5, color = m.BLUE, content = stills[i] })
    rect:next_to(m.ORIGIN, direction, m.MED_SMALL_BUFF)
    words:next_to(rect, m.UP, m.MED_SMALL_BUFF)
    scene:play(m.Write(words), m.ShowCreation(rect))
  end
  scene:wait()
end
