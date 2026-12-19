-- VectorScene: the Essence of Linear Algebra base scene (manim's
-- vector_space_scene.py): a faded grid, vectors grown from the origin,
-- their labels, the basis vectors and coordinate columns read off a vector.

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local tovec, vec, norm = I.tovec, I.vec, I.norm
local floor = math.floor
local unpack = unpack or table.unpack

M.X_COLOR = M.X_COLOR or M.GREEN_C
M.Y_COLOR = M.Y_COLOR or M.RED_C
M.Z_COLOR = M.Z_COLOR or M.BLUE_D
M.VECTOR_LABEL_SCALE_FACTOR = M.VECTOR_LABEL_SCALE_FACTOR or 0.8

local Scene = I.Scene
local VectorScene = setmetatable({}, { __index = Scene })
VectorScene.__index = VectorScene
I.VectorScene = VectorScene

--- A scene with manim's VectorScene methods (`add_plane`, `add_vector`,
--- `label_vector`, `vector_to_coords`, ...). Options are the Scene's;
--- `three_d = true` makes it a ThreeDScene seen from above until the
--- camera moves, for chapters that go on to 3D.
function M.VectorScene(opts)
  return setmetatable(M.Scene(opts), VectorScene)
end

local function sign(x)
  if x > 0 then return 1 elseif x < 0 then return -1 end
  return 0
end

local function round(x) return floor(x + 0.5) end

