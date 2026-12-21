-- DefineDiagonalMatrix: zeros off the diagonal make a diagonal matrix; the diagonal holds the eigenvalues.
--
-- Adapted from 3Blue1Brown's "Eigenvectors and eigenvalues" (_2016/eola/chapter10.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Diagonal matrices', { source = 818 })
  scene:clear()
  -- The source draws the diagonal at random from -9..9.
  local d = { -5, -2, -4, 4 } -- random.randint(-9, 9) in the source: the video's draw
  local rows = {}
  for i = 1, 4 do
    rows[i] = {}
    for j = 1, 4 do rows[i][j] = i == j and d[i] or 0 end
  end
  local matrix = m.Matrix(rows)
  local mm = matrix:get_mob_matrix()
  local diag, off = m.VGroup(), m.VGroup()
  for i = 1, 4 do
    for j = 1, 4 do
      if i == j then diag:add(mm[i][j]) else off:add(mm[i][j]) end
    end
  end
  local title = m.TexText('“Diagonal matrix”')
  title:to_edge(m.UP)
  scene:add(matrix)
  scene:wait()
  for _, g in ipairs({ off, diag }) do
    scene:play(m.ApplyMethod(g, function(c) c:scale(1.1):set_color(m.YELLOW) end, { rate_func = m.there_and_back }))
  end
  scene:wait()
  scene:play(m.Write(title))
  scene:wait()
  scene:play(m.ApplyMethod(matrix, function(c) c:set_column_colors(m.X_COLOR, m.Y_COLOR, m.Z_COLOR, m.YELLOW) end))
  scene:wait()
  scene:play(m.ApplyMethod(diag, function(c) c:set_color(m.MAROON_B) end))
  scene:play(m.ApplyMethod(diag, function(c) c:scale(1.1) end, { rate_func = m.there_and_back }))
  scene:wait()
end
