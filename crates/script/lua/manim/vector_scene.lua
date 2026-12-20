-- VectorScene: the Essence of Linear Algebra's scene of arrows on a plane
-- (3b1b's `once_useful_constructs/vector_space_scene.py`): planes and axes,
-- vectors with labels, coordinates read off a vector and drawn from
-- coordinates, and ghost movements; plus `vector_coordinate_label` and the
-- series' X/Y/Z colours. LinearTransformationScene (transformation.lua)
-- inherits these methods, as in manim.
--
-- `m.VectorScene(opts)` makes a scene of its own; `scene:setup_vector_scene()`
-- gives an existing scene the methods (chapter ports play every manim Scene
-- class on one shared scene).

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local unpack = unpack or table.unpack
local abs, floor = math.abs, math.floor
local atan2 = math.atan2 or math.atan
local tovec, vec, normalize = I.tovec, I.vec, I.normalize

M.X_COLOR, M.Y_COLOR, M.Z_COLOR = M.GREEN_C, M.RED_C, M.BLUE_D
M.VECTOR_LABEL_SCALE_FACTOR = 0.8

local function sign(x)
  if x > 0 then return 1 elseif x < 0 then return -1 end
  return 0
end

local function round(x) return floor(x + 0.5) end

--- manim's `vector_coordinate_label`: the coordinates of `vector_mob`'s tip
--- as a column matrix (entries on backings) scaled by
--- VECTOR_LABEL_SCALE_FACTOR, beside the tip: right of it when the vector
--- points right, left otherwise. `opts.integer_labels` (true) rounds them
--- (false: two decimals, `-1.50`),
--- `opts.n_dim` (2), `opts.color` (WHITE). The matrix's backing is
--- `label.rect`, its first submobject.
function M.vector_coordinate_label(vector_mob, opts)
  opts = opts or {}
  local tip = vector_mob:get_end()
  local entries = {}
  for i = 1, opts.n_dim or 2 do
    local v = tip[i]
    if opts.integer_labels ~= false then
      v = round(v)
      if v == 0 then v = 0 end -- no "-0"
      entries[i] = string.format('%d', v)
    else
      -- Two decimals, as the chapters' own decimal matrices show them.
      v = round(v * 100) / 100
      if v == 0 then v = 0 end
      entries[i] = string.format('%.2f', v)
    end
  end
  local label = M.Matrix(entries, { add_background_rectangles_to_entries = true })
  label:scale(M.VECTOR_LABEL_SCALE_FACTOR)
  local buff = M.DEFAULT_MOBJECT_TO_MOBJECT_BUFF
  if tip[1] >= 0 then
    label:shift(tip - (label:get_left() + M.LEFT * buff))
  else
    label:shift(tip - (label:get_right() + M.RIGHT * buff))
  end
  label:set_color(opts.color or M.WHITE)
  label.rect = M.BackgroundRectangle(label)
  label:add_to_back(label.rect)
  return label
end

local VectorScene = setmetatable({}, { __index = I.Scene })
VectorScene.__index = VectorScene
I.VectorScene = VectorScene

-- `cls` and its bases up to (not including) Scene.
local function own_chain(cls)
  local list = {}
  local c = cls
  while type(c) == 'table' and c ~= I.Scene do
    list[#list + 1] = c
    local mt = getmetatable(c)
    c = mt and mt.__index
  end
  return list
end

local function contains(list, x)
  for _, c in ipairs(list) do if c == x then return true end end
  return false
end

local mixes = {}

--- The class a scene of class `current` gets when it becomes a `cls`
--- (VectorScene, LinearTransformationScene): `cls` itself for a plain
--- scene, the current class when it already is one, else (a ZoomedScene)
--- a class with `cls`'s methods over the current class's, so setting up an
--- LTS on a ZoomedScene keeps zooming.
function I.scene_class(cls, current)
  if current == nil or current == I.Scene or current == cls then return cls end
  local chain = own_chain(cls)
  if contains(own_chain(current), cls) then return current end
  if current.mixin and contains(own_chain(current.mixin), cls) then return current end
  if contains(chain, current) then return cls end
  local base = current
  if current.mixin and contains(chain, current.mixin) then base = current.mix_base end
  mixes[cls] = mixes[cls] or {}
  local mixed = mixes[cls][base]
  if not mixed then
    mixed = setmetatable({}, { __index = function(_, k)
      for _, c in ipairs(chain) do
        local v = rawget(c, k)
        if v ~= nil then return v end
      end
      return base[k]
    end })
    mixed.__index, mixed.mixin, mixed.mix_base = mixed, cls, base
    mixes[cls][base] = mixed
  end
  return mixed
end

--- A 2D scene with VectorScene's methods (`add_plane`, `add_vector`,
--- `label_vector`, `vector_to_coords`, ...). Options are the Scene's
--- (`three_d = true` for chapters that go on to 3D), plus
--- `basis_vector_stroke_width` (6).
function M.VectorScene(opts)
  opts = opts or {}
  local s = setmetatable(M.Scene(opts), VectorScene)
  s.basis_vector_stroke_width = opts.basis_vector_stroke_width or 6
  return s
end

--- Gives this scene VectorScene's methods from now on (a scene that already
--- has them, a LinearTransformationScene included, keeps its class; a
--- ZoomedScene keeps zooming) and returns it.
function I.Scene:setup_vector_scene(opts)
  opts = opts or {}
  setmetatable(self, I.scene_class(VectorScene, getmetatable(self)))
  self.basis_vector_stroke_width = opts.basis_vector_stroke_width or self.basis_vector_stroke_width or 6
  return self
