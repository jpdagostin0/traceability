-- LinearTransformationScene as staging inside a shared scene (the Essence
-- of Linear Algebra ports, _2016/eola): planes, basis vectors, transformable
-- labels, foreground mobjects and matrices applied with manim's path arcs,
-- plus `vector_coordinate_label`.
--
-- `m.LinearTransformationScene(scene, opts)` (a scene as first argument)
-- returns a staging object that plays into `scene`, as `m.TeacherStudents`
-- and `m.PiCreatureScene` do, so one chapter scene can hold many manim
-- LinearTransformationScene classes in a row. `m.LinearTransformationScene(opts)`
-- still builds a scene of its own (transformation.lua).

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local unpack = unpack or table.unpack
local tovec, vec = I.tovec, I.vec
local atan2, floor, PI = math.atan2 or math.atan, math.floor, math.pi

M.X_COLOR, M.Y_COLOR, M.Z_COLOR = M.GREEN_C, M.RED_C, M.BLUE_D
M.VECTOR_LABEL_SCALE_FACTOR = 0.8

local function merged(defaults, overrides)
  local out = {}
  for k, v in pairs(defaults or {}) do out[k] = v end
  for k, v in pairs(overrides or {}) do out[k] = v end
  return out
end

local function round(x) return floor(x + 0.5) end

--- manim's vector_coordinate_label: a column matrix of the vector's end
--- coordinates (rounded unless `integer_labels` is false) at 0.8 scale,
--- beside the tip (right of it for vectors pointing right), with a
--- BackgroundRectangle behind it (`label.rect`, first submobject).
function M.vector_coordinate_label(vector, opts)
  opts = opts or {}
  local e = vector:get_end()
  local x, y = e[1], e[2]
  if opts.integer_labels ~= false then x, y = round(x), round(y) end
  local label = M.Matrix({ x, y }, { add_background_rectangles_to_entries = true })
  label:scale(M.VECTOR_LABEL_SCALE_FACTOR)
  local buff = M.DEFAULT_MOBJECT_TO_MOBJECT_BUFF
  if e[1] >= 0 then
    label:shift(vec(e[1], e[2], 0) - (label:get_left() - vec(buff, 0, 0)))
  else
    label:shift(vec(e[1], e[2], 0) - (label:get_right() + vec(buff, 0, 0)))
  end
  if opts.color then label:set_color(opts.color) end
  label.rect = M.BackgroundRectangle(label)
  label:add_to_back(label.rect)
  return label
end

local Stage = {}
Stage.__index = Stage
I.LinearTransformationStage = Stage

local function is_scene(x)
  return type(x) == 'table' and type(x.play) == 'function' and type(x.mobjects) == 'table'
end

local plain = M.LinearTransformationScene

--- `m.LinearTransformationScene(scene, opts)`: the staging for `scene`
--- (see the file comment); `m.LinearTransformationScene(opts)`: a scene.
--- Staging options, as manim's CONFIG: `include_background_plane`,
--- `include_foreground_plane`, `show_basis_vectors` (true),
--- `show_coordinates` (false), `foreground_plane_kwargs` (manim's
--- `x_radius`/`y_radius`/`secondary_line_ratio` work too),
--- `background_plane_kwargs`, `basis_vector_stroke_width` (6),
--- `i_hat_color`, `j_hat_color`, `leave_ghost_vectors`, `setup = false` to
--- skip adding everything now (call `:setup()` later).
function M.LinearTransformationScene(scene, opts)
  if not is_scene(scene) then return plain(scene) end
  local s = setmetatable({ scene = scene, cfg = opts or {} }, Stage)
  if s.cfg.setup ~= false then s:setup() end
  return s
end

--- manim's 2016 plane kwargs (`x_radius`, `y_radius`, `secondary_line_ratio`)
--- as NumberPlane options.
local function plane_opts(defaults, kw)
  local out = merged(defaults, kw)
  if out.x_radius then out.x_range = { -math.ceil(out.x_radius), math.ceil(out.x_radius), 1 } end
  if out.y_radius then out.y_range = { -math.ceil(out.y_radius), math.ceil(out.y_radius), 1 } end
  if out.secondary_line_ratio then out.faded_line_ratio = out.secondary_line_ratio end
  out.x_radius, out.y_radius, out.secondary_line_ratio = nil, nil, nil
  return out
end