--- A column matrix of `vector`'s end coordinates (rounded to integers
--- unless `opts.integer_labels` is false) beside its tip, on a backing
--- (manim's vector_coordinate_label). `opts.n_dim` (2), `opts.color`.
function M.vector_coordinate_label(vector, opts)
  opts = opts or {}
  local e = vector:get_end()
  local n = opts.n_dim or 2
  local rows = {}
  for i = 1, n do
    local v = e[i]
    if opts.integer_labels ~= false then v = round(v) else v = round(v * 100) / 100 end
    rows[i] = { v }
  end
  local label = M.Matrix(rows, { add_background_rectangles_to_entries = true,
    element_to_mobject_config = opts.integer_labels == false and { num_decimal_places = 2 } or nil })
  label:scale(M.LARGE_BUFF - 0.2)
  local shift = tovec(e)
  if e[1] >= 0 then
    shift = shift - (label:get_left() + M.LEFT * M.DEFAULT_MOBJECT_TO_MOBJECT_BUFF)
  else
    shift = shift - (label:get_right() + M.RIGHT * M.DEFAULT_MOBJECT_TO_MOBJECT_BUFF)
  end
  label:shift(shift)
  if opts.color then label:set_color(opts.color) end
  label.rect = M.BackgroundRectangle(label)
  label:add_to_back(label.rect)
  return label
end

--- Adds a NumberPlane (shown with ShowCreation when `opts.animate`) and
--- returns it; other options go to the plane.
function VectorScene:add_plane(opts)
  opts = opts or {}
  local plane = M.NumberPlane(opts)
  if opts.animate then self:play(M.ShowCreation(plane, { run_time = 3 })) end
  self:add(plane)
  return plane
end

--- Adds x and y axes (white), drawn in when `opts.animate`.
function VectorScene:add_axes(opts)
  opts = opts or {}
  local axes = M.Axes({
    x_range = { -8, 8, 1 }, y_range = { -4, 4, 1 },
    axis_config = { include_tip = false, tick_size = 0.1, color = opts.color or M.WHITE, stroke_width = 2 },
  })
  if opts.animate then self:play(M.ShowCreation(axes, { run_time = 1 })) end
  self:add(axes)
  self.axes = axes
  return axes
end

--- manim's lock_in_faded_grid: a plane faded by `dimness` (0.7) with its
--- axes white and faded by `axes_dimness` (0.5), as the background.
function VectorScene:lock_in_faded_grid(dimness, axes_dimness)
  local plane = M.NumberPlane()
  plane:fade(dimness or 0.7)
  local axes = M.VGroup(plane.x_axis, plane.y_axis)
  axes:set_color(M.WHITE)
  axes:fade(axes_dimness or 0.5)
  self:add(plane)
  self.plane = plane
  return plane
end

--- A vector from the origin to `coords` (yellow by default).
function VectorScene:get_vector(coords, opts)
  opts = opts or {}
  return M.Vector(tovec(coords), { color = opts.color or M.YELLOW, stroke_width = opts.stroke_width })
end

--- Adds a vector (an Arrow or coordinates; colour `opts.color`, yellow),
--- grown from its tail unless `opts.animate` is false, and returns it.
function VectorScene:add_vector(vector, opts)
  opts = opts or {}
  if not I.is_mobject(vector) then vector = self:get_vector(vector, opts) end
  if opts.animate == false then
    self:add(vector)
  else
    self:play(M.GrowArrow(vector), { run_time = opts.run_time })
    self:add(vector)
  end
  return vector
end

--- i-hat and j-hat as a VGroup of Vectors (X_COLOR and Y_COLOR).
function VectorScene:get_basis_vectors(i_color, j_color)
  return M.VGroup(
    M.Vector({ 1, 0 }, { color = i_color or M.X_COLOR }),
    M.Vector({ 0, 1 }, { color = j_color or M.Y_COLOR })
  )
end

--- A label for `vector`: a one-letter `label` becomes `\vec{\textbf{v}}`.
--- Placed beside the vector's middle (left side, or right with
--- `opts.direction = 'right'`), or past its tip with `opts.at_tip`, on a
--- backing. `opts.color` (the vector's), `opts.label_scale_factor` (0.8),
--- `opts.rotate` keeps it turned with the vector.
function VectorScene:get_vector_label(vector, label, opts)
  opts = opts or {}
  if type(label) == 'string' then
    if #label == 1 then label = '\\vec{\\textbf{' .. label .. '}}' end
    label = M.Tex(label)
    label:set_color(opts.color or vector:get_color())
  end
  label:scale(opts.label_scale_factor or M.VECTOR_LABEL_SCALE_FACTOR)
  label:add_background_rectangle()
  local v = vector:get_end() - vector:get_start()
  if opts.at_tip then
    local d = norm(v) > 0 and v / norm(v) or M.RIGHT
    label:next_to(vector:get_end(), d, M.SMALL_BUFF)
  else
    local angle = math.atan2(v[2], v[1])
    if not opts.rotate then label:rotate(-angle, { about_point = M.ORIGIN }) end
    if opts.direction == 'right' then
      label:shift(-label:get_top() + M.DOWN * 0.1)
    else
      label:shift(-label:get_bottom() + M.UP * 0.1)
    end
    label:rotate(angle, { about_point = M.ORIGIN })
    label:shift(vector:get_start() + v / 2)
  end
  return label
end

--- `get_vector_label`, written in unless `opts.animate` is false; returns it.
function VectorScene:label_vector(vector, label, opts)
  opts = opts or {}
  local mob = self:get_vector_label(vector, label, opts)
  if opts.animate == false then
    self:add(mob)
  else
    self:play(M.Write(mob, { run_time = 1 }))
    self:add(mob)
  end
  return mob
end

--- The labels of i-hat and j-hat (`\hat{\imath}`, `\hat{\jmath}`), as a VGroup.
function VectorScene:get_basis_vector_labels(opts)
  opts = opts or {}
  local basis = self:get_basis_vectors()
  local labels = M.VGroup()
  for k, entry in ipairs({ { '\\hat{\\imath}', M.X_COLOR }, { '\\hat{\\jmath}', M.Y_COLOR } }) do
    labels:add(self:get_vector_label(basis[k], entry[1], {
      color = entry[2], label_scale_factor = 1, direction = opts.direction,
    }))
  end
  return labels
end

--- Puts the x coordinate beside the x line, away from the vector.
function VectorScene:position_x_coordinate(x_coord, x_line, vector)
  local s = sign(vector[2])
  x_coord:next_to(x_line, M.UP * (s == 0 and -1 or -s))
  x_coord:set_color(M.X_COLOR)
  return x_coord
end

--- Puts the y coordinate beside the y line, away from the origin.
function VectorScene:position_y_coordinate(y_coord, y_line, vector)
  local s = sign(vector[1])
  y_coord:next_to(y_line, M.RIGHT * (s == 0 and 1 or s))
  y_coord:set_color(M.Y_COLOR)
  return y_coord
end

--- manim's vector_to_coords: walks along x (green) then y (red) to the
--- vector's tip, writes each coordinate there and moves them into a
--- column beside the tip. `vector` is an Arrow or coordinates (then the
--- arrow is drawn first). With `opts.clean_up` (true) the lines and column
--- are taken away again. Returns the column, the x line and the y line.
function VectorScene:vector_to_coords(vector, opts)
  opts = opts or {}
  local starting = {}
  for i, mob in ipairs(self.mobjects) do starting[i] = mob end
  local arrow, show_creation = vector, false
  if not I.is_mobject(vector) then
    arrow = M.Vector(tovec(vector))
    show_creation = true
  end
  local e = arrow:get_end()
  local array = M.vector_coordinate_label(arrow, { integer_labels = opts.integer_labels })
  local x_line = M.Line(M.ORIGIN, M.RIGHT * e[1], { color = M.X_COLOR })
  local y_line = M.Line(x_line:get_end(), e, { color = M.Y_COLOR })
  local entries = array:get_mob_matrix()
  local x_coord, y_coord = entries[1][1], entries[2][1]
  local x_start = self:position_x_coordinate(x_coord:copy(), x_line, e)
  local y_start = self:position_y_coordinate(y_coord:copy(), y_line, e)
  local brackets = array:get_brackets()
  if show_creation then self:play(M.ShowCreation(arrow)) end
  self:play(M.ShowCreation(x_line), M.Write(x_start), { run_time = 1 })
  self:play(M.ShowCreation(y_line), M.Write(y_start), { run_time = 1 })
  self:play(
    M.Transform(x_start, x_coord), M.Transform(y_start, y_coord),
    M.Write(brackets, { run_time = 1 }), M.FadeIn(array.rect)
  )
  self:wait()
  self:remove(x_start, y_start, brackets, array.rect)
  self:add(array)
  if opts.clean_up ~= false then
    self:clear()
    self:add(unpack(starting))
  end
  return array, x_line, y_line
end

--- manim's coords_to_vector: a column of `coords` written at
--- `opts.coords_start` (2 RIGHT + 2 UP), its entries walking out along x
--- and y, then the vector drawn. Cleans up unless `opts.clean_up` is false.
--- Returns the column, the x line, the y line and the arrow.
function VectorScene:coords_to_vector(coords, opts)
  opts = opts or {}
  local starting = {}
  for i, mob in ipairs(self.mobjects) do starting[i] = mob end
  local v = tovec(coords)
  local array = M.Matrix({ { v[1] }, { v[2] } })
  array:move_to(tovec(opts.coords_start or (M.RIGHT * 2 + M.UP * 2)))
  local arrow = M.Vector(v, { color = M.YELLOW })
  local x_line = M.Line(M.ORIGIN, M.RIGHT * v[1], { color = M.X_COLOR })
  local y_line = M.Line(x_line:get_end(), v, { color = M.Y_COLOR })
  local entries = array:get_mob_matrix()
  local x_coord, y_coord = entries[1][1], entries[2][1]
  local x_target = self:position_x_coordinate(x_coord:copy(), x_line, v)
  local y_target = self:position_y_coordinate(y_coord:copy(), y_line, v)
  self:play(M.Write(array))
  self:play(M.ApplyMethod(x_coord, function(c) c:set_color(M.X_COLOR) end),
    M.ApplyMethod(y_coord, function(c) c:set_color(M.Y_COLOR) end))
  self:play(M.Transform(x_coord, x_target), M.ShowCreation(x_line))
  self:play(M.Transform(y_coord, y_target), M.ShowCreation(y_line))
  self:play(M.ShowCreation(arrow))
  self:wait()
  if opts.clean_up ~= false then
    self:clear()
    self:add(unpack(starting))
  end
  return array, x_line, y_line, arrow
end

