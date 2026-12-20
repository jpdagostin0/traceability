-- Matrices: a grid of entry mobjects between drawn brackets (manim's Matrix,
-- IntegerMatrix, DecimalMatrix and MobjectMatrix).

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local max = math.max
local class, vmobject, tovec, vec = I.class, I.vmobject, I.tovec, I.vec

local Matrix = class('Matrix')
I.Matrix = Matrix

--- Rows of `matrix`: a table of rows, a flat list (one column, as in manim)
--- or a `mat` Matrix.
local function rows_of(matrix)
  if type(matrix) == 'userdata' then return matrix:totable() end
  local first = matrix[1]
  if type(first) ~= 'table' or I.is_mobject(first) then
    local rows = {}
    for i, v in ipairs(matrix) do rows[i] = { v } end
    return rows
  end
  return matrix
end

local function shallow_copy(t)
  local c = {}
  for k, v in pairs(t or {}) do c[k] = v end
  return c
end

--- An entry as TeX: numbers as manim's `str()` of numpy's array prints
--- them (`0.5`, and `-3.0` when `float`: the matrix holds a non-integer).
local function tex_entry(v, config, float)
  if type(v) == 'number' then
    if config.num_decimal_places then
      v = M.format_number(v, config.num_decimal_places)
    else
      v = M.py_str(v, float)
    end
  end
  return M.Tex(tostring(v), config)
end

