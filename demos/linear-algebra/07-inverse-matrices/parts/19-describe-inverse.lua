-- ClockwiseCounterclockwise, ShearInverseShear (DescribeInverse): a rotation and a shear, then their inverses.
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (_2016/eola/chapter6.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

--- DescribeInverse with show_actual_inverse: the matrix, then its inverse,
--- each with a label under a brace, in the top right.
local function describe_inverse(scene, cfg)
  scene:setup_linear_transformation()
  local t = cfg.t_matrix
  local function transposed(a) return { { a[1][1], a[2][1] }, { a[1][2], a[2][2] } } end
  local inv_t = m.inverse_transpose(t)
  for i = 1, 2 do for j = 1, 2 do inv_t[i][j] = math.floor(inv_t[i][j] + 0.5) end end
  local function card(heading, rows, label, color)
    local text = m.TexText(heading)
    local matrix = m.Matrix(transposed(rows))
    matrix:set_color(color)
    matrix:next_to(text, m.RIGHT)
    local brace = m.Brace(matrix)
    local label_mob = brace:get_text(label)
    local g = m.VGroup(text, matrix, brace, label_mob)
    if g:get_width() > m.FRAME_WIDTH - 1 then g:set_width(m.FRAME_WIDTH - 1) end
    g:center():to_corner(m.UR)
    g:add_background_rectangle()
    return g
  end
  local title = card('Transformation:', t, cfg.matrix_label, m.PINK)
  local new_title = card('Inverse transformation:', inv_t, cfg.inv_label, m.YELLOW)
  scene:add_foreground_mobject(title)
  scene:apply_transposed_matrix(t)
  scene:wait()
  scene:play(m.Transform(title, new_title))
  scene:apply_inverse_transpose(t)
  scene:wait()
end

return function(scene)
  scene:section('Rotation and its inverse', { source = 265 })
  describe_inverse(scene, { t_matrix = { { 0, 1 }, { -1, 0 } },
    matrix_label = '$90^\\circ$ Counterclockwise', inv_label = '$90^\\circ$ Clockwise' })
  scene:section('Shear and its inverse', { source = 274 })
  describe_inverse(scene, { t_matrix = { { 1, 0 }, { 1, 1 } },
    matrix_label = 'Rightward shear', inv_label = 'Leftward shear' })
end
