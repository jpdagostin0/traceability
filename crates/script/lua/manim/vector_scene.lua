-- VectorScene: the Essence of Linear Algebra's scene of arrows on a plane
-- (3b1b's `once_useful_constructs/vector_space_scene.py`): planes and axes,
-- vectors with labels, coordinates read off a vector and drawn from
-- coordinates, and ghost movements; plus `vector_coordinate_label` and the
-- series' X/Y/Z colours.

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local unpack = unpack or table.unpack
local abs, floor, cos, sin = math.abs, math.floor, math.cos, math.sin
local tovec, vec, normalize = I.tovec, I.vec, I.normalize

M.X_COLOR, M.Y_COLOR, M.Z_COLOR = M.GREEN_C, M.RED_C, M.BLUE_D
M.VECTOR_LABEL_SCALE_FACTOR = 0.8

local function sign(x)
  if x > 0 then return 1 elseif x < 0 then return -1 end
  return 0
end

local function round(x) return floor(x + 0.5) end

--- The coordinates of `vector_mob`'s tip as a column matrix (entries on
--- backings), beside the tip: right of it when the vector points right, left
--- otherwise. `opts.integer_labels` (true) rounds them, `opts.n_dim` (2),
--- `opts.color` (WHITE). The matrix's backing is `label.rect`.
function M.vector_coordinate_label(vector_mob, opts)
  opts = opts or {}
  local tip = vector_mob:get_end()
  local entries = {}
  for i = 1, opts.n_dim or 2 do
    local v = tip[i]
    if opts.integer_labels ~= false then v = round(v) end
    -- As Python prints them: -1.5, not -1.50.
    entries[i] = string.format('%g', v + 0)
  end
  local label = M.Matrix(entries, { add_background_rectangles_to_entries = true })
  label:scale(M.VECTOR_LABEL_SCALE_FACTOR)
  local buff = M.MED_SMALL_BUFF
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

--- A 2D scene with VectorScene's methods (`add_plane`, `add_vector`,
--- `label_vector`, `vector_to_coords`, ...). Options are the Scene's, plus
--- `basis_vector_stroke_width` (6).
function M.VectorScene(opts)
  opts = opts or {}
  local s = setmetatable(M.Scene(opts), VectorScene)
  s.basis_vector_stroke_width = opts.basis_vector_stroke_width or 6
  return s
end

--- Adds a NumberPlane (options as `m.NumberPlane`; drawn in with
--- `opts.animate`) and returns it. The plane covers the frame and more, so
--- taller canvases than 16:9 still see a full grid.
function VectorScene:add_plane(opts)
  opts = opts or {}
  local plane_opts = { x_range = { -10, 10, 1 }, y_range = { -8, 8, 1 } }
  for k, v in pairs(opts) do if k ~= 'animate' then plane_opts[k] = v end end
  local plane = M.NumberPlane(plane_opts)
  if opts.animate then self:play(M.ShowCreation(plane, { lag_ratio = 0.5 })) end
  self:add(plane)
  self.plane = plane
  return plane
end

--- Adds white axes with ticks every unit across the frame (drawn in with
--- `opts.animate`) and returns them.
function VectorScene:add_axes(opts)
  opts = opts or {}
  local x_r = math.ceil(self.frame_width / 2)
  local y_r = math.ceil(self.frame_height / 2)
  local axes = M.Axes({ x_range = { -x_r, x_r, 1 }, y_range = { -y_r, y_r, 1 },
    axis_config = { color = opts.color or M.WHITE, include_tip = false } })
  if opts.animate then self:play(M.ShowCreation(axes)) end
  self:add(axes)
  return axes
end

--- Adds a faded plane with dimmed white axes as a fixed background.
function VectorScene:lock_in_faded_grid(dimness, axes_dimness)
  local plane = self:add_plane()
  plane:fade(dimness or 0.7)
  local axes = plane:get_axes()
  axes:set_color(M.WHITE)
  axes:fade(axes_dimness or 0.5)
  self:add(axes)
  return plane
