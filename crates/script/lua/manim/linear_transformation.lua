-- LinearTransformationScene as the Essence of Linear Algebra videos use it
-- (3b1b's once_useful_constructs/vector_space_scene.py), set up on an
-- existing scene: `m.linear_transformation_scene(scene, opts)` adds the
-- planes and basis vectors to `scene` and returns a helper whose methods play
-- into it (VectorScene's too; any other method or field is the scene's).
-- Unlike `m.LinearTransformationScene` (a scene of its own), this keeps the
-- 2016 behaviour: vectors are rebuilt at their new tips, labels made with
-- `add_transformable_label` turn into their "transformed" text, foreground
-- mobjects stay on top, and `apply_transposed_matrix` moves along arcs by
-- the map's mean rotation unless `path_arc` is given.

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local unpack = unpack or table.unpack
local tovec, vec = I.tovec, I.vec
local atan2 = math.atan2 or math.atan

local LTS = setmetatable({}, { __index = I.VectorScene })
I.LinearTransformationHelper = LTS
local helper_mt = { __index = I.scene_helper_index(LTS) }

local function merged(defaults, overrides)
  local out = {}
  for k, v in pairs(defaults) do out[k] = v end
  for k, v in pairs(overrides or {}) do out[k] = v end
  return out
end

--- Sets `scene` up as a LinearTransformationScene: a grey background plane
--- (`include_background_plane`, `background_plane_kwargs`), a blue plane
--- that moves (`include_foreground_plane`, `foreground_plane_kwargs`; one
--- frame width square by default) and i-hat/j-hat (`show_basis_vectors`,
--- `i_hat_color`, `j_hat_color`). Returns the helper: `plane`,
--- `background_plane`, `i_hat`, `j_hat`, `basis_vectors`.
function M.linear_transformation_scene(scene, opts)
  opts = opts or {}
  local s = setmetatable({
    scene = scene, basis_vector_stroke_width = 6,
    background_mobjects = {}, foreground_mobjects = {}, transformable_mobjects = {},
    moving_vectors = {}, transformable_labels = {}, moving_mobjects = {},
    leave_ghost_vectors = opts.leave_ghost_vectors or false,
  }, helper_mt)
  s.background_plane = M.NumberPlane(merged({
    x_range = { -8, 8, 1 }, y_range = { -10, 10, 1 },
    axis_config = { color = M.GREY },
    background_line_style = { stroke_color = M.GREY, stroke_width = 1 },
    faded_line_ratio = 0,
  }, opts.background_plane_kwargs))
  if opts.show_coordinates then s.background_plane:add_coordinates() end
  if opts.include_background_plane ~= false then s:add_background_mobject(s.background_plane) end
  if opts.include_foreground_plane ~= false then
    s.plane = M.NumberPlane(merged({ x_range = { -7, 7, 1 }, y_range = { -7, 7, 1 }, faded_line_ratio = 0 },
      opts.foreground_plane_kwargs))
    s:add_transformable_mobject(s.plane)
  end
  if opts.show_basis_vectors ~= false then
    s.basis_vectors = s:get_basis_vectors(opts.i_hat_color, opts.j_hat_color)
    s.i_hat, s.j_hat = s.basis_vectors[1], s.basis_vectors[2]
    s.moving_vectors[1], s.moving_vectors[2] = s.i_hat, s.j_hat
    scene:add(s.i_hat, s.j_hat)
  end
  return s
end

local function add_special(self, list, mobs)
  for _, mob in ipairs(mobs) do
    local found = false
    for _, m in ipairs(list) do if m == mob then found = true end end
    if not found then
      list[#list + 1] = mob
      self.scene:add(mob)
    end
  end
end

function LTS:add_background_mobject(...) add_special(self, self.background_mobjects, { ... }) return self end

--- Mobjects drawn on top of everything (z index 100) and kept still.
function LTS:add_foreground_mobject(...)
  for _, mob in ipairs({ ... }) do mob:set_z_index(math.max(mob.z_index or 0, 100)) end
  add_special(self, self.foreground_mobjects, { ... })
  return self
end
LTS.add_foreground_mobjects = LTS.add_foreground_mobject

--- Mobjects every transformation deforms point by point.
function LTS:add_transformable_mobject(...) add_special(self, self.transformable_mobjects, { ... }) return self end

--- A mobject that moves (undeformed) to where the map takes its centre, or
--- to `target`'s place.
function LTS:add_moving_mobject(mob, target)
  mob.lts_target = target
  add_special(self, self.moving_mobjects, { mob })
  return self
end

--- Adds a vector (yellow by default) that every transformation moves.
function LTS:add_vector(vector, opts)
  vector = I.VectorScene.add_vector(self, vector, opts)
  self.moving_vectors[#self.moving_vectors + 1] = vector
  return vector
end

--- Writes a vector's coordinates and keeps them in the foreground.
function LTS:write_vector_coordinates(vector, opts)
  local coords = I.VectorScene.write_vector_coordinates(self, vector, opts)
  self:add_foreground_mobject(coords)
  return coords
end

--- Labels `vector` (as `label_vector`); each transformation turns the label
--- into `opts.new_label` (or "L(label)") beside the moved vector.
function LTS:add_transformable_label(vector, label, opts)
  opts = opts or {}
  local label_mob = self:label_vector(vector, label, opts)
  label_mob.lts_target_text = opts.new_label or ((opts.transformation_name or 'L') .. '(' .. label .. ')')
  label_mob.lts_vector = vector
  local kwargs = {}
  for k, v in pairs(opts) do
    if k ~= 'animate' and k ~= 'new_label' and k ~= 'transformation_name' then kwargs[k] = v end
  end
  label_mob.lts_kwargs = kwargs
  self.transformable_labels[#self.transformable_labels + 1] = label_mob
  return label_mob
end

--- A title at the top on a backing, in the foreground.
function LTS:add_title(title, opts)
  opts = opts or {}
  if not I.is_mobject(title) then title = M.TexText(title):scale(opts.scale_factor or 1.5) end
  title:to_edge(M.UP)
  title:add_background_rectangle()
  if opts.animate then self:play(M.Write(title)) end
  self:add_foreground_mobject(title)
  self.title = title
  return self
end

--- The map p -> p * T of a transposed 2x2 (or 3x3) matrix (rows are where
--- the basis vectors land).
function LTS:get_transposed_matrix_transformation(t)
  local t3 = { { 1, 0, 0 }, { 0, 1, 0 }, { 0, 0, 1 } }
  for i = 1, #t do for j = 1, #t[i] do t3[i][j] = t[i][j] end end
  return function(p)
    p = tovec(p)
    return vec(p[1] * t3[1][1] + p[2] * t3[2][1] + p[3] * t3[3][1],
      p[1] * t3[1][2] + p[2] * t3[2][2] + p[3] * t3[3][2],
      p[1] * t3[1][3] + p[2] * t3[2][3] + p[3] * t3[3][3])
  end
end

local function transpose(m)
  local t = {}
  for i = 1, #m[1] do
    t[i] = {}
    for j = 1, #m do t[i][j] = m[j][i] end
  end
  return t
end

local function inverse2(m)
  local a, b, c, d = m[1][1], m[1][2], m[2][1], m[2][2]
  local det = a * d - b * c
  assert(det ~= 0, 'the matrix is singular')
  return { { d / det, -b / det }, { -c / det, a / det } }
end

--- The map of a matrix given rows first (columns are where the basis lands).
function LTS:get_matrix_transformation(matrix)
  return self:get_transposed_matrix_transformation(transpose(matrix))
end

--- Plays `f` on the plane and every transformable mobject (point by point),
--- vectors (rebuilt at their new tips), transformable labels and moving
--- mobjects, with `opts.added_anims`; `run_time` 3, `path_arc`, `rate_func`.
function LTS:apply_function(f, opts)
  opts = opts or {}
  local each = { path_arc = opts.path_arc }
  local anims = {}
  for _, mob in ipairs(self.transformable_mobjects) do
    anims[#anims + 1] = M.ApplyPointwiseFunction(f, mob, each)
  end
  local targets = {}
  for _, v in ipairs(self.moving_vectors) do
    local target = M.Vector(f(v:get_end()), { color = v:get_color(), stroke_width = v.stroke_width })
    targets[v] = target
    if self.leave_ghost_vectors then
      local ghost = v:copy()
      ghost:fade(0.7)
      self.scene:add(ghost)
    end
    anims[#anims + 1] = M.Transform(v, target, each)
  end
  for _, label in ipairs(self.transformable_labels) do
    local v = label.lts_vector
    local moved = targets[v] or M.Vector(f(v:get_end()))
    local target = self:get_vector_label(moved, label.lts_target_text, label.lts_kwargs)
    anims[#anims + 1] = M.Transform(label, target, each)
  end
  for _, mob in ipairs(self.moving_mobjects) do
    local goal = mob.lts_target and mob.lts_target:get_center() or f(mob:get_center())
    anims[#anims + 1] = M.ApplyMethod(mob, function(c) c:move_to(goal) end, each)
  end
  for _, a in ipairs(opts.added_anims or {}) do anims[#anims + 1] = a end
  anims[#anims + 1] = { run_time = opts.run_time or 3, rate_func = opts.rate_func }
  self:play(unpack(anims))
  return self
end

--- Plays a matrix given by where the basis vectors land (rows). Without
--- `opts.path_arc`, points move along arcs of the map's mean rotation.
function LTS:apply_transposed_matrix(t, opts)
  local f = self:get_transposed_matrix_transformation(t)
  opts = merged({}, opts)
  if opts.path_arc == nil then
    local a, b = f(M.RIGHT), f(M.UP)
    opts.path_arc = (atan2(a[2], a[1]) + atan2(b[2], b[1]) - math.pi / 2) / 2
  end
  return self:apply_function(f, opts)
end

--- Plays a matrix given rows first.
function LTS:apply_matrix(matrix, opts) return self:apply_transposed_matrix(transpose(matrix), opts) end

--- Plays the inverse of a 2x2 matrix given rows first.
function LTS:apply_inverse(matrix, opts) return self:apply_matrix(inverse2(matrix), opts) end

--- Plays the inverse of a transposed 2x2 matrix.
function LTS:apply_inverse_transpose(t, opts)
  return self:apply_transposed_matrix(transpose(inverse2(transpose(t))), opts)
end

--- Plays a nonlinear map: the plane's lines get extra points first so they
--- can bend.
function LTS:apply_nonlinear_transformation(f, opts)
  if self.plane then self.plane:prepare_for_nonlinear_transform() end
  return self:apply_function(f, opts)
end
