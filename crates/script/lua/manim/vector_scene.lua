-- VectorScene (3b1b's once_useful_constructs/vector_space_scene.py, used by
-- the Essence of Linear Algebra videos) set up on an existing scene, so a
-- port that plays every Scene class on one shared `m.Scene()` can use its
-- methods: `m.vector_scene(scene)` returns a helper whose methods (grids,
-- vectors, vector labels, coordinate labels) play into `scene`; any other
-- method or field is the scene's.

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local tovec, vec = I.tovec, I.vec
local atan2 = math.atan2 or math.atan

M.X_COLOR, M.Y_COLOR, M.Z_COLOR = M.GREEN_C, M.RED_C, M.BLUE_D
M.VECTOR_LABEL_SCALE_FACTOR = 0.8

local VectorScene = {}
I.VectorScene = VectorScene

--- An `__index` resolving `class` methods first, then the scene's methods
--- (bound to the scene) and fields.
function I.scene_helper_index(class)
  return function(self, k)
    local v = class[k]
    if v ~= nil then return v end
    local scene = rawget(self, 'scene')
    local sv = scene[k]
    if type(sv) == 'function' then
      return function(first, ...)
        if first == self then return sv(scene, ...) end
        return sv(first, ...)
      end
    end
    return sv
  end
end

local helper_mt = { __index = I.scene_helper_index(VectorScene) }

--- manim's VectorScene methods on `scene`: `add_plane`, `add_axes`,
--- `lock_in_faded_grid`, `add_vector`, `get_basis_vectors`,
--- `get_vector_label`, `label_vector`, `write_vector_coordinates`.
function M.vector_scene(scene)
  return setmetatable({ scene = scene, basis_vector_stroke_width = 6 }, helper_mt)
end

--- A NumberPlane (`opts` as for it), shown at once or created when `animate`.
function VectorScene:add_plane(animate, opts)
  local plane = M.NumberPlane(opts)
  if animate then self:play(M.Create(plane, { lag_ratio = 0.5 })) end
  self:add(plane)
  return plane
end

--- White x and y axes across the frame (the plane's, without grid lines).
function VectorScene:add_axes(animate, color)
  local axes = M.Axes({ x_range = { -8, 8, 1 }, y_range = { -5, 5, 1 },
    axis_config = { include_tip = false, color = color or M.WHITE, stroke_width = 2 } })
  if animate then self:play(M.Create(axes)) end
  self:add(axes)
  return axes
end

--- A dimmed plane with dimmed axes, kept still behind everything.
function VectorScene:lock_in_faded_grid(dimness, axes_dimness)
  local plane = M.NumberPlane({ x_range = { -8, 8, 1 }, y_range = { -10, 10, 1 } })
  plane:fade(dimness or 0.7)
  local axes = self:add_axes(false)
  axes:fade(axes_dimness or 0.5)
  self:add(plane, axes)
  return plane, axes
end

--- A vector from the origin to `coords`.
function VectorScene:get_vector(coords, opts)
  opts = opts or {}
  return M.Vector(tovec(coords), { color = opts.color or M.YELLOW, stroke_width = opts.stroke_width })
end

--- Adds a vector (an arrow, or coordinates; yellow by default), growing it
--- in unless `opts.animate` is false.
function VectorScene:add_vector(vector, opts)
  opts = opts or {}
  if not I.is_mobject(vector) then vector = self:get_vector(vector, opts) end
  if opts.animate ~= false then self:play(M.GrowArrow(vector), { run_time = opts.run_time }) end
  self:add(vector)
  return vector
end

--- i-hat and j-hat as a VGroup.
function VectorScene:get_basis_vectors(i_hat_color, j_hat_color)
  return M.VGroup(
    M.Vector({ 1, 0 }, { color = i_hat_color or M.X_COLOR, stroke_width = self.basis_vector_stroke_width }),
    M.Vector({ 0, 1 }, { color = j_hat_color or M.Y_COLOR, stroke_width = self.basis_vector_stroke_width }))
end

--- Labels for i-hat and j-hat beside the basis vectors.
function VectorScene:get_basis_vector_labels(opts)
  local basis = self:get_basis_vectors()
  local function label(v, tex, color)
    local o = { color = color, label_scale_factor = 1 }
    for k, val in pairs(opts or {}) do o[k] = val end
    return self:get_vector_label(v, tex, o)
  end
  return M.VGroup(label(basis[1], '\\hat{\\imath}', M.X_COLOR), label(basis[2], '\\hat{\\jmath}', M.Y_COLOR))
end

--- A label for `vector` on a backing, as manim's `get_vector_label`: beside
--- its middle (`direction` 'left' or 'right' of it), or past its tip with
--- `at_tip`. A one-letter `label` becomes a bold vector name. `opts.color`
--- (the vector's), `label_scale_factor` (0.8), `rotate` (follow the vector).
function VectorScene:get_vector_label(vector, label, opts)
  opts = opts or {}
  if not I.is_mobject(label) then
    if #label == 1 then label = '\\vec{\\textbf{' .. label .. '}}' end
    label = M.Tex(label, { color = opts.color or vector:get_color() })
  end
  label:scale(opts.label_scale_factor or M.VECTOR_LABEL_SCALE_FACTOR)
  label:add_background_rectangle()
  local v = vector:get_vector()
  if opts.at_tip then
    local n = math.sqrt(v[1] * v[1] + v[2] * v[2])
    label:next_to(vector:get_end(), vec(v[1] / n, v[2] / n, 0), M.SMALL_BUFF)
  else
    local angle = atan2(v[2], v[1])
    label:move_to(M.ORIGIN)
    if not opts.rotate then label:rotate(-angle, { about_point = M.ORIGIN }) end
    if (opts.direction or 'left') == 'left' then
      label:shift(vec(0, 0.1, 0) - label:get_bottom())
    else
      label:shift(vec(0, -0.1, 0) - label:get_top())
    end
    label:rotate(angle, { about_point = M.ORIGIN })
    label:shift(v / 2 + vector:get_start())
  end
  return label
end

--- Adds a vector label (written in a 1 s play unless `opts.animate` is false).
function VectorScene:label_vector(vector, label, opts)
  opts = opts or {}
  label = self:get_vector_label(vector, label, opts)
  if opts.animate ~= false then self:play(M.Write(label, { run_time = 1 })) end
  self:add(label)
  return label
end

--- Writes the vector's coordinates beside its tip (`M.vector_coordinate_label`).
function VectorScene:write_vector_coordinates(vector, opts)
  local coords = M.vector_coordinate_label(vector, opts)
  self:play(M.Write(coords))
  return coords
end

--- manim's `vector_coordinate_label`: a column Matrix of the vector's
--- (rounded, unless `integer_labels` is false) coordinates beside its tip,
--- scaled 0.8, in `opts.color`.
function M.vector_coordinate_label(vector, opts)
  opts = opts or {}
  local e = vector:get_end()
  local coords = {}
  for i = 1, opts.n_dim or 2 do
    local x = e[i]
    if opts.integer_labels ~= false then x = math.floor(x + 0.5) end
    if x == 0 then x = 0 end
    coords[i] = x
  end
  local label = M.Matrix(coords)
  label:scale(M.VECTOR_LABEL_SCALE_FACTOR)
  local buff = M.DEFAULT_MOBJECT_TO_MOBJECT_BUFF
  if e[1] >= 0 then
    label:shift(e - label:get_left() + vec(buff, 0, 0))
  else
    label:shift(e - label:get_right() - vec(buff, 0, 0))
  end
  if opts.color then label:set_color(opts.color) end
  return label
end
