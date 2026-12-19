-- VectorScene: the Essence of Linear Algebra base scene (3Blue1Brown's
-- `_2016/eola` helpers): a faded grid, vectors grown from the origin and
-- labels beside them. LinearTransformationScene inherits these methods, as
-- in manim.

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local abs, sqrt = math.abs, math.sqrt
local tovec, vec = I.tovec, I.vec

local VectorScene = setmetatable({}, { __index = I.Scene })
VectorScene.__index = VectorScene
I.VectorScene = VectorScene
-- LinearTransformationScene is a VectorScene (its own methods come first).
setmetatable(I.LinearTransformationScene, { __index = VectorScene })

--- manim's VECTOR_LABEL_SCALE_FACTOR.
M.VECTOR_LABEL_SCALE_FACTOR = 0.8

--- A 2D scene with VectorScene's methods (`add_plane`, `add_axes`,
--- `lock_in_faded_grid`, `add_vector`, `get_basis_vectors`,
--- `get_basis_vector_labels`, `get_vector_label`, `label_vector`).
--- `opts.scene` gives an existing scene these methods instead.
function M.VectorScene(opts)
  opts = opts or {}
  return setmetatable(opts.scene or M.Scene(opts), VectorScene)
end

--- Adds a number plane covering the frame (`opts` are NumberPlane's), and
--- returns it; `animate` writes it in.
function VectorScene:add_plane(animate, opts)
  local o = { x_range = { -math.ceil(self.frame_width / 2), math.ceil(self.frame_width / 2), 1 },
    y_range = { -math.ceil(self.frame_height / 2), math.ceil(self.frame_height / 2), 1 } }
  for k, v in pairs(opts or {}) do o[k] = v end
  local plane = M.NumberPlane(o)
  if animate then self:play(M.Create(plane, { lag_ratio = 0.5 })) end
  self:add(plane)
  return plane
end

--- Adds x and y axes across the frame (`color`, white) and returns them.
function VectorScene:add_axes(animate, color)
  local w, h = math.ceil(self.frame_width / 2), math.ceil(self.frame_height / 2)
  local axes = M.Axes({ x_range = { -w, w, 1 }, y_range = { -h, h, 1 },
    axis_config = { color = color or M.WHITE, include_tip = false } })
  if animate then self:play(M.Create(axes)) end
  self:add(axes)
  return axes
end

--- The eola backdrop: a plane faded by `dimness` (0.7) and white axes faded
--- by `axes_dimness` (0.5) on top; returns the plane and the axes.
function VectorScene:lock_in_faded_grid(dimness, axes_dimness)
  local plane = self:add_plane()
  local axes = plane:get_axes()
  plane:fade(dimness or 0.7)
  axes:set_color(M.WHITE)
  axes:fade(axes_dimness or 0.5)
  self:add(axes)
  return plane, axes
end

--- Adds a vector (an Arrow, or coordinates; `opts.color` yellow) from the
--- origin, drawn in unless `opts.animate` is false, and returns it.
function VectorScene:add_vector(vector, opts)
  opts = opts or {}
  if not I.is_mobject(vector) then
    vector = M.Vector(tovec(vector), { color = opts.color or M.YELLOW, stroke_width = opts.stroke_width })
  end
  if opts.animate == false then
    self:add(vector)
  else
    self:play(M.GrowArrow(vector), { run_time = opts.run_time })
  end
  return vector
end

--- Fresh i-hat and j-hat vectors (green and red by default).
function VectorScene:get_basis_vectors(i_hat_color, j_hat_color)
  return M.VGroup(M.Vector({ 1, 0 }, { color = i_hat_color or M.GREEN_C }),
    M.Vector({ 0, 1 }, { color = j_hat_color or M.RED_C }))
end

--- The labels i-hat and j-hat beside the basis vectors, as a group
--- (`opts` as `get_vector_label`'s).
function VectorScene:get_basis_vector_labels(opts)
  local basis = self:get_basis_vectors()
  local labels = M.VGroup()
  for k, entry in ipairs({ { '\\hat{\\imath}', M.GREEN_C }, { '\\hat{\\jmath}', M.RED_C } }) do
    local o = { color = entry[2], label_scale_factor = 1 }
    for key, v in pairs(opts or {}) do o[key] = v end
    labels:add(self:get_vector_label(basis[k], entry[1], o))
  end
  return labels
end

--- A label for `vector` (TeX; one letter becomes a bold vector), with a
--- backing: beside its middle on the left (`direction = 'left'`, default)
--- or right side, or past its tip with `at_tip`. `color` (the vector's),
--- `label_scale_factor` (0.8).
function VectorScene:get_vector_label(vector, label, opts)
  opts = opts or {}
  if not I.is_mobject(label) then
    if #label == 1 then label = '\\vec{\\textbf{' .. label .. '}}' end
    label = M.Tex(label, { color = opts.color or vector:get_color() })
  elseif opts.color then
    label:set_color(opts.color)
  end
  label:scale(opts.label_scale_factor or M.VECTOR_LABEL_SCALE_FACTOR)
  label:add_background_rectangle()
  local start, finish = vector:get_start(), vector:get_end()
  local d = finish - start
  local len = sqrt(d[1] * d[1] + d[2] * d[2])
  local u = len > 1e-9 and vec(d[1] / len, d[2] / len, 0) or M.RIGHT
  local w, h = label:get_width(), label:get_height()
  if opts.at_tip then
    local extent = abs(u[1]) * w / 2 + abs(u[2]) * h / 2
    label:move_to(finish + u * (extent + M.SMALL_BUFF))
  else
    -- manim's unrotated label sits 0.1 off the vector, on its left or
    -- right, at the vector's middle.
    local n = vec(-u[2], u[1], 0)
    if opts.direction == 'right' then n = -n end
    local extent = abs(n[1]) * w / 2 + abs(n[2]) * h / 2
    label:move_to(start + d / 2 + n * (extent + 0.1))
  end
  return label
end

--- `get_vector_label` written in (unless `opts.animate` is false) and added.
function VectorScene:label_vector(vector, label, opts)
  opts = opts or {}
  label = self:get_vector_label(vector, label, opts)
  if opts.animate ~= false then self:play(M.Write(label, { run_time = 1 })) end
  self:add(label)
  return label
end
