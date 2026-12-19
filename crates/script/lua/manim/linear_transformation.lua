-- The rest of the 2016 LinearTransformationScene (Essence of Linear Algebra):
-- turning an existing scene into one (chapters share one timeline), the
-- unit square, vector labels, inverses and the matrix maps as functions.

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local tovec, vec = I.tovec, I.vec
local abs = math.abs
local unpack = unpack or table.unpack

local Scene = I.Scene
local LTS = I.LinearTransformationScene

--- Makes this scene a LinearTransformationScene from now on: clears it and
--- adds the planes and basis vectors of `M.LinearTransformationScene(opts)`
--- (same options). Ports that play several manim scenes on one timeline
--- call it at the start of each LinearTransformationScene class.
function Scene:setup_linear_transformation(opts)
  opts = opts or {}
  setmetatable(self, LTS)
  self:clear()
  self.foreground_mobjects = {}
  return self:_setup(opts)
end

--- manim's `get_matrix_transformation`: the map `p -> matrix p` (rows first).
function LTS:get_matrix_transformation(matrix)
  local m3 = M.matrix3(matrix)
  return function(p)
    p = tovec(p)
    return vec(m3[1][1] * p[1] + m3[1][2] * p[2] + m3[1][3] * p[3],
      m3[2][1] * p[1] + m3[2][2] * p[2] + m3[2][3] * p[3],
      m3[3][1] * p[1] + m3[3][2] * p[2] + m3[3][3] * p[3])
  end
end

--- The map of a transposed 2x2 matrix (rows: where i-hat and j-hat land).
function LTS:get_transposed_matrix_transformation(t_matrix)
  return self:get_matrix_transformation({ { t_matrix[1][1], t_matrix[2][1] }, { t_matrix[1][2], t_matrix[2][2] } })
end

--- The inverse of a transposed 2x2 matrix, transposed (manim's
--- `np.linalg.inv(t_matrix.T).T`).
function M.inverse_transpose(t_matrix)
  local a, b, c, d = t_matrix[1][1], t_matrix[1][2], t_matrix[2][1], t_matrix[2][2]
  local det = a * d - b * c
  assert(det ~= 0, 'inverse_transpose: the matrix is singular')
  return { { d / det, -b / det }, { -c / det, a / det } }
end

--- Plays the inverse of `apply_transposed_matrix(t_matrix)` (the
--- transformation in reverse).
function LTS:apply_inverse_transpose(t_matrix, opts)
  return self:apply_transposed_matrix(M.inverse_transpose(t_matrix), opts)
end

--- A unit square on i-hat and j-hat (yellow, fill 0.3).
function LTS:get_unit_square(opts)
  opts = opts or {}
  local color = opts.color or M.YELLOW
  local square = M.Square({ side_length = 1, color = color, fill_color = color,
    fill_opacity = opts.opacity or 0.3, stroke_width = opts.stroke_width or 3 })
  square:move_to(M.ORIGIN, M.DL)
  return square
end

--- Adds the unit square as a transformable mobject (`animate` grows it in).
function LTS:add_unit_square(opts)
  opts = opts or {}
  local square = self:get_unit_square(opts)
  if opts.animate then
    self:play(M.DrawBorderThenFill(square), M.Animation(M.VGroup(unpack(self.moving_vectors))))
  end
  self:add_transformable_mobject(square)
  self:add(unpack(self.moving_vectors))
  self.square = square
  return self
end

--- manim's `get_vector_label`: `label` (one letter becomes a bold vector
--- symbol) beside the middle of `vector`, on its left (`direction =
--- 'left'`, the default) or right, on a backing. `color` defaults to the
--- vector's, `label_scale_factor` to 0.8.
function LTS:get_vector_label(vector, label, opts)
  opts = opts or {}
  if not I.is_mobject(label) then
    if #label == 1 then label = '\\vec{\\textbf{' .. label .. '}}' end
    label = M.Tex(label)
    label:set_color(opts.color or vector:get_color())
  end
  label:scale(opts.label_scale_factor or 0.8)
  label:add_background_rectangle()
  local start, finish = vector:get_start(), vector:get_end()
  local d = finish - start
  local len = math.sqrt(d[1] * d[1] + d[2] * d[2])
  local n = len > 1e-9 and vec(-d[2] / len, d[1] / len, 0) or vec(0, 1, 0)
  if opts.direction == 'right' then n = n * -1 end
  local reach = abs(n[1]) * label:get_width() / 2 + abs(n[2]) * label:get_height() / 2 + 0.1
  label:move_to((start + finish) * 0.5 + n * reach)
  return label
end

--- Writes a vector label (see `get_vector_label`) and returns it.
function LTS:label_vector(vector, label, opts)
  opts = opts or {}
  label = self:get_vector_label(vector, label, opts)
  if opts.animate ~= false then self:play(M.Write(label, { run_time = 1 })) end
  self:add(label)
  return label
end