--- (Re)builds the planes and basis vectors and adds them to the scene, as
--- manim's `setup`; every list (transformable, moving, foreground) starts
--- empty. Returns the staging.
function Stage:setup()
  local cfg = self.cfg
  self.background_mobjects, self.foreground_mobjects = {}, {}
  self.transformable_mobjects, self.moving_vectors = {}, {}
  self.transformable_labels, self.moving_mobjects = {}, {}
  self.leave_ghost_vectors = cfg.leave_ghost_vectors or false
  local w = M.FRAME_WIDTH / 2
  self.background_plane = M.NumberPlane(plane_opts({
    x_range = { -math.ceil(w) - 1, math.ceil(w) + 1, 1 },
    y_range = { -math.ceil(w) - 1, math.ceil(w) + 1, 1 },
    axis_config = { color = M.GREY },
    background_line_style = { stroke_color = M.GREY, stroke_width = 1 },
    faded_line_ratio = 0,
  }, cfg.background_plane_kwargs))
  if cfg.show_coordinates then self.background_plane:add_coordinates() end
  if cfg.include_background_plane ~= false then self:add_background_mobject(self.background_plane) end
  if cfg.include_foreground_plane ~= false then
    self.plane = M.NumberPlane(plane_opts({
      x_range = { -math.ceil(w), math.ceil(w), 1 },
      y_range = { -math.ceil(w), math.ceil(w), 1 },
      faded_line_ratio = 1,
    }, cfg.foreground_plane_kwargs))
    self:add_transformable_mobject(self.plane)
  end
  if cfg.show_basis_vectors ~= false then
    local sw = cfg.basis_vector_stroke_width or 6
    self.i_hat = M.Vector({ 1, 0 }, { color = cfg.i_hat_color or M.X_COLOR, stroke_width = sw })
    self.j_hat = M.Vector({ 0, 1 }, { color = cfg.j_hat_color or M.Y_COLOR, stroke_width = sw })
    self.basis_vectors = M.VGroup(self.i_hat, self.j_hat)
    self.moving_vectors[1], self.moving_vectors[2] = self.i_hat, self.j_hat
    self.scene:add(self.i_hat, self.j_hat)
  end
  return self
end

function Stage:play(...) self.scene:play(...) return self end
function Stage:wait(t) self.scene:wait(t) return self end
function Stage:add(...) self.scene:add(...) return self end
function Stage:remove(...) self.scene:remove(...) return self end

