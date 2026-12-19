-- More of manim's LinearTransformationScene (the Essence of Linear Algebra
-- helpers): setting one up on a shared scene, the unit square, titles,
-- basis vector labels that ride on their vectors, and `net_rotation`, the
-- path arc of `apply_matrix`.

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local atan2, PI = math.atan2, math.pi
local unpack = unpack or table.unpack
local tovec, vec = I.tovec, I.vec

local Scene = I.Scene
local LinearTransformationScene = I.LinearTransformationScene

--- The mean angle a 2x2 matrix (rows first) turns i-hat and j-hat by:
--- manim's default `path_arc` for applied matrices, so a rotation looks
--- like one.
function M.net_rotation(matrix)
  local m3 = M.matrix3(matrix)
  local a = atan2(m3[2][1], m3[1][1])
  local b = atan2(m3[2][2], m3[1][2]) - PI / 2
  return (a + b) / 2
end

--- Clears the scene and sets it up as a LinearTransformationScene in place
--- (the background plane, the moving plane, i-hat and j-hat; options as
--- `m.LinearTransformationScene`), for ports where every manim Scene class
--- plays on one shared scene. Returns the scene.
function Scene:setup_linear_transformation(opts)
  self:clear()
  return I.setup_linear_transformation(self, opts)
end

--- The 2D map of a 2x2 matrix (rows first), as a function of points.
function LinearTransformationScene:get_matrix_transformation(matrix)
  local m3 = M.matrix3(matrix)
  return function(p)
    p = tovec(p)
    return vec(m3[1][1] * p[1] + m3[1][2] * p[2], m3[2][1] * p[1] + m3[2][2] * p[2], p[3])
  end
end

--- Adds the unit square on i-hat and j-hat (`self.square`, yellow at 0.3
--- opacity by default), transformed with the plane; `opts.animate` draws it.
function LinearTransformationScene:add_unit_square(opts)
  opts = opts or {}
  local color = opts.color or M.YELLOW
  local square = M.Polygon(M.ORIGIN, M.RIGHT, M.RIGHT + M.UP, M.UP, {
    color = color, fill_color = color, fill_opacity = opts.opacity or 0.3, stroke_width = opts.stroke_width or 3,
  })
  self.square = square
  if opts.animate then
    self:play(M.DrawBorderThenFill(square))
  end
  -- Under the basis vectors, over the plane.
  self:add_transformable_mobject(square)
  if self.basis_vectors then self:add(self.i_hat, self.j_hat) end
  return square
end

--- Puts a title at the top with a backing, in front of everything
--- (`self.title_mobject`: manim's `self.title`, a name the scene's own
--- title string has). `title` is a string or a list of parts (a TexText group);
--- `opts.scale_factor` scales it, `opts.animate` writes it.
function LinearTransformationScene:add_title(title, opts)
  opts = opts or {}
  local mob
  if type(title) == 'table' and not I.is_mobject(title) then
    mob = M.TexText(unpack(title))
  elseif type(title) == 'string' then
    mob = M.TexText(title)
  else
    mob = title
  end
  if opts.scale_factor then mob:scale(opts.scale_factor) end
  mob:to_edge(M.UP, opts.buff or 0.3)
  mob:add_background_rectangle()
  self.title_mobject = mob
  if opts.animate then self:play(M.Write(mob)) end
  self:add_foreground_mobject(mob)
  return mob
end

--- Labels for i-hat and j-hat (manim's `get_basis_vector_labels`):
--- `\hat{\imath}` and `\hat{\jmath}` in the vectors' colours, beside their tips.
function LinearTransformationScene:get_basis_vector_labels(opts)
  opts = opts or {}
  local i_color = self.i_hat and self.i_hat:get_color() or M.GREEN_C
  local j_color = self.j_hat and self.j_hat:get_color() or M.RED_C
  local i_label = M.Tex(opts.i_tex or '\\hat{\\imath}', { color = i_color })
  local j_label = M.Tex(opts.j_tex or '\\hat{\\jmath}', { color = j_color })
  i_label:move_to(I.label_place({ side = -1 }, self.i_hat and self.i_hat:get_end() or M.RIGHT))
  j_label:move_to(I.label_place({ side = 1 }, self.j_hat and self.j_hat:get_end() or M.UP))
  return i_label, j_label
end

--- Where a vector label sits for a vector ending at `tip`: past the tip and
--- to the vector's right (`side` -1) or left (1).
function I.label_place(entry, tip)
  tip = tovec(tip)
  local len = math.sqrt(tip[1] * tip[1] + tip[2] * tip[2])
  if len < 1e-9 then return tip end
  local d = vec(tip[1] / len, tip[2] / len, 0)
  local side = entry.side or 1
  local perp = vec(-d[2], d[1], 0) * side
  return tip + d * 0.25 + perp * 0.35
end

--- Adds a label that follows `vector`'s tip through every applied map
--- (manim's `add_transformable_label`). `opts.side` is 1 for the vector's
--- left, -1 for its right (default: left for j-hat, right for others);
--- `opts.color` colours it.
function LinearTransformationScene:add_transformable_label(vector, label, opts)
  opts = opts or {}
  if type(label) == 'string' then label = M.Tex(label) end
  if opts.color then label:set_color(opts.color) end
  local side = opts.side or (vector == self.j_hat and 1 or -1)
  local entry = { vector = vector, label = label, side = side }
  label:move_to(I.label_place(entry, vector:get_end()))
  self.transformable_labels[#self.transformable_labels + 1] = entry
  self:add_foreground_mobject(label)
  return label
end
