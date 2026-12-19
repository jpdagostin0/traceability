-- Small helpers shared by the parts: matrix arithmetic on 2x2 tables,
-- manim's matrix_to_tex_string, and the vectors of TransformManyVectors.
--
-- Adapted from 3Blue1Brown's "Linear transformations and matrices"
-- (_2016/eola/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local E = {}

--- The transpose of a 2x2 matrix.
function E.transpose(a)
  return { { a[1][1], a[2][1] }, { a[1][2], a[2][2] } }
end

--- The product of two 2x2 matrices.
function E.matmul(a, b)
  return {
    { a[1][1] * b[1][1] + a[1][2] * b[2][1], a[1][1] * b[1][2] + a[1][2] * b[2][2] },
    { a[2][1] * b[1][1] + a[2][2] * b[2][1], a[2][1] * b[1][2] + a[2][2] * b[2][2] },
  }
end

--- The inverse of a 2x2 matrix.
function E.inverse(a)
  local det = a[1][1] * a[2][2] - a[1][2] * a[2][1]
  return { { a[2][2] / det, -a[1][2] / det }, { -a[2][1] / det, a[1][1] / det } }
end

--- `t^T v` for a transposed matrix `t` (rows are where i-hat and j-hat land).
function E.apply_transposed(t, v)
  return { t[1][1] * v[1] + t[2][1] * v[2], t[1][2] * v[1] + t[2][2] * v[2] }
end

--- manim's matrix_to_tex_string for a column (a list) or rows.
function E.column_tex(entries)
  local rows = {}
  for i, e in ipairs(entries) do rows[i] = tostring(e) end
  return '\\begin{bmatrix} ' .. table.concat(rows, ' \\\\ ') .. ' \\end{bmatrix}'
end

--- TransformManyVectors' grid of vectors at half-integer points, coloured
--- from pink to yellow.
function E.many_vectors()
  local list = {}
  local xr, yr = math.floor(m.FRAME_X_RADIUS), math.floor(m.FRAME_Y_RADIUS)
  for x = -xr + 0.5, xr - 0.5 do
    for y = -yr + 0.5, yr - 0.5 do
      list[#list + 1] = m.Vector({ x, y })
    end
  end
  local vectors = m.VGroup(unpack(list))
  vectors:set_color_by_gradient(m.PINK, m.YELLOW)
  return vectors
end

--- Each vector's tip as a dot of its colour.
function E.vectors_to_dots(vectors)
  local dots = {}
  for i, v in ipairs(vectors.submobjects) do dots[i] = m.Dot(v:get_end(), { color = v:get_color() }) end
  return m.VGroup(unpack(dots))
end

--- A vector to each dot, of its colour.
function E.dots_to_vectors(dots)
  local vectors = {}
  for i, d in ipairs(dots.submobjects) do vectors[i] = m.Vector(d:get_center(), { color = d:get_color() }) end
  return m.VGroup(unpack(vectors))
end

--- 2016 manim scaled about the origin: a scaled copy of a basis vector
--- still starts there.
function E.scale_from_origin(mob, factor)
  return mob:scale(factor, { about_point = m.ORIGIN })
end

return E
