-- LinearTransformationScene: a fixed background grid, a grid that moves,
-- the basis vectors, and matrices applied to all of them at once.

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local unpack = unpack or table.unpack
local tovec, vec = I.tovec, I.vec

local Scene = I.Scene
local LinearTransformationScene = setmetatable({}, { __index = Scene })
LinearTransformationScene.__index = LinearTransformationScene
I.LinearTransformationScene = LinearTransformationScene

local function merged(defaults, overrides)
  local out = {}
  for k, v in pairs(defaults) do out[k] = v end
  for k, v in pairs(overrides or {}) do out[k] = v end
  return out
end

--- A 2D scene set up as in manim's LinearTransformationScene: a faint
--- background plane, a moving foreground plane and i-hat (green) and j-hat
--- (red). Options (besides the Scene's): `include_background_plane`,
--- `include_foreground_plane`, `show_basis_vectors` (all true),
--- `show_coordinates`, `background_plane_kwargs`, `foreground_plane_kwargs`,
--- `i_hat_color`, `j_hat_color`, `leave_ghost_vectors`.
function M.LinearTransformationScene(opts)
  opts = opts or {}
  return I.setup_linear_transformation(M.Scene(opts), opts)
end

--- Turns scene `s` into a LinearTransformationScene in place (planes, basis
--- vectors, empty lists of what moves) and returns it.
function I.setup_linear_transformation(s, opts)
  opts = opts or {}
  setmetatable(s, LinearTransformationScene)
  s.transformable_mobjects, s.moving_mobjects, s.moving_vectors = {}, {}, {}
  s.transformable_labels = {}
  s.leave_ghost_vectors = opts.leave_ghost_vectors or false
  -- Grids twice the frame, so sheared and rotated ones still fill it.
  local range_x = { -math.ceil(s.frame_width), math.ceil(s.frame_width), 1 }
  local range_y = { -math.ceil(s.frame_height), math.ceil(s.frame_height), 1 }
  if opts.include_background_plane ~= false then
    s.background_plane = M.NumberPlane(merged({
      x_range = range_x, y_range = range_y,
      axis_config = { color = M.GREY },
      background_line_style = { stroke_color = M.GREY, stroke_width = 1 },
      faded_line_ratio = 0,
    }, opts.background_plane_kwargs))
    if opts.show_coordinates then s.background_plane:add_coordinates() end
    s:add(s.background_plane)
  end
  if opts.include_foreground_plane ~= false then
    s.plane = M.NumberPlane(merged({ x_range = range_x, y_range = range_y }, opts.foreground_plane_kwargs))
    s:add_transformable_mobject(s.plane)
  end
  if opts.show_basis_vectors ~= false then
    s.i_hat = s:add_vector({ 1, 0 }, { color = opts.i_hat_color or M.GREEN_C, animate = false })
    s.j_hat = s:add_vector({ 0, 1 }, { color = opts.j_hat_color or M.RED_C, animate = false })
    s.basis_vectors = M.VGroup(s.i_hat, s.j_hat)
  end
  return s
end

--- Adds mobjects that every applied matrix deforms.
function LinearTransformationScene:add_transformable_mobject(...)
  for _, mob in ipairs({ ... }) do
    self.transformable_mobjects[#self.transformable_mobjects + 1] = mob
    self:add(mob)
  end
  return self
end

--- Adds mobjects (labels) that move with the plane without deforming: each
--- moves to where the transformation takes its centre, or to `target`'s
--- place when given.
function LinearTransformationScene:add_moving_mobject(mob, target)
  self.moving_mobjects[#self.moving_mobjects + 1] = { mob = mob, target = target }
  self:add(mob)
  return self
end

--- A vector from the origin to `coords` on the plane (yellow).
function LinearTransformationScene:get_vector(coords, opts)
  opts = opts or {}
  return M.Vector(tovec(coords), { color = opts.color or M.YELLOW, stroke_width = opts.stroke_width })
end

--- Adds a vector (an Arrow, or coordinates) that moves with the plane,
--- growing it in unless `opts.animate` is false, and returns it.
function LinearTransformationScene:add_vector(vector, opts)
  opts = opts or {}
  if not I.is_mobject(vector) then vector = self:get_vector(vector, opts) end
  if opts.animate == false then
    self:add(vector)
  else
    self:play(M.GrowArrow(vector), { run_time = opts.run_time })
  end
  self.moving_vectors[#self.moving_vectors + 1] = vector
  return vector
end

--- Every mobject a transformation moves, as one list.
function LinearTransformationScene:_moved()
  local list = {}
  for _, mob in ipairs(self.transformable_mobjects) do list[#list + 1] = mob end
  for _, mob in ipairs(self.moving_vectors) do list[#list + 1] = mob end
  return list
end

--- Plays the transformation `f(point) -> point` on the plane, the vectors and
--- every transformable and moving mobject, with `opts.added_anims`.
--- `opts.run_time` is 3 seconds by default.
function LinearTransformationScene:apply_function(f, opts)
  opts = opts or {}
  local anims = {}
  local moved = self:_moved()
  if self.leave_ghost_vectors then
    for _, v in ipairs(self.moving_vectors) do
      local ghost = v:copy()
      ghost:fade(0.7)
      self:add(ghost)
    end
  end
  local arc = { path_arc = opts.path_arc }
  for _, mob in ipairs(moved) do
    if not opts.linear then mob:prepare_for_nonlinear_transform() end
    anims[#anims + 1] = M.ApplyPointwiseFunction(f, mob, arc)
  end
  -- Moving mobjects go to where `f` takes their centre; one with a target
  -- turns into the target placed there (manim's MoveToTarget).
  for _, entry in ipairs(self.moving_mobjects) do
    local mob = entry.mob
    local goal = f(mob:get_center())
    if entry.target then
      entry.target:move_to(goal)
      anims[#anims + 1] = M.Transform(mob, entry.target, arc)
    else
      anims[#anims + 1] = M.ApplyMethod(mob, function(c) c:move_to(goal) end, arc)
    end
  end
  for _, entry in ipairs(self.transformable_labels or {}) do
    local goal = I.label_place(entry, f(entry.vector:get_end()))
    anims[#anims + 1] = M.ApplyMethod(entry.label, function(c) c:move_to(goal) end, arc)
  end
  for _, a in ipairs(opts.added_anims or {}) do anims[#anims + 1] = a end
  anims[#anims + 1] = { run_time = opts.run_time or 3, rate_func = opts.rate_func }
  self:play(unpack(anims))
  return self
end

--- Applies a 2x2 (or 3x3) matrix, rows first, as a linear map. Points move
--- along arcs of the map's mean rotation of i-hat and j-hat (manim's
--- default `path_arc`) unless `opts.path_arc` is given.
function LinearTransformationScene:apply_matrix(matrix, opts)
  local m3 = M.matrix3(matrix)
  opts = merged({ linear = true }, opts)
  if opts.path_arc == nil then opts.path_arc = M.net_rotation(matrix) end
  return self:apply_function(function(p)
    p = tovec(p)
    return vec(m3[1][1] * p[1] + m3[1][2] * p[2] + m3[1][3] * p[3],
      m3[2][1] * p[1] + m3[2][2] * p[2] + m3[2][3] * p[3],
      m3[3][1] * p[1] + m3[3][2] * p[2] + m3[3][3] * p[3])
  end, opts)
end

--- Applies the inverse of a 2x2 matrix.
function LinearTransformationScene:apply_inverse(matrix, opts)
  local a, b, c, d = matrix[1][1], matrix[1][2], matrix[2][1], matrix[2][2]
  local det = a * d - b * c
  assert(det ~= 0, 'apply_inverse: the matrix is singular')
  return self:apply_matrix({ { d / det, -b / det }, { -c / det, a / det } }, opts)
end

--- Applies the transpose of a 2x2 matrix.
function LinearTransformationScene:apply_transposed_matrix(matrix, opts)
  return self:apply_matrix({ { matrix[1][1], matrix[2][1] }, { matrix[1][2], matrix[2][2] } }, opts)
end
