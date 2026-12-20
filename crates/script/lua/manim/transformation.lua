-- LinearTransformationScene (3b1b's `once_useful_constructs/
-- vector_space_scene.py`, the Essence of Linear Algebra's scene): a fixed
-- background grid, a grid that moves, the basis vectors, and matrices applied
-- to all of them at once. It is a VectorScene (vector_scene.lua).
--
-- `m.LinearTransformationScene(opts)` makes a scene of its own;
-- `scene:setup_linear_transformation(opts)` turns an existing scene into one
-- (chapter ports play every manim Scene class on one shared scene: call it
-- where each LinearTransformationScene class starts).

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local unpack = unpack or table.unpack
local tovec, vec = I.tovec, I.vec
local atan2, PI = math.atan2 or math.atan, math.pi

local LinearTransformationScene = setmetatable({}, { __index = I.VectorScene })
LinearTransformationScene.__index = LinearTransformationScene
I.LinearTransformationScene = LinearTransformationScene

local function merged(defaults, overrides)
  local out = {}
  for k, v in pairs(defaults or {}) do out[k] = v end
  for k, v in pairs(overrides or {}) do out[k] = v end
  return out
end

-- manim's 2016 plane kwargs (`x_radius`, `y_radius`, `secondary_line_ratio`)
-- as NumberPlane options.
local function plane_opts(defaults, kw)
  local out = merged(defaults, kw)
  if out.x_radius then out.x_range = { -math.ceil(out.x_radius), math.ceil(out.x_radius), 1 } end
  if out.y_radius then out.y_range = { -math.ceil(out.y_radius), math.ceil(out.y_radius), 1 } end
  if out.secondary_line_ratio then out.faded_line_ratio = out.secondary_line_ratio end
  out.x_radius, out.y_radius, out.secondary_line_ratio = nil, nil, nil
  return out
end

--- A 2D scene set up as manim's LinearTransformationScene (see
--- `Scene:setup_linear_transformation` for the options, besides the
--- Scene's).
function M.LinearTransformationScene(opts)
  opts = opts or {}
  return M.Scene(opts):setup_linear_transformation(merged(opts, { clear = false }))
end

--- Makes this scene a LinearTransformationScene from now on (manim's
--- `setup`): clears it (unless `opts.clear` is false), then adds a grey
--- background plane (`include_background_plane`, `background_plane_kwargs`,
--- `show_coordinates`), a plane that moves (`include_foreground_plane`,
--- `foreground_plane_kwargs`; one frame width square) and i-hat/j-hat
--- (`show_basis_vectors`, `i_hat_color`, `j_hat_color`,
--- `basis_vector_stroke_width` 6). Plane kwargs also take manim's 2016
--- `x_radius`, `y_radius` and `secondary_line_ratio`. Every list of what
--- moves starts empty; `leave_ghost_vectors`, `t_matrix` ({{3, 0}, {1, 2}}).
--- Can be called again to start the next manim scene; a ZoomedScene keeps
--- its zooming methods. Returns the scene.
function I.Scene:setup_linear_transformation(opts)
  opts = opts or {}
  setmetatable(self, I.scene_class(LinearTransformationScene, getmetatable(self)))
  if opts.clear ~= false then self:clear() end
  self.background_mobjects, self.foreground_mobjects, self.transformable_mobjects = {}, {}, {}
  self.moving_vectors, self.transformable_labels, self.moving_mobjects = {}, {}, {}
  self.leave_ghost_vectors = opts.leave_ghost_vectors or false
  self.basis_vector_stroke_width = opts.basis_vector_stroke_width or 6
  self.t_matrix = opts.t_matrix or { { 3, 0 }, { 1, 2 } }
  self.plane, self.basis_vectors, self.i_hat, self.j_hat, self.square = nil, nil, nil, nil, nil
  local w = math.ceil(M.FRAME_WIDTH / 2)
  -- The background reaches a frame width up and down, for tall canvases.
  self.background_plane = M.NumberPlane(plane_opts({
    x_range = { -w - 1, w + 1, 1 }, y_range = { -2 * w, 2 * w, 1 },
    axis_config = { color = M.GREY },
    background_line_style = { stroke_color = M.GREY, stroke_width = 1 },
    faded_line_ratio = 0,
  }, opts.background_plane_kwargs))
  if opts.show_coordinates then self.background_plane:add_coordinates() end
  if opts.include_background_plane ~= false then self:add_background_mobject(self.background_plane) end
  if opts.include_foreground_plane ~= false then
    self.plane = M.NumberPlane(plane_opts({ x_range = { -w, w, 1 }, y_range = { -w, w, 1 } },
      opts.foreground_plane_kwargs))
    self:add_transformable_mobject(self.plane)
  end
  if opts.show_basis_vectors ~= false then
    self.basis_vectors = self:get_basis_vectors(opts.i_hat_color, opts.j_hat_color)
    self.i_hat, self.j_hat = self.basis_vectors[1], self.basis_vectors[2]
    self.moving_vectors[1], self.moving_vectors[2] = self.i_hat, self.j_hat
    self:add(self.i_hat, self.j_hat)
  end
  return self
end

local function add_special(self, list, mobs)
  for _, mob in ipairs(mobs) do
    local found = false
    for _, m in ipairs(list) do if m == mob then found = true break end end
    if not found then list[#list + 1] = mob end
    self:add(mob)
  end
  return self
end

--- Mobjects drawn under everything (z index -10), kept still.
function LinearTransformationScene:add_background_mobject(...)
  for _, mob in ipairs({ ... }) do mob:set_z_index(-10) end
  return add_special(self, self.background_mobjects, { ... })
end

--- Mobjects drawn over everything (z index 100), which transformations
--- leave alone.
function LinearTransformationScene:add_foreground_mobject(...)
  for _, mob in ipairs({ ... }) do mob:set_z_index(math.max(mob.z_index or 0, 100)) end
  return add_special(self, self.foreground_mobjects, { ... })
end
LinearTransformationScene.add_foreground_mobjects = LinearTransformationScene.add_foreground_mobject

--- Mobjects every applied transformation deforms point by point.
function LinearTransformationScene:add_transformable_mobject(...)
  return add_special(self, self.transformable_mobjects, { ... })
end

--- A mobject (a label) that moves undeformed to where a transformation
--- takes its centre; with `target`, it turns into `target` placed there
--- (manim's moving mobject with a target).
function LinearTransformationScene:add_moving_mobject(mob, target)
  mob.lt_target = target
  return add_special(self, self.moving_mobjects, { mob })
end

--- Stops `mobs` moving with later transformations (they stay drawn).
function LinearTransformationScene:forget(...)
  local gone = {}
  for _, mob in ipairs({ ... }) do gone[mob] = true end
  for _, key in ipairs({ 'transformable_mobjects', 'moving_vectors', 'moving_mobjects', 'transformable_labels',
    'foreground_mobjects' }) do
    local kept = {}
    for _, mob in ipairs(self[key]) do if not gone[mob] then kept[#kept + 1] = mob end end
    self[key] = kept
  end
  return self
end

--- The unit square on i-hat and j-hat (`opts.color` YELLOW, `opacity` 0.3,
--- `stroke_width` 3).
function LinearTransformationScene:get_unit_square(opts)
  opts = opts or {}
  local color = opts.color or M.YELLOW
  local square = M.Rectangle({ width = 1, height = 1, color = color, stroke_width = opts.stroke_width or 3,
    fill_color = color, fill_opacity = opts.opacity or 0.3 })
  square:move_to(M.ORIGIN, M.DL)
  return square
end

--- Adds the unit square (`self.square`) as a transformable mobject under
--- the moving vectors; `opts.animate` draws it in. Returns the scene.
function LinearTransformationScene:add_unit_square(opts)
  opts = opts or {}
  local square = self:get_unit_square(opts)
  if opts.animate then self:play(M.DrawBorderThenFill(square)) end
  self:add_transformable_mobject(square)
  if #self.moving_vectors > 0 then self:add(unpack(self.moving_vectors)) end
  self.square = square
  return self
end

--- Adds a vector (yellow by default; see VectorScene's `add_vector`) that
--- every transformation moves.
function LinearTransformationScene:add_vector(vector, opts)
  vector = I.VectorScene.add_vector(self, vector, merged({ color = M.YELLOW }, opts))
  self.moving_vectors[#self.moving_vectors + 1] = vector
  return vector
end

--- Writes a vector's coordinates and keeps them in the foreground.
function LinearTransformationScene:write_vector_coordinates(vector, opts)
  local coords = I.VectorScene.write_vector_coordinates(self, vector, opts)
  self:add_foreground_mobject(coords)
  return coords
end

--- Labels `vector` (as `label_vector`; `label` is TeX or a Tex mobject);
--- each transformation turns the label into `opts.new_label`, or
--- `<transformation_name>(<label's TeX>)` ("L"), beside the moved vector.
function LinearTransformationScene:add_transformable_label(vector, label, opts)
  opts = opts or {}
  local mob = self:label_vector(vector, label, opts)
  local tex = I.is_mobject(label) and (label.tex_string or '') or label
  mob.lt_target_text = opts.new_label or string.format('%s(%s)', opts.transformation_name or 'L', tex)
  mob.lt_vector = vector
  local kwargs = {}
  for k, v in pairs(opts) do
    if k ~= 'animate' and k ~= 'new_label' and k ~= 'transformation_name' then kwargs[k] = v end
  end
  mob.lt_kwargs = kwargs
  self.transformable_labels[#self.transformable_labels + 1] = mob
  return mob
end

--- manim's `add_title`: `title` (TeX text, or a list of TexText parts,
--- scaled by `opts.scale_factor`, 1.5; or a mobject) at the top edge
--- (`opts.buff`) with a backing, in the foreground; `opts.animate` writes
--- it. Kept as `self.title_mobject` (`self.title` is the scene's name).
--- Returns the scene.
function LinearTransformationScene:add_title(title, opts)
  opts = opts or {}
  if not I.is_mobject(title) then
    if type(title) == 'table' then title = M.TexText(unpack(title)) else title = M.TexText(title) end
    title:scale(opts.scale_factor or 1.5)
  end
  title:to_edge(M.UP, opts.buff)
  title:add_background_rectangle()
  if opts.animate then self:play(M.Write(title)) end
  self:add_foreground_mobject(title)
  self.title_mobject = title
  return self
end

local function transpose(m)
  local t = {}
  for i = 1, #m[1] do
    t[i] = {}
    for j = 1, #m do t[i][j] = m[j][i] end
  end
  return t
end

local function inverse2(m, what)
  local a, b, c, d = m[1][1], m[1][2], m[2][1], m[2][2]
  local det = a * d - b * c
  assert(det ~= 0, (what or 'inverse') .. ': the matrix is singular')
  return { { d / det, -b / det }, { -c / det, a / det } }
end

--- The map `p -> matrix p` of a 2x2 or 3x3 matrix given rows first (its
--- columns are where the basis vectors land). The 2016 eola code's
--- `get_matrix_transformation` took the transposed matrix: use
--- `get_transposed_matrix_transformation` for those.
function LinearTransformationScene:get_matrix_transformation(matrix)
  local m3 = M.matrix3(matrix)
  return function(p)
    p = tovec(p)
    return vec(m3[1][1] * p[1] + m3[1][2] * p[2] + m3[1][3] * p[3],
      m3[2][1] * p[1] + m3[2][2] * p[2] + m3[2][3] * p[3],
      m3[3][1] * p[1] + m3[3][2] * p[2] + m3[3][3] * p[3])
  end
end

--- The map of a matrix given transposed, as manim's eola code writes them
--- (rows are where i-hat and j-hat land).
function LinearTransformationScene:get_transposed_matrix_transformation(t_matrix)
  return self:get_matrix_transformation(transpose(t_matrix))
end

--- The mean angle a matrix (rows first) turns i-hat and j-hat by: manim's
--- default `path_arc` for applied matrices, so a rotation looks like one.
function M.net_rotation(matrix)
  local m3 = M.matrix3(matrix)
  local a = atan2(m3[2][1], m3[1][1])
  local b = atan2(m3[2][2], m3[1][2]) - PI / 2
  -- numpy's angle_of_vector is in (-pi, pi], as atan2.
  return (a + b) / 2
end

--- The inverse of a transposed 2x2 matrix, transposed (manim's
--- `np.linalg.inv(t_matrix.T).T`).
function M.inverse_transpose(t_matrix)
  return inverse2(t_matrix, 'inverse_transpose')
end

--- Plays a matrix given rows first (`opts` as `apply_function`'s). Points
--- move along arcs of the map's mean rotation (`m.net_rotation`) unless
--- `opts.path_arc` is given (0: straight).
function LinearTransformationScene:apply_matrix(matrix, opts)
  opts = merged({}, opts)
  if opts.path_arc == nil then opts.path_arc = M.net_rotation(matrix) end
  return self:apply_function(self:get_matrix_transformation(matrix), opts)
end

--- Plays a matrix given transposed (rows: where i-hat and j-hat land).
function LinearTransformationScene:apply_transposed_matrix(t_matrix, opts)
  return self:apply_matrix(transpose(t_matrix), opts)
end

--- Plays the inverse of a 2x2 matrix given rows first.
function LinearTransformationScene:apply_inverse(matrix, opts)
  return self:apply_matrix(inverse2(matrix, 'apply_inverse'), opts)
end

--- Plays the inverse of `apply_transposed_matrix(t_matrix)`.
function LinearTransformationScene:apply_inverse_transpose(t_matrix, opts)
  return self:apply_transposed_matrix(M.inverse_transpose(t_matrix), opts)
end

--- Plays a nonlinear map: the moving plane gets extra points first so its
--- lines can bend.
function LinearTransformationScene:apply_nonlinear_transformation(f, opts)
  if self.plane then self.plane:prepare_for_nonlinear_transform() end
  return self:apply_function(f, opts)
end

--- manim's `apply_function`: plays `f` (point -> point) on the
--- transformable mobjects (point by point), the moving vectors (rebuilt as
--- arrows from the origin to `f(tip)`), the transformable labels (their new
--- text beside the moved vectors) and the moving mobjects (to `f(centre)`),
--- with `opts.added_anims`. `run_time` 3 (0 jumps there), `rate_func`,
--- `path_arc`; `opts.nonlinear` prepares every transformable mobject to
--- bend.
function LinearTransformationScene:apply_function(f, opts)
  opts = opts or {}
  local arc = opts.path_arc
  local each = { path_arc = arc ~= 0 and arc or nil }
  local anims = {}
  for _, mob in ipairs(self.transformable_mobjects) do
    if opts.nonlinear then mob:prepare_for_nonlinear_transform() end
    anims[#anims + 1] = M.ApplyPointwiseFunction(f, mob, each)
  end
  local targets = {}
  for _, v in ipairs(self.moving_vectors) do
    if self.leave_ghost_vectors then
      local ghost = v:copy()
      ghost:fade(0.7)
      self:add(ghost)
    end
    local target = M.Vector(f(v:get_end()), { color = v:get_color(), stroke_width = v.stroke_width,
      tip_length = v.tip_length })
    targets[v] = target
    anims[#anims + 1] = M.Transform(v, target, each)
  end
  for _, label in ipairs(self.transformable_labels) do
    local v = label.lt_vector
    local moved = targets[v] or M.Vector(f(v:get_end()))
    local target = self:get_vector_label(moved, label.lt_target_text, label.lt_kwargs)
    anims[#anims + 1] = M.Transform(label, target, each)
  end
  for _, mob in ipairs(self.moving_mobjects) do
    local goal = f(mob:get_center())
    if mob.lt_target then
      mob.lt_target:move_to(goal)
      anims[#anims + 1] = M.Transform(mob, mob.lt_target, each)
    else
      anims[#anims + 1] = M.ApplyMethod(mob, function(c) c:move_to(goal) end, each)
    end
  end
  for _, a in ipairs(opts.added_anims or {}) do anims[#anims + 1] = a end
  local run_time = opts.run_time or 3
  if run_time == 0 then
    for _, a in ipairs(anims) do
      a:_begin(self)
      I.finish_animation(a, self)
    end
    self:_checkpoint()
    return self
  end
  anims[#anims + 1] = { run_time = run_time, rate_func = opts.rate_func }
  self:play(unpack(anims))
  return self
end