end

-- manim's `(animate, **kwargs)` arguments, or one options table.
local function animate_args(animate, opts)
  if type(animate) == 'table' then
    opts = animate
    animate = opts.animate
  end
  local out = {}
  for k, v in pairs(opts or {}) do if k ~= 'animate' then out[k] = v end end
  return animate, out
end

--- Adds a NumberPlane (`opts` as for `m.NumberPlane`), shown with
--- ShowCreation when `animate`, and returns it (as `self.plane`, unless a
--- LinearTransformationScene's moving plane is). The plane covers the frame
--- and more, so canvases taller than 16:9 still see a full grid. Also
--- `add_plane({ animate = true, ... })`.
function VectorScene:add_plane(animate, opts)
  animate, opts = animate_args(animate, opts)
  -- A frame width up and down, for tall canvases.
  local h = 2 * math.ceil(M.FRAME_WIDTH / 2)
  local plane_opts = { x_range = { -10, 10, 1 }, y_range = { -h, h, 1 } }
  for k, v in pairs(opts) do plane_opts[k] = v end
  local plane = M.NumberPlane(plane_opts)
  if animate then self:play(M.ShowCreation(plane, { lag_ratio = 0.5 })) end
  self:add(plane)
  if not self.transformable_mobjects then self.plane = plane end
  return plane
end

--- Adds axes with ticks every unit across the frame (`color`, WHITE), drawn
--- in when `animate`, and returns them. Also `add_axes({ animate, color })`.
function VectorScene:add_axes(animate, color)
  if type(animate) == 'table' then animate, color = animate.animate, animate.color end
  local x_r = math.ceil(self.frame_width / 2)
  local y_r = math.ceil(self.frame_height / 2)
  local axes = M.Axes({ x_range = { -x_r, x_r, 1 }, y_range = { -y_r, y_r, 1 },
    axis_config = { color = color or M.WHITE, include_tip = false } })
  if animate then self:play(M.ShowCreation(axes)) end
  self:add(axes)
  return axes
end

--- manim's `lock_in_faded_grid`: a plane faded by `dimness` (0.7) with its
--- axes white and faded by `axes_dimness` (0.5), as the background. Returns
--- the plane and the axes.
function VectorScene:lock_in_faded_grid(dimness, axes_dimness)
  local plane = self:add_plane()
  local axes = plane:get_axes()
  plane:fade(dimness or 0.7)
  axes:set_color(M.WHITE)
  axes:fade(axes_dimness or 0.5)
  self:add(axes)
  return plane, axes
end

--- A vector from the origin to `coords` (`opts.color`, YELLOW;
--- `opts.stroke_width`).
function VectorScene:get_vector(coords, opts)
  opts = opts or {}
  return M.Vector(tovec(coords), { color = opts.color or M.YELLOW, stroke_width = opts.stroke_width })
end

--- Adds a vector (an Arrow, or coordinates: `get_vector`), grown in over
--- `opts.run_time` unless `opts.animate` is false, and returns it.
function VectorScene:add_vector(vector, opts)
  opts = opts or {}
  if not I.is_mobject(vector) then vector = self:get_vector(vector, opts) end
  if opts.animate ~= false then self:play(M.GrowArrow(vector), { run_time = opts.run_time }) end
  self:add(vector)
  return vector
end

--- Writes the coordinates of `vector` beside its tip
--- (`m.vector_coordinate_label`, `opts` as its) and returns them.
function VectorScene:write_vector_coordinates(vector, opts)
  local coords = M.vector_coordinate_label(vector, opts)
  self:play(M.Write(coords))
  return coords
end

--- Fresh i-hat and j-hat (X_COLOR and Y_COLOR by default) as a VGroup, at
--- the scene's `basis_vector_stroke_width`.
function VectorScene:get_basis_vectors(i_hat_color, j_hat_color)
  local sw = self.basis_vector_stroke_width or 6
  return M.VGroup(
    M.Vector(M.RIGHT, { color = i_hat_color or M.X_COLOR, stroke_width = sw }),
    M.Vector(M.UP, { color = j_hat_color or M.Y_COLOR, stroke_width = sw }))
end

--- The labels `\hat{\imath}` and `\hat{\jmath}` beside fresh basis vectors,
--- as a VGroup (`opts` as `get_vector_label`'s).
function VectorScene:get_basis_vector_labels(opts)
  local basis = self:get_basis_vectors()
  local labels = M.VGroup()
  for i, entry in ipairs({ { '\\hat{\\imath}', M.X_COLOR }, { '\\hat{\\jmath}', M.Y_COLOR } }) do
    local o = { color = entry[2], label_scale_factor = 1 }
    for k, v in pairs(opts or {}) do o[k] = v end
    labels:add(self:get_vector_label(basis[i], entry[1], o))
  end
  return labels
end

--- manim's `get_vector_label`: `label` (TeX, a one-letter one becomes
--- `\vec{\textbf{v}}`, or a mobject) scaled by `opts.label_scale_factor`
--- (VECTOR_LABEL_SCALE_FACTOR) on a backing. It sits 0.1 beside the middle
--- of the vector, on its left (`opts.direction = 'left'`) or right side,
--- upright unless `opts.rotate` turns it with the vector; `opts.at_tip`
--- puts it past the tip instead. `opts.color` (the vector's) colours a TeX
--- label.
function VectorScene:get_vector_label(vector, label, opts)
  opts = opts or {}
  if not I.is_mobject(label) then
    if #label == 1 then label = '\\vec{\\textbf{' .. label .. '}}' end
    label = M.Tex(label)
    label:set_color(opts.color or vector:get_color())
  end
  label:scale(opts.label_scale_factor or M.VECTOR_LABEL_SCALE_FACTOR)
  label:add_background_rectangle()
  local start, finish = vector:get_start(), vector:get_end()
  local d = finish - start
  if opts.at_tip then
    label:next_to(finish, normalize(d), M.SMALL_BUFF)
    return label
  end
  local angle = atan2(d[2], d[1])
  if not opts.rotate then label:rotate(-angle, { about_point = M.ORIGIN }) end
  if (opts.direction or 'left') == 'left' then
    label:shift(-label:get_bottom() + M.UP * 0.1)
  else
    label:shift(-label:get_top() + M.DOWN * 0.1)
  end
  label:rotate(angle, { about_point = M.ORIGIN })
  label:shift(start + d / 2)
  return label
end

--- Writes a label for `vector` (see `get_vector_label`; `opts.animate`
--- false only adds it) and returns it.
function VectorScene:label_vector(vector, label, opts)
  opts = opts or {}
  label = self:get_vector_label(vector, label, opts)
  if opts.animate ~= false then self:play(M.Write(label, { run_time = 1 })) end
  self:add(label)
  return label
end

--- Puts an x coordinate beside `x_line`, on the side away from the vector.
function VectorScene:position_x_coordinate(x_coord, x_line, vector)
  x_coord:next_to(x_line, M.UP * -sign(tovec(vector)[2]))
  x_coord:set_color(M.X_COLOR)
  return x_coord
end

--- Puts a y coordinate beside `y_line`, on the side away from the origin.
function VectorScene:position_y_coordinate(y_coord, y_line, vector)
  y_coord:next_to(y_line, M.RIGHT * sign(tovec(vector)[1]))
  y_coord:set_color(M.Y_COLOR)
  return y_coord
end

--- manim's `coords_to_vector`: the column `vector` is written at
--- `opts.coords_start` (2 right, 2 up), its x moves beside a green step
--- along the x axis, its y beside a red step up, then the arrow is drawn.
--- With `opts.clean_up` (true) the scene goes back to what it showed before.
--- Returns the column, the two steps and the arrow.
function VectorScene:coords_to_vector(vector, opts)
  opts = opts or {}
  local starting = { unpack(self.mobjects) }
  local array = M.Matrix(vector)
  array:shift(tovec(opts.coords_start or (M.RIGHT * 2 + M.UP * 2)))
  local arrow = M.Vector(tovec(vector), { color = M.YELLOW })
  local x_line = M.Line(M.ORIGIN, M.RIGHT * vector[1], { color = M.X_COLOR })
  local y_line = M.Line(x_line:get_end(), arrow:get_end(), { color = M.Y_COLOR })
  local x_coord, y_coord = array:get_mob_matrix()[1][1], array:get_mob_matrix()[2][1]

  self:play(M.Write(array, { run_time = 1 }))
  self:wait()
  self:play(M.ApplyFunction(function(x) return self:position_x_coordinate(x, x_line, vector) end, x_coord))
  self:play(M.ShowCreation(x_line))
  self:play(M.ApplyFunction(function(y) return self:position_y_coordinate(y, y_line, vector) end, y_coord),
    M.FadeOut(array:get_brackets()))
  self:play(M.ShowCreation(y_line))
  self:play(M.ShowCreation(arrow))
  self:wait()
  if opts.clean_up ~= false then
    self:clear()
    self:add(unpack(starting))
  end
  return array, x_line, y_line, arrow
end

--- manim's `vector_to_coords`: green and red steps along x and up y with
--- their lengths, which then move into a column beside the tip (see
--- `m.vector_coordinate_label`). `vector` is an Arrow or coordinates (the
--- arrow is drawn first); `opts.integer_labels` (true), `opts.clean_up`
--- (true). Returns the column and the two steps.
function VectorScene:vector_to_coords(vector, opts)
  opts = opts or {}
  local starting = { unpack(self.mobjects) }
  local arrow, show_creation = vector, false
  if I.is_mobject(vector) then
    local e = arrow:get_end()
    vector = { e[1], e[2] }
  else
    arrow = M.Vector(tovec(vector), { color = M.YELLOW })
    show_creation = true
  end
  local array = M.vector_coordinate_label(arrow, { integer_labels = opts.integer_labels })
  local x_line = M.Line(M.ORIGIN, M.RIGHT * vector[1], { color = M.X_COLOR })
  local y_line = M.Line(x_line:get_end(), arrow:get_end(), { color = M.Y_COLOR })
  local x_coord, y_coord = array:get_mob_matrix()[1][1], array:get_mob_matrix()[2][1]
  local x_coord_start = self:position_x_coordinate(x_coord:copy(), x_line, vector)
  local y_coord_start = self:position_y_coordinate(y_coord:copy(), y_line, vector)
  local brackets = array:get_brackets()

  if show_creation then self:play(M.ShowCreation(arrow)) end
  self:play(M.ShowCreation(x_line), M.Write(x_coord_start), { run_time = 1 })
  self:play(M.ShowCreation(y_line), M.Write(y_coord_start), { run_time = 1 })
  self:wait()
  self:play(M.Transform(x_coord_start, x_coord), M.Transform(y_coord_start, y_coord),
    M.Write(brackets, { run_time = 1 }), M.FadeIn(array.rect))
  self:wait()
  self:remove(x_coord_start, y_coord_start, brackets, array.rect)
  self:add(array)
  if opts.clean_up ~= false then
    self:clear()
    self:add(unpack(starting))
  end
  return array, x_line, y_line
end

--- manim's `show_ghost_movement`: a grid of dots drifting along `vector`
--- (an Arrow or coordinates), brightening halfway: space moving by it.
function VectorScene:show_ghost_movement(vector)
  if I.is_mobject(vector) then
    vector = vector:get_end() - vector:get_start()
  else
    vector = tovec(vector)
  end
  local x_max = floor(self.frame_width / 2 + abs(vector[1]))
  local y_max = floor(self.frame_height / 2 + abs(vector[2]))
  local dots = M.VGroup()
  for x = -x_max, x_max - 1 do
    for y = -y_max, y_max - 1 do
      dots:add(M.Dot(vec(x, y, 0)))
    end
  end
  dots:set_fill(M.BLACK, 0)
  local halfway = dots:copy():shift(vector / 2):set_fill(M.WHITE, 1)
  local finish = dots:copy():shift(vector)
  self:play(M.Transform(dots, halfway, { rate_func = M.rush_into }))
  self:play(M.Transform(dots, finish, { rate_func = M.rush_from }))
  self:remove(dots)
end
