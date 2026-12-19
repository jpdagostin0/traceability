-- ShowMatrixMultiplication: two 3x3 matrices side by side; the right one is
-- the first transformation, the left one the second.
--
-- Adapted from 3Blue1Brown's "Three-dimensional linear transformations"
-- (_2016/eola/footnote.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local S = require 'parts.space'

local P = {}

P.RIGHT = { { 0, 1, 2 }, { 3, 4, 5 }, { 6, 7, 8 } }
-- One draw of the original's np.random.random_integers(-5, 5, (3, 3)).
P.LEFT = { { 2, -3, 1 }, { -1, 4, 0 }, { 5, -2, -4 } }

--- Builds the two matrices and their braces (not added): `left`, `right`,
--- `left_brace`, `right_brace` and `group` holding all four.
function P.build()
  local right = m.Matrix(P.RIGHT)
  local left = m.Matrix(P.LEFT)
  m.VGroup(left, right):arrange(m.RIGHT, 0.1)
  right:set_column_colors(S.X_COLOR, S.Y_COLOR, S.Z_COLOR)
  left:set_color(m.PINK)
  local braces = {}
  for _, trip in ipairs({
    { right, m.DOWN, 'First transformation' },
    { left, m.UP, 'Second transformation' },
  }) do
    local brace = m.Brace(trip[1], trip[2])
    local words = m.TexText(trip[3])
    words:next_to(brace, trip[2])
    brace:add(words)
    braces[#braces + 1] = brace
  end
  local group = m.VGroup(left, right, braces[1], braces[2])
  -- manim scales everything to FRAME_WIDTH - 1; the pair is narrow, so
  -- this only keeps it inside the frame.
  if group:get_width() > m.FRAME_WIDTH - 1 then group:set_width(m.FRAME_WIDTH - 1) end
  group:center()
  return { left = left, right = right, right_brace = braces[1], left_brace = braces[2], group = group }
end

function P.construct(scene)
  local p = P.build()
  scene:add(p.right, p.left)
  scene:play(m.Write(p.right_brace))
  scene:play(m.Write(p.left_brace))
  scene:wait()
  return p
end

return P