local function add_special(self, list, ...)
  for _, mob in ipairs({ ... }) do
    local found = false
    for _, m in ipairs(list) do if m == mob then found = true break end end
    if not found then list[#list + 1] = mob end
    self.scene:add(mob)
  end
  return self
end

--- Mobjects drawn under everything (the background plane).
function Stage:add_background_mobject(...)
  for _, mob in ipairs({ ... }) do mob:set_z_index(-10) end
  return add_special(self, self.background_mobjects, ...)
end

--- Mobjects drawn over everything, which transformations leave alone.
function Stage:add_foreground_mobject(...)
  for _, mob in ipairs({ ... }) do mob:set_z_index(100) end
  return add_special(self, self.foreground_mobjects, ...)
end
Stage.add_foreground_mobjects = Stage.add_foreground_mobject

--- Mobjects every applied transformation deforms.
function Stage:add_transformable_mobject(...)
  return add_special(self, self.transformable_mobjects, ...)
end

--- A mobject (a label) that moves to where the transformation takes its
--- centre (or to `target`'s centre) without deforming.
function Stage:add_moving_mobject(mob, target)
  mob.lt_target = target
  return add_special(self, self.moving_mobjects, mob)
end

--- Stops `mobs` moving with later transformations (they stay in the scene).
function Stage:forget(...)
  local gone = {}
  for _, mob in ipairs({ ... }) do gone[mob] = true end
  for _, key in ipairs({ 'transformable_mobjects', 'moving_vectors', 'moving_mobjects', 'transformable_labels', 'foreground_mobjects' }) do
    local kept = {}
    for _, mob in ipairs(self[key]) do if not gone[mob] then kept[#kept + 1] = mob end end
    self[key] = kept
  end
  return self
end

--- The unit square on the moving plane (yellow, 0.3 fill).
function Stage:get_unit_square(opts)
  opts = opts or {}
  local color = opts.color or M.YELLOW
  local sq = M.Rectangle({ width = 1, height = 1, color = color, stroke_width = opts.stroke_width or 3,
    fill_color = color, fill_opacity = opts.opacity or 0.3 })
  sq:move_to(M.ORIGIN, M.DL)
  return sq
end

function Stage:add_unit_square(opts)
  opts = opts or {}
  local sq = self:get_unit_square(opts)
  if opts.animate then self.scene:play(M.DrawBorderThenFill(sq)) end
  self:add_transformable_mobject(sq)
  self.scene:add(unpack(self.moving_vectors))
  self.square = sq
  return self
end

--- A vector (yellow by default) that moves with the plane; grown in unless
--- `opts.animate` is false.
function Stage:add_vector(vector, opts)
  opts = opts or {}
  if not I.is_mobject(vector) then
    vector = M.Vector(tovec(vector), { color = opts.color or M.YELLOW, stroke_width = opts.stroke_width })
  end
  if opts.animate ~= false then
    self.scene:play(M.GrowArrow(vector), { run_time = opts.run_time })
  end
  self.scene:add(vector)
  self.moving_vectors[#self.moving_vectors + 1] = vector
  return vector
end

--- manim's get_vector_label: TeX `label` (one letter becomes a bold
--- vector) beside the vector's middle, on its left (`direction = 'left'`)
--- or right, or `at_tip`; backing rectangle; `label_scale_factor` 0.8.
function Stage:get_vector_label(vector, label, opts)
  opts = opts or {}
  if not I.is_mobject(label) then
    if #label == 1 then label = '\\vec{\\textbf{' .. label .. '}}' end
    label = M.Tex(label)
    label:set_color(opts.color or vector:get_color())
  end
  label:scale(opts.label_scale_factor or M.VECTOR_LABEL_SCALE_FACTOR)
  label:add_background_rectangle()
  local s, e = vector:get_start(), vector:get_end()
  local d = e - s
  if opts.at_tip then
    label:next_to(e, M.normalize(d), M.SMALL_BUFF)
  else
    local angle = atan2(d[2], d[1])
    if not opts.rotate then label:rotate(-angle, { about_point = M.ORIGIN }) end
    if (opts.direction or 'left') == 'left' then
      label:shift(-label:get_bottom() + M.UP * 0.1)
    else
      label:shift(-label:get_top() + M.DOWN * 0.1)
    end
    label:rotate(angle, { about_point = M.ORIGIN })
    label:shift(d / 2)
  end
  return label
end

function Stage:label_vector(vector, label, opts)
  opts = opts or {}
  local mob = self:get_vector_label(vector, label, opts)
  if opts.animate ~= false then self.scene:play(M.Write(mob, { run_time = 1 })) end
  self.scene:add(mob)
  return mob
end

--- A label that follows `vector` through transformations, becoming
--- `new_label` (or `L(label)` with `transformation_name`) on the way.
function Stage:add_transformable_label(vector, label, opts)
  opts = opts or {}
  local mob = self:label_vector(vector, label, opts)
  mob.lt_target_text = opts.new_label or string.format('%s(%s)', opts.transformation_name or 'L', label)
  mob.lt_vector = vector
  mob.lt_opts = merged(opts, { animate = false })
  self.transformable_labels[#self.transformable_labels + 1] = mob
  return mob
end

--- Writes the vector's coordinates beside its tip (a foreground mobject).
function Stage:write_vector_coordinates(vector, opts)
  local coords = M.vector_coordinate_label(vector, opts)
  self.scene:play(M.Write(coords))
  self:add_foreground_mobject(coords)
  return coords
end

--- A title (TeX text at `scale_factor` 1.5, or a mobject) at the top with a
--- backing, in the foreground; written with `animate`.
function Stage:add_title(title, opts)
  opts = opts or {}
  if not I.is_mobject(title) then title = M.TexText(title):scale(opts.scale_factor or 1.5) end
  title:to_edge(M.UP)
  title:add_background_rectangle()
  if opts.animate then self.scene:play(M.Write(title)) end
  self:add_foreground_mobject(title)
  self.title = title
  return self
end

--- `p -> matrix p` for a 2x2 (3x3) matrix given rows first.
function Stage:get_matrix_transformation(matrix)
  local m3 = M.matrix3(matrix)
  return function(p)
    p = tovec(p)
    return vec(m3[1][1] * p[1] + m3[1][2] * p[2] + m3[1][3] * p[3],
      m3[2][1] * p[1] + m3[2][2] * p[2] + m3[2][3] * p[3],
      m3[3][1] * p[1] + m3[3][2] * p[2] + m3[3][3] * p[3])
  end
end

local function transpose(t) return { { t[1][1], t[2][1] }, { t[1][2], t[2][2] } } end

--- manim's transposed form: rows are where i-hat and j-hat land.
function Stage:get_transposed_matrix_transformation(t)
  return self:get_matrix_transformation(transpose(t))
end

local function angle_of(v) return atan2(v[2], v[1]) end

--- Applies a matrix given as manim's transposed matrix (rows = columns of
--- the real matrix). Points travel along arcs of the map's mean rotation
--- (`opts.path_arc` overrides), as in manim.
function Stage:apply_transposed_matrix(t, opts)
  opts = merged({}, opts)
  local f = self:get_transposed_matrix_transformation(t)
  if opts.path_arc == nil then
    local a = angle_of(f(M.RIGHT))
    local b = angle_of(f(M.UP)) - PI / 2
    -- numpy's angle_of_vector is in (-pi, pi], as here.
    opts.path_arc = (a + b) / 2
  end
  return self:apply_function(f, opts)
end

function Stage:apply_matrix(matrix, opts)
  return self:apply_transposed_matrix(transpose(matrix), opts)
end

function Stage:apply_inverse(matrix, opts)
  local a, b, c, d = matrix[1][1], matrix[1][2], matrix[2][1], matrix[2][2]
  local det = a * d - b * c
  assert(det ~= 0, 'apply_inverse: the matrix is singular')
  return self:apply_matrix({ { d / det, -b / det }, { -c / det, a / det } }, opts)
end

function Stage:apply_inverse_transpose(t, opts)
  local a, b, c, d = t[1][1], t[1][2], t[2][1], t[2][2]
  local det = a * d - b * c
  assert(det ~= 0, 'apply_inverse_transpose: the matrix is singular')
  return self:apply_transposed_matrix({ { d / det, -b / det }, { -c / det, a / det } }, opts)
end

function Stage:apply_nonlinear_transformation(f, opts)
  if self.plane then self.plane:prepare_for_nonlinear_transform() end
  return self:apply_function(f, merged({ nonlinear = true }, opts))
end

--- Plays `f` on the transformable mobjects, the moving vectors (rebuilt as
--- arrows to `f(end)`), the transformable labels and the moving mobjects,
--- over `run_time` (3; 0 jumps), with `added_anims`, `path_arc`, `rate_func`.
function Stage:apply_function(f, opts)
  opts = opts or {}
  local arc = opts.path_arc
  local anim_opts = { path_arc = arc ~= 0 and arc or nil }
  local anims = {}
  for _, mob in ipairs(self.transformable_mobjects) do
    if opts.nonlinear then mob:prepare_for_nonlinear_transform() end
    anims[#anims + 1] = M.ApplyPointwiseFunction(f, mob, anim_opts)
  end
  local targets = {}
  for _, v in ipairs(self.moving_vectors) do
    if self.leave_ghost_vectors then
      local ghost = v:copy()
      ghost:fade(0.7)
      self.scene:add(ghost)
    end
    local target = v:copy()
    target:put_start_and_end_on(f(v:get_start()), f(v:get_end()))
    targets[v] = target
    anims[#anims + 1] = M.Transform(v, target, anim_opts)
  end
  for _, l in ipairs(self.transformable_labels) do
    local moved = l.lt_vector:copy()
    moved:put_start_and_end_on(f(l.lt_vector:get_start()), f(l.lt_vector:get_end()))
    local new = self:get_vector_label(moved, l.lt_target_text, l.lt_opts)
    anims[#anims + 1] = M.Transform(l, new, anim_opts)
  end
  for _, mob in ipairs(self.moving_mobjects) do
    local goal = mob.lt_target and mob.lt_target:get_center() or f(mob:get_center())
    anims[#anims + 1] = M.ApplyMethod(mob, function(c) c:move_to(goal) end, anim_opts)
  end
  for _, a in ipairs(opts.added_anims or {}) do anims[#anims + 1] = a end
  local run_time = opts.run_time or 3
  if run_time == 0 then
    for _, a in ipairs(anims) do
      -- Jump: build each target and copy it over.
      a:_begin(self.scene)
      a:_finish(self.scene)
    end
    self.scene:_checkpoint()
    return self
  end
  anims[#anims + 1] = { run_time = run_time, rate_func = opts.rate_func }
  self.scene:play(unpack(anims))
  return self
end