end

--- A vector from the origin to `vector` (coordinates or an Arrow), grown in
--- unless `opts.animate` is false. `opts.color` (YELLOW), `opts.stroke_width`.
function VectorScene:add_vector(vector, opts)
  opts = opts or {}
  if not I.is_mobject(vector) then
    vector = M.Vector(tovec(vector), { color = opts.color or M.YELLOW, stroke_width = opts.stroke_width })
  end
  if opts.animate ~= false then self:play(M.GrowArrow(vector)) end
  self:add(vector)
  return vector
end

--- Writes the coordinates of `vector` beside its tip and returns them.
function VectorScene:write_vector_coordinates(vector, opts)
  local coords = M.vector_coordinate_label(vector, opts)
  self:play(M.Write(coords))
  return coords
end

--- i-hat and j-hat as a group of two vectors (X_COLOR, Y_COLOR).
function VectorScene:get_basis_vectors(opts)
  opts = opts or {}
  return M.VGroup(
    M.Vector(M.RIGHT, { color = opts.i_hat_color or M.X_COLOR, stroke_width = self.basis_vector_stroke_width }),
    M.Vector(M.UP, { color = opts.j_hat_color or M.Y_COLOR, stroke_width = self.basis_vector_stroke_width }))
end

--- The labels `\hat{\imath}` and `\hat{\jmath}` beside the basis vectors.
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

--- A label for `vector` on a backing: one letter becomes `\vec{\textbf{v}}`,
--- longer strings are TeX, a mobject is used as it is. It sits beside the
--- middle of the vector on its left (`opts.direction = 'left'`, or `'right'`),
--- upright unless `opts.rotate` turns it along the vector; `opts.at_tip`
--- puts it past the tip instead. `opts.color` (the vector's),
--- `opts.label_scale_factor` (VECTOR_LABEL_SCALE_FACTOR).
function VectorScene:get_vector_label(vector, label, opts)
  opts = opts or {}
  if type(label) == 'string' then
    if #label == 1 then label = '\\vec{\\textbf{' .. label .. '}}' end
    label = M.Tex(label, { color = opts.color or vector:get_color() })
  end
  label:scale(opts.label_scale_factor or M.VECTOR_LABEL_SCALE_FACTOR)
  label:add_background_rectangle()
  if opts.at_tip then
    local d = vector:get_end() - vector:get_start()
    label:next_to(vector:get_end(), normalize(d), M.SMALL_BUFF)
    return label
  end
  local angle = vector:get_angle()
  label:move_to(M.ORIGIN)
  -- manim turns the label into the vector's frame, rests it on the vector
  -- (0.1 above or below) and turns it back: an upright label's height there
  -- is that of its box turned by -angle.
  local h
  if opts.rotate then
    label:rotate(angle, { about_point = M.ORIGIN })
    h = label:copy():rotate(-angle, { about_point = M.ORIGIN }):get_height()
  else
    h = label:get_width() * abs(sin(angle)) + label:get_height() * abs(cos(angle))
  end
  local side = (opts.direction or 'left') == 'left' and 1 or -1
  local offset = side * (h / 2 + 0.1)
  label:shift(vec(-sin(angle) * offset, cos(angle) * offset, 0))
  label:shift((vector:get_end() - vector:get_start()) / 2)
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

--- Coordinates to an arrow: the column `vector` is written at
--- `opts.coords_start` (2 right, 2 up), its x moves under a green step along
--- the x axis, its y beside a red step up, then the (yellow) arrow is drawn. With
--- `opts.clean_up` (true) the scene goes back to what it showed before.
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

--- An arrow to its coordinates: green and red steps along x and up y with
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

--- A grid of dots drifting along `vector` (an Arrow or coordinates),
--- brightening halfway: space moving by the vector.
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
