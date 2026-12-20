-- Mobject: the family tree, placement, transforms and style every shape shares.

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local sqrt, sin, cos, atan2, floor, abs, max, PI = math.sqrt, math.sin, math.cos, math.atan2, math.floor, math.abs, math.max, math.pi
local dot, norm, normalize, tovec, vec, rgb = I.dot, I.norm, I.normalize, I.tovec, I.vec, I.rgb
local to_hex, copy_array, count, point_at, proportion_point, resample = I.to_hex, I.copy_array, I.count, I.point_at, I.proportion_point, I.resample

local Mobject = {}
M.Mobject = Mobject

--- The `__index` of a mobject class: `mob[i]` is submobject `i` (manim's
--- `group[i]`), any other key a method of `class`.
local function indexer(class_table)
  return function(m, key)
    if type(key) == 'number' then return rawget(m, 'submobjects')[key] end
    return class_table[key]
  end
end
Mobject.__index = indexer(Mobject)

--- Number of submobjects (manim's `len(group)`). Lua 5.1 ignores `__len`
--- on tables, so `#group` is the array length of the mobject table (0);
--- use `group:len()` or `#group.submobjects`. `__len` is set for a future
--- Lua that honours it.
function Mobject:len() return #self.submobjects end
Mobject.__len = Mobject.len

--- Fields of a leaf that make up its state, copied by snapshots.
local STATE_KEYS = {
  'kind', 'closed', 'stroke_color', 'stroke_width', 'stroke_opacity', 'fill_color',
  'fill_opacity', 'radius', 'text', 'text_width', 'text_height', 'tip_length', 'tip_width',
  'max_tip_ratio', 'dash_length', 'nu', 'nv', 'z_index', 'value', 'fixed_in_frame',
  'billboard', 'gloss', 'vertex_colors', 'role', 'zoom_hidden', 'shade_in_3d',
}

-- `I.drawing` holds the scene time states are read at while drawing, nil
-- while building. Mobjects made while building are marked changed in every
-- scene's set of changed leaves (`I.dirty_sets`), so the next checkpoint
-- snapshots them; before any scene exists they wait in `I.registry`, which
-- a new scene's first checkpoint reads. Nothing keeps every mobject ever
-- made alive: a long scene makes tens of thousands (animation targets,
-- updater copies).
I.registry = {}
I.dirty_sets = {}

--- Marks `leaf` changed for every scene's next checkpoint.
local function mark_dirty(leaf)
  for _, set in ipairs(I.dirty_sets) do set[leaf] = true end
end
I.mark_dirty = mark_dirty

local function register(m)
  if I.drawing then return m end
  if #I.dirty_sets > 0 then mark_dirty(m) else I.registry[#I.registry + 1] = m end
  return m
end

local function new_mobject(kind, fields)
  local m = setmetatable({ kind = kind, points = {}, submobjects = {}, z_index = 0 }, Mobject)
  for k, v in pairs(fields or {}) do m[k] = v end
  return register(m)
end

--- Whether `x` is a mobject rather than a point (a `vec` or `{ x, y, z }`).
function I.is_mobject(x)
  return type(x) == 'table' and type(x.get_critical_point) == 'function'
end

local function class(name, base)
  local c = setmetatable({}, { __index = base or Mobject })
  c.__index = indexer(c)
  c.__len = Mobject.len
  c.__name = name
  return c
end

--- Every leaf (drawn mobject) of the family, in drawing order.
function Mobject:family_leaves(out)
  out = out or {}
  if self.kind ~= 'group' then out[#out + 1] = self end
  for _, sub in ipairs(self.submobjects) do sub:family_leaves(out) end
  return out
end

--- The mobject and all its descendants.
function Mobject:get_family(out)
  out = out or {}
  out[#out + 1] = self
  for _, sub in ipairs(self.submobjects) do sub:get_family(out) end
  return out
end

--- The state of a leaf now: its own fields while building, or its state at
--- the drawing time while drawing (so `always_redraw` sees moving mobjects).
local function current(leaf)
  if I.drawing then return I.drawing.state_of(leaf) or leaf end
  return leaf
end

local function touch(m)
  for _, leaf in ipairs(m:family_leaves()) do
    leaf.version = (leaf.version or 0) + 1
    if not I.drawing then mark_dirty(leaf) end
  end
end

function Mobject:add(...)
  for _, m in ipairs({ ... }) do self.submobjects[#self.submobjects + 1] = m end
  return self
end

function Mobject:remove(...)
  for _, m in ipairs({ ... }) do
    for i = #self.submobjects, 1, -1 do
      if self.submobjects[i] == m then table.remove(self.submobjects, i) end
    end
  end
  return self
end

--- Submobject `i` (1-based), or a group of the submobjects from `i` to `j`.
function Mobject:get(i, j)
  if j then
    local g = M.VGroup()
    for k = i, j do g:add(self.submobjects[k]) end
    return g
  end
  return self.submobjects[i]
end

local function copy_family(self)
  local c = setmetatable({}, getmetatable(self))
  for k, v in pairs(self) do c[k] = v end
  -- Point arrays are copy on write (see `apply_points`).
  c.points = self.points
  c.submobjects = {}
  c.version = nil
  for i, sub in ipairs(self.submobjects) do c.submobjects[i] = copy_family(sub) end
  c.target, c.saved_state = nil, nil
  return register(c)
end

--- A deep copy, family and all.
function Mobject:copy()
  local c = copy_family(self)
  -- Backings copied along with what they back keep backing the copy.
  local old, new = self:get_family(), c:get_family()
  local copied = {}
  for i, m in ipairs(old) do copied[m] = new[i] end
  for _, m in ipairs(new) do
    if m.backing and copied[m.backing] then m.backing = copied[m.backing] end
  end
  return c
end

--- Applies `f(x, y, z) -> x, y, z` to every point of the family.
function Mobject:apply_points(f)
  for _, leaf in ipairs(self:family_leaves()) do
    -- A new array: point arrays are shared by copies and snapshots
    -- (copy on write), so they are never changed in place.
    local p, q = leaf.points, {}
    for i = 1, #p, 3 do q[i], q[i + 1], q[i + 2] = f(p[i], p[i + 1], p[i + 2]) end
    leaf.points = q
  end
  touch(self)
  return self
end

--- Every point of the family as vectors.
function Mobject:get_all_points()
  local out = {}
  for _, leaf in ipairs(self:family_leaves()) do
    if leaf.kind == 'dynamic' then
      local built = leaf.builder()
      for _, p in ipairs(built and built:get_all_points() or {}) do out[#out + 1] = p end
    else
      local p = current(leaf).points
      for i = 1, #p, 3 do out[#out + 1] = vec(p[i], p[i + 1], p[i + 2]) end
    end
  end
  return out
end

--- Bounding box corners `lo, hi` of the family.
function Mobject:get_bounds()
  local lo, hi = vec(math.huge, math.huge, math.huge), vec(-math.huge, -math.huge, -math.huge)
  local any = false
  local function include(a, b)
    any = true
    for d = 1, 3 do
      if a[d] < lo[d] then lo[d] = a[d] end
      if b[d] > hi[d] then hi[d] = b[d] end
    end
  end
  for _, leaf in ipairs(self:family_leaves()) do
    local s = current(leaf)
    local p = s.points
    local r = s.kind == 'dot' and (s.radius or 0) or 0
    -- A redrawn mobject's bounds are those of what it builds now.
    local built = s.kind == 'dynamic' and leaf.builder()
    if built and #built:family_leaves() > 0 then include(built:get_bounds()) end
    for i = 1, #p, 3 do
      any = true
      for d = 1, 3 do
        local v = p[i + d - 1]
        local pad = d < 3 and r or 0
        if v - pad < lo[d] then lo[d] = v - pad end
        if v + pad > hi[d] then hi[d] = v + pad end
      end
    end
  end
  if not any then return vec(), vec() end
  return lo, hi
end

--- The point of the bounding box in `direction` (manim's critical point).
function Mobject:get_critical_point(direction)
  local lo, hi = self:get_bounds()
  local d = tovec(direction or M.ORIGIN)
  local out = vec()
  for i = 1, 3 do
    if d[i] > 0 then out[i] = hi[i] elseif d[i] < 0 then out[i] = lo[i] else out[i] = (lo[i] + hi[i]) / 2 end
  end
  return out
end

function Mobject:get_center() return self:get_critical_point(M.ORIGIN) end
function Mobject:get_top() return self:get_critical_point(M.UP) end
function Mobject:get_bottom() return self:get_critical_point(M.DOWN) end
function Mobject:get_left() return self:get_critical_point(M.LEFT) end
function Mobject:get_right() return self:get_critical_point(M.RIGHT) end
function Mobject:get_corner(direction) return self:get_critical_point(direction) end
function Mobject:get_zenith() return self:get_critical_point(M.OUT) end
function Mobject:get_width() local lo, hi = self:get_bounds() return hi[1] - lo[1] end
function Mobject:get_height() local lo, hi = self:get_bounds() return hi[2] - lo[2] end
function Mobject:get_depth() local lo, hi = self:get_bounds() return hi[3] - lo[3] end
function Mobject:get_x() return self:get_center()[1] end
function Mobject:get_y() return self:get_center()[2] end
function Mobject:get_z() return self:get_center()[3] end

--- First and last point of the first leaf's path.
function Mobject:get_start()
  local leaf = self:family_leaves()[1]
  if not leaf then return vec() end
  return point_at(current(leaf).points, 1)
end

function Mobject:get_end()
  local leaves = self:family_leaves()
  local leaf = leaves[#leaves]
  if not leaf then return vec() end
  local p = current(leaf).points
  return point_at(p, count(p))
end

function Mobject:get_start_and_end() return self:get_start(), self:get_end() end

--- The direction from start to end, scaled to the length.
function Mobject:get_vector() return self:get_end() - self:get_start() end
function Mobject:get_length() return norm(self:get_vector()) end
function Mobject:get_angle() local v = self:get_vector() return atan2(v[2], v[1]) end

--- The point a fraction `t` along the first leaf's path.
function Mobject:point_from_proportion(t)
  local leaf = self:family_leaves()[1]
  if not leaf then return vec() end
  local s = current(leaf)
  return proportion_point(s.points, s.closed, t)
end

function Mobject:shift(...)
  local args = { ... }
  local v = vec()
  for _, a in ipairs(args) do v = v + tovec(a) end
  return self:apply_points(function(x, y, z) return x + v[1], y + v[2], z + v[3] end)
end

--- Moves the mobject so that its `aligned_edge` point sits at `target`
--- (a point or a mobject's matching point).
function Mobject:move_to(target, aligned_edge)
  aligned_edge = aligned_edge or M.ORIGIN
  local point = I.is_mobject(target) and target:get_critical_point(aligned_edge) or tovec(target)
  return self:shift(point - self:get_critical_point(aligned_edge))
end

function Mobject:set_x(x) return self:shift(vec(x - self:get_x(), 0, 0)) end
function Mobject:set_y(y) return self:shift(vec(0, y - self:get_y(), 0)) end
function Mobject:set_z(z) return self:shift(vec(0, 0, z - self:get_z())) end
function Mobject:center() return self:move_to(M.ORIGIN) end

local function about(self, opts)
  opts = opts or {}
  if opts.about_point then return tovec(opts.about_point) end
  if opts.about_edge then return self:get_critical_point(opts.about_edge) end
  return self:get_center()
end

--- Scales about the centre (or `opts.about_point` / `opts.about_edge`).
function Mobject:scale(factor, opts)
  local c = about(self, opts)
  local f = type(factor) == 'table' and tovec(factor) or vec(factor, factor, factor)
  for _, leaf in ipairs(self:family_leaves()) do
    if leaf.radius then leaf.radius = leaf.radius * abs(f[1]) end
  end
  return self:apply_points(function(x, y, z)
    return c[1] + (x - c[1]) * f[1], c[2] + (y - c[2]) * f[2], c[3] + (z - c[3]) * f[3]
  end)
end

function Mobject:stretch(factor, dim, opts)
  local f = vec(1, 1, 1)
  f[dim] = factor
  return self:scale(f, opts)
end

function Mobject:set_width(width, stretch)
  local w = self:get_width()
  if w == 0 then return self end
  if stretch then return self:stretch(width / w, 1) end
  return self:scale(width / w)
end

function Mobject:set_height(height, stretch)
  local h = self:get_height()
  if h == 0 then return self end
  if stretch then return self:stretch(height / h, 2) end
  return self:scale(height / h)
end

function Mobject:stretch_to_fit_width(width) return self:set_width(width, true) end
function Mobject:stretch_to_fit_height(height) return self:set_height(height, true) end

--- Takes the place of `mob`: scaled to its size along `dim_to_match` (1,
--- the width, by default) or `stretch`ed to its width and height, and
--- centred on it.
function Mobject:replace(mob, dim_to_match, stretch)
  if stretch then
    self:stretch_to_fit_width(mob:get_width())
    self:stretch_to_fit_height(mob:get_height())
  elseif (dim_to_match or 1) == 2 then
    self:set_height(mob:get_height())
  else
    self:set_width(mob:get_width())
  end
  return self:move_to(mob:get_center())
end

function Mobject:match_width(other) return self:set_width(other:get_width()) end
function Mobject:match_height(other) return self:set_height(other:get_height()) end

--- Rodrigues' rotation of `p` about the unit `axis`.
local function rotate_point(p, angle, axis, c)
  local x, y, z = p[1] - c[1], p[2] - c[2], p[3] - c[3]
  local kx, ky, kz = axis[1], axis[2], axis[3]
  local co, si = cos(angle), sin(angle)
  local d = kx * x + ky * y + kz * z
  local rx = x * co + (ky * z - kz * y) * si + kx * d * (1 - co)
  local ry = y * co + (kz * x - kx * z) * si + ky * d * (1 - co)
  local rz = z * co + (kx * y - ky * x) * si + kz * d * (1 - co)
  return c[1] + rx, c[2] + ry, c[3] + rz
end

--- Rotates by `angle` about `opts.axis` (OUT) through the centre or `opts.about_point`.
function Mobject:rotate(angle, opts)
  opts = opts or {}
  local axis = normalize(tovec(opts.axis or M.OUT))
  local c = about(self, opts)
  return self:apply_points(function(x, y, z) return rotate_point({ x, y, z }, angle, axis, c) end)
end

function Mobject:flip(axis, opts)
  opts = opts or {}
  opts.axis = axis or M.UP
  return self:rotate(PI, opts)
end

--- Applies a 2x2 or 3x3 matrix (rows, or a `mat` Matrix) about the origin.
function Mobject:apply_matrix(matrix, opts)
  local m = M.matrix3(matrix)
  local c = opts and opts.about_point and tovec(opts.about_point) or vec()
  return self:apply_points(function(x, y, z)
    x, y, z = x - c[1], y - c[2], z - c[3]
    return c[1] + m[1][1] * x + m[1][2] * y + m[1][3] * z,
      c[2] + m[2][1] * x + m[2][2] * y + m[2][3] * z,
      c[3] + m[3][1] * x + m[3][2] * y + m[3][3] * z
  end)
end

--- Applies `f(point) -> point` to every point (manim's apply_function).
function Mobject:apply_function(f)
  return self:apply_points(function(x, y, z)
    local p = f(vec(x, y, z))
    return p[1], p[2], p[3] or 0
  end)
end

--- Applies `f(x, y) -> u, v` to points seen as complex numbers `x + iy`.
function Mobject:apply_complex_function(f)
  return self:apply_points(function(x, y, z)
    local u, v = f(x, y)
    return u, v, z
  end)
end

--- Adds points along every straight segment, so curving maps bend lines.
function Mobject:prepare_for_nonlinear_transform(n)
  n = n or 50
  for _, leaf in ipairs(self:family_leaves()) do
    if (leaf.kind == 'path' or leaf.kind == 'arrow') and count(leaf.points) >= 2 and count(leaf.points) < n then
      leaf.points = resample(leaf.points, leaf.closed, max(n, count(leaf.points)))
    end
  end
  touch(self)
  return self
end

--- Places the mobject next to a point or mobject in `direction`, `buff` apart.
function Mobject:next_to(target, direction, buff, aligned_edge)
  direction = tovec(direction or M.RIGHT)
  buff = buff or M.DEFAULT_MOBJECT_TO_MOBJECT_BUFF
  aligned_edge = tovec(aligned_edge or M.ORIGIN)
  local key = aligned_edge - direction
  local point = I.is_mobject(target) and target:get_critical_point(aligned_edge + direction) or tovec(target)
  local here = self:get_critical_point(key)
  return self:shift(point + direction * buff - here)
end

--- Moves to the frame edge in `direction`.
function Mobject:to_edge(direction, buff)
  direction = tovec(direction or M.LEFT)
  buff = buff or M.DEFAULT_MOBJECT_TO_EDGE_BUFF
  local target = vec(direction[1] * I.frame_radii[1], direction[2] * I.frame_radii[2], 0)
  local here = self:get_critical_point(direction)
  local shift = target - here - direction * buff
  for i = 1, 3 do if direction[i] == 0 then shift[i] = 0 end end
  return self:shift(shift)
end

function Mobject:to_corner(direction, buff) return self:to_edge(direction or M.DL, buff) end

--- Lines up the `direction` edge with the same edge of `target`.
function Mobject:align_to(target, direction)
  direction = tovec(direction)
  local point = I.is_mobject(target) and target:get_critical_point(direction) or tovec(target)
  local here = self:get_critical_point(direction)
  local shift = vec()
  for i = 1, 3 do if direction[i] ~= 0 then shift[i] = point[i] - here[i] end end
  return self:shift(shift)
end

--- Lays the submobjects out in a row along `direction`, centred.
function Mobject:arrange(direction, buff, opts)
  direction = tovec(direction or M.RIGHT)
  buff = buff or M.DEFAULT_MOBJECT_TO_MOBJECT_BUFF
  local subs = self.submobjects
  for i = 2, #subs do subs[i]:next_to(subs[i - 1], direction, buff, opts and opts.aligned_edge) end
  if not (opts and opts.center == false) then self:center() end
  return self
end

--- Lays the submobjects out in a grid of `opts.rows` or `opts.cols` (also
--- `n_rows`/`n_cols`), cells as big as the largest submobject, `buff` (or
--- `h_buff`/`v_buff`) apart, filled row by row unless `fill_rows_first =
--- false`, each on its cell's `aligned_edge` (centred by default).
function Mobject:arrange_in_grid(opts)
  opts = opts or {}
  local n = #self.submobjects
  local rows_given, cols_given = opts.rows or opts.n_rows, opts.cols or opts.n_cols
  local cols = cols_given or (rows_given and math.ceil(n / rows_given)) or math.ceil(sqrt(n))
  local rows = rows_given or math.ceil(n / cols)
  local buff = opts.buff or M.MED_SMALL_BUFF
  local h_buff, v_buff = opts.h_buff or buff, opts.v_buff or buff
  local edge = opts.aligned_edge and tovec(opts.aligned_edge)
  local w, h = 0, 0
  for _, s in ipairs(self.submobjects) do w, h = max(w, s:get_width()), max(h, s:get_height()) end
  for i, s in ipairs(self.submobjects) do
    local r, c = floor((i - 1) / cols), (i - 1) % cols
    if opts.fill_rows_first == false then c, r = floor((i - 1) / rows), (i - 1) % rows end
    local center = vec(c * (w + h_buff), -r * (h + v_buff), 0)
    -- `aligned_edge`: each submobject on that edge of its cell (manimgl).
    if edge then
      s:move_to(center + vec(edge[1] * w / 2, edge[2] * h / 2, 0), edge)
    else
      s:move_to(center)
    end
  end
  return self:center()
end

local function each_leaf(self, f)
  for _, leaf in ipairs(self:family_leaves()) do f(leaf) end
  touch(self)
  return self
end

-- The leaves colouring goes to: BackgroundRectangles in the family keep
-- their colour, as in manim (colouring a matrix column or a label on a
-- backing must not paint the backing), unless one is coloured itself.
local function coloured_leaves(self)
  local out = {}
  for _, leaf in ipairs(self:family_leaves()) do
    if not leaf.backing or leaf == self then out[#out + 1] = leaf end
  end
  return out
end

--- Sets stroke and fill colour (fill only where there is fill). Backings
--- (BackgroundRectangle) inside the mobject keep theirs.
function Mobject:set_color(color)
  local c = rgb(color)
  for _, leaf in ipairs(coloured_leaves(self)) do
    leaf.stroke_color = c
    leaf.fill_color = c
    leaf.vertex_colors = nil
  end
  touch(self)
  return self
end

--- The colour of the first leaf that is not a backing.
function Mobject:get_color()
  local leaf = coloured_leaves(self)[1] or self:family_leaves()[1]
  if not leaf then return M.WHITE end
  local s = current(leaf)
  local c = (s.stroke_width or 0) > 0 and s.stroke_color or s.fill_color or s.stroke_color
  return to_hex(c or { 1, 1, 1 })
end

--- Colours the leaves (not backings) along a gradient through the given
--- colours.
function Mobject:set_color_by_gradient(...)
  local leaves = coloured_leaves(self)
  local list = M.color_gradient({ ... }, #leaves)
  for i, leaf in ipairs(leaves) do
    leaf.stroke_color, leaf.fill_color = rgb(list[i]), rgb(list[i])
  end
  touch(self)
  return self
end

function Mobject:set_stroke(color, width, opacity)
  if type(color) == 'table' and getmetatable(color) == nil and (color.color or color.width or color.opacity) then
    color, width, opacity = color.color, color.width, color.opacity
  end
  return each_leaf(self, function(leaf)
    if color then leaf.stroke_color = rgb(color) end
    if width then leaf.stroke_width = width end
    if opacity then leaf.stroke_opacity = opacity end
  end)
end

function Mobject:set_fill(color, opacity)
  if type(color) == 'table' and getmetatable(color) == nil and (color.color or color.opacity) then
    color, opacity = color.color, color.opacity
  end
  return each_leaf(self, function(leaf)
    if color then leaf.fill_color, leaf.vertex_colors = rgb(color), nil end
    if opacity then leaf.fill_opacity = opacity end
  end)
end

--- Sets stroke and fill opacity together.
function Mobject:set_opacity(opacity)
  return each_leaf(self, function(leaf)
    leaf.stroke_opacity = opacity
    -- `filled` remembers a fill faded to 0, so fading back in restores it
    -- (pi creatures' eyes and bodies vanished for good after a fade to 0).
    if (leaf.fill_opacity or 0) > 0 then leaf.filled = true end
    if leaf.kind == 'text' or leaf.filled or leaf.kind == 'dot' or leaf.kind == 'surface' then
      leaf.fill_opacity = opacity
    end
  end)
end

--- Darkens towards black by `darkness` (0.5 by default).
function Mobject:fade(darkness)
  darkness = darkness or 0.5
  return each_leaf(self, function(leaf)
    leaf.stroke_opacity = (leaf.stroke_opacity or 1) * (1 - darkness)
    leaf.fill_opacity = (leaf.fill_opacity or 0) * (1 - darkness)
  end)
end

--- Puts a BackgroundRectangle (`opts` as for it) behind the mobject, as its
--- first submobject; kept in `background_rectangle`.
function Mobject:add_background_rectangle(opts)
  local back = M.BackgroundRectangle(self, opts)
  table.insert(self.submobjects, 1, back)
  self.background_rectangle = back
  return self
end

function Mobject:set_z_index(z)
  return each_leaf(self, function(leaf) leaf.z_index = z end)
end

--- Keeps the mobject facing the viewer at a fixed place on screen in 3D scenes.
function Mobject:fix_in_frame()
  return each_leaf(self, function(leaf) leaf.fixed_in_frame = true end)
end

--- A copy to set up and then animate to with MoveToTarget.
function Mobject:generate_target()
  self.target = self:copy()
  return self.target
end

function Mobject:save_state()
  self.saved_state = self:copy()
  return self
end

--- Takes `other`'s shape and style, leaf by leaf, without animating (manim's
--- `become`, or a Transform's end state); extra leaves of `other` are
--- added as copies. Returns self.
function Mobject:become(other)
  local leaves, targets = self:family_leaves(), other:family_leaves()
  for i, leaf in ipairs(leaves) do
    local t = targets[i] or targets[#targets]
    if t then
      for _, key in ipairs(STATE_KEYS) do leaf[key] = t[key] end
      leaf.points = t.points
    end
  end
  for i = #leaves + 1, #targets do self:add(targets[i]:copy()) end
  touch(self)
  return self
end

--- Restores what `save_state` saved (Restore animates it).
function Mobject:restore()
  if not self.saved_state then return self end
  local leaves, saved = self:family_leaves(), self.saved_state:family_leaves()
  for i, leaf in ipairs(leaves) do
    local s = saved[i]
    if s then
      for _, key in ipairs(STATE_KEYS) do leaf[key] = s[key] end
      leaf.points = copy_array(s.points)
    end
  end
  touch(self)
  return self
end

--- Moves a line-like mobject so it runs from `start` to `end_`.
function Mobject:put_start_and_end_on(start, end_)
  local s, e = self:get_start(), self:get_end()
  start, end_ = tovec(start), tovec(end_)
  local cur, new = e - s, end_ - start
  local cl, nl = norm(cur), norm(new)
  if cl == 0 then
    return self:apply_points(function() return start[1], start[2], start[3] end)
  end
  local scale = nl / cl
  local a1, a2 = atan2(cur[2], cur[1]), atan2(new[2], new[1])
  self:shift(-s)
  self:scale(scale, { about_point = M.ORIGIN })
  self:rotate(a2 - a1, { about_point = M.ORIGIN })
  return self:shift(start)
end

--- The `.animate` builder: `m:animate():shift(RIGHT):set_color(RED)` is an
--- animation to the result of those calls.
function Mobject:animate(opts)
  return M._MethodAnimation(self, opts)
end

I.Mobject, I.STATE_KEYS, I.class, I.current, I.new_mobject, I.rotate_point = Mobject, STATE_KEYS, class, current, new_mobject, rotate_point
I.touch = touch
