-- LinearTransformationScene additions from 3Blue1Brown's eola scenes: a
-- title over the grid and the point maps of matrices (manim's
-- `add_title`, `get_matrix_transformation`,
-- `get_transposed_matrix_transformation`).

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local tovec, vec = I.tovec, I.vec

local LinearTransformationScene = I.LinearTransformationScene

--- Puts `title` (TeX text scaled by `opts.scale_factor`, 1.5, or a mobject)
--- at the top edge with a backing, in front of the grid; `opts.animate`
--- writes it in. Kept as `self.title_mobject` (`self.title` is the scene's
--- name, `t.title`).
function LinearTransformationScene:add_title(title, opts)
  opts = opts or {}
  if not I.is_mobject(title) then
    title = M.TexText(title)
    title:scale(opts.scale_factor or 1.5)
  end
  title:to_edge(M.UP)
  title:add_background_rectangle()
  if opts.animate then self:play(M.Write(title)) end
  self:add_foreground_mobject(title)
  self.title_mobject = title
  return self
end

--- The point map `p -> matrix p` of a 2x2 or 3x3 matrix (rows first).
function LinearTransformationScene:get_matrix_transformation(matrix)
  local m3 = M.matrix3(matrix)
  return function(p)
    p = tovec(p)
    return vec(m3[1][1] * p[1] + m3[1][2] * p[2] + m3[1][3] * p[3],
      m3[2][1] * p[1] + m3[2][2] * p[2] + m3[2][3] * p[3],
      m3[3][1] * p[1] + m3[3][2] * p[2] + m3[3][3] * p[3])
  end
end

--- The point map of a matrix given transposed (its rows are where the
--- basis vectors land), as `apply_transposed_matrix` moves the plane.
function LinearTransformationScene:get_transposed_matrix_transformation(transposed)
  local t3 = M.matrix3(transposed)
  local m = {}
  for i = 1, 3 do
    m[i] = {}
    for j = 1, 3 do m[i][j] = t3[j][i] end
  end
  return self:get_matrix_transformation(m)
end