--- Whether a numeric entry of `rows` is not a whole number: numpy then makes
--- every entry a float (manim's Matrix through 2021 went through np.array).
local function holds_float(rows)
  for _, row in ipairs(rows) do
    for _, v in ipairs(row) do
      if type(v) == 'number' and v ~= math.floor(v) then return true end
    end
  end
  return false
end

--- One bracket: a vertical stroke at `x` with arms reaching `inner`.
local function bracket(x, inner, y0, y1, opts)
  return vmobject({ inner, y1, 0, x, y1, 0, x, y0, 0, inner, y0, 0 }, opts, { stroke_width = 2.5 })
end

--- A matrix of entries made by `element_to_mobject` (Tex by default), laid
--- out row by row like manim: entries align on `element_alignment_corner`
--- (DR) at `v_buff` / `h_buff` pitches, widened when an entry is larger, and
--- sit between brackets `bracket_h_buff` / `bracket_v_buff` away. Families:
--- `mob[1]` the entries, `mob[2]` the brackets. `font_size` (port extension)
--- scales the whole matrix from the default 48.
function M.Matrix(matrix, opts)
  opts = opts or {}
  local rows = rows_of(matrix)
  local to_mob = opts.element_to_mobject
  if not to_mob then
    -- `opts.numpy_floats = false`: whole numbers stay integers next to
    -- decimals, as manimgl's Matrix (str per element) prints them.
    local float = opts.numpy_floats ~= false and holds_float(rows)
    to_mob = function(v, config) return tex_entry(v, config, float) end
  end
  local config = opts.element_to_mobject_config or {}
  local v_buff, h_buff = opts.v_buff or 0.8, opts.h_buff or 1.3
  local corner = tovec(opts.element_alignment_corner or M.DR)
  local gap = M.SMALL_BUFF

  local mob_matrix, entries = {}, M.VGroup()
  for i, row in ipairs(rows) do
    mob_matrix[i] = {}
    for j, v in ipairs(row) do
      local e = to_mob(v, shallow_copy(config))
      mob_matrix[i][j] = e
      entries:add(e)
    end
  end

  -- Pitches as in manim, widened so large entries never overlap.
  local widths, heights = {}, {}
  for i, row in ipairs(mob_matrix) do
    for j, e in ipairs(row) do
      widths[j] = max(widths[j] or 0, e:get_width())
      heights[i] = max(heights[i] or 0, e:get_height())
    end
  end
  local xs, ys = { 0 }, { 0 }
  for j = 2, #widths do xs[j] = xs[j - 1] + max(h_buff, (widths[j - 1] + widths[j]) / 2 + gap) end
  for i = 2, #heights do ys[i] = ys[i - 1] - max(v_buff, (heights[i - 1] + heights[i]) / 2 + gap) end
  for i, row in ipairs(mob_matrix) do
    for j, e in ipairs(row) do e:move_to(vec(xs[j], ys[i], 0), corner) end
  end

  local lo, hi = entries:get_bounds()
  local bh, bv = opts.bracket_h_buff or M.MED_SMALL_BUFF, opts.bracket_v_buff or M.MED_SMALL_BUFF
  local y0, y1 = lo[2] - bv, hi[2] + bv
  local arm = 0.15
  local bracket_opts = shallow_copy(opts.bracket_config)
  local brackets = M.VGroup(
    bracket(lo[1] - bh, lo[1] - bh + arm, y0, y1, bracket_opts),
    bracket(hi[1] + bh, hi[1] + bh - arm, y0, y1, bracket_opts)
  )

  local self = setmetatable(M.VGroup(entries, brackets), Matrix)
  self.mob_matrix, self.elements, self.brackets = mob_matrix, entries, brackets
  self:center()
  if opts.font_size then self:scale(opts.font_size / 48) end
  if opts.add_background_rectangles_to_entries then self:add_background_to_entries() end
  if opts.include_background_rectangle then self:add_background_rectangle() end
  return self
end

--- A deep copy whose entry and bracket handles point into the copy.
function Matrix:copy()
  local c = I.Mobject.copy(self)
  local new = c:get_family()
  local copied = {}
  for i, mob in ipairs(self:get_family()) do copied[mob] = new[i] end
  c.mob_matrix = {}
  for i, row in ipairs(self.mob_matrix) do
    c.mob_matrix[i] = {}
    for j, e in ipairs(row) do c.mob_matrix[i][j] = copied[e] end
  end
  c.elements, c.brackets = copied[self.elements], copied[self.brackets]
  return c
end

--- The entries as rows of mobjects (`mob_matrix[i][j]`).
function Matrix:get_mob_matrix() return self.mob_matrix end

--- Every entry, row by row.
function Matrix:get_entries() return self.elements end

--- The left and right brackets.
function Matrix:get_brackets() return self.brackets end

--- A VGroup per column, each a VGroup of that column's entries.
function Matrix:get_columns()
  local columns = M.VGroup()
  for j = 1, #self.mob_matrix[1] do
    local col = M.VGroup()
    for i = 1, #self.mob_matrix do col:add(self.mob_matrix[i][j]) end
    columns:add(col)
  end
  return columns
end

--- A VGroup per row, each a VGroup of that row's entries.
function Matrix:get_rows()
  local rows = M.VGroup()
  for _, row in ipairs(self.mob_matrix) do rows:add(M.VGroup(unpack(row))) end
  return rows
end

--- Colours column `k` with the k-th colour (missing colours leave it).
function Matrix:set_column_colors(...)
  local colors = { ... }
  for k, col in ipairs(self:get_columns().submobjects) do
    if colors[k] then col:set_color(colors[k]) end
  end
  return self
end

--- Colours row `k` with the k-th colour.
function Matrix:set_row_colors(...)
  local colors = { ... }
  for k, row in ipairs(self:get_rows().submobjects) do
    if colors[k] then row:set_color(colors[k]) end
  end
  return self
end

--- Puts a BackgroundRectangle behind every entry.
function Matrix:add_background_to_entries()
  for _, e in ipairs(self.elements.submobjects) do e:add_background_rectangle() end
  return self
end

--- A matrix of integers.
function M.IntegerMatrix(matrix, opts)
  opts = shallow_copy(opts)
  opts.element_to_mobject = opts.element_to_mobject or M.Integer
  return M.Matrix(matrix, opts)
end

--- A matrix of decimals (`element_to_mobject_config.num_decimal_places`, 1).
function M.DecimalMatrix(matrix, opts)
  opts = shallow_copy(opts)
  opts.element_to_mobject = opts.element_to_mobject or M.DecimalNumber
  opts.element_to_mobject_config = shallow_copy(opts.element_to_mobject_config)
  opts.element_to_mobject_config.num_decimal_places = opts.element_to_mobject_config.num_decimal_places or 1
  return M.Matrix(matrix, opts)
end

--- A matrix whose entries are mobjects already.
function M.MobjectMatrix(matrix, opts)
  opts = shallow_copy(opts)
  opts.element_to_mobject = opts.element_to_mobject or function(mob) return mob end
  return M.Matrix(matrix, opts)
end
