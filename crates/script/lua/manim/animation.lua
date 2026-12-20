-- Animations. Each captures start (and end) states when its play begins and
-- returns the leaf states to draw for any progress, so a frame never depends
-- on the frames before it.

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local sin, cos, floor, min, max, PI, TAU, unpack = math.sin, math.cos, math.floor, math.min, math.max, math.pi, 2 * math.pi, unpack or table.unpack
local dot, normalize, tovec, vec, lerp_rgb, rgb = I.dot, I.normalize, I.tovec, I.vec, I.lerp_rgb, I.rgb
local smooth, copy_array, count, partial_path, point_at, resample = I.smooth, I.copy_array, I.count, I.partial_path, I.point_at, I.resample
local Mobject, STATE_KEYS, rotate_point = I.Mobject, I.STATE_KEYS, I.rotate_point

local Animation = {}
Animation.__index = Animation
M.Animation = Animation

--- Fields every animation reads from its options.
local function animation(class_table, mob, opts)
  opts = opts or {}
  local a = setmetatable({}, class_table)
  a.mobject = mob
  a.run_time = opts.run_time or 1
  a.rate_func = opts.rate_func or smooth
  a.lag_ratio = opts.lag_ratio or 0
  a.opts = opts
  return a
end

--- Ends animation `a` in `scene`; with `remover = true` in its options the
--- animated mobject leaves the scene too (manim's `remover=True`).
function I.finish_animation(a, scene)
  a:_finish(scene)
  if a.opts and a.opts.remover and a.mobject then scene:remove(a.mobject) end
end

local function anim_class(base)
  local c = setmetatable({}, { __index = base or Animation })
  c.__index = c
  return c
end

--- A snapshot of a leaf's state. Point arrays are never changed in place
--- (`apply_points` makes new ones), so snapshots share them: a long scene
--- keeps one array per distinct shape, not one per checkpoint.
local function snapshot(leaf)
  local s = { points = leaf.points, source = leaf }
  for _, key in ipairs(STATE_KEYS) do s[key] = leaf[key] end
  s.builder = leaf.builder
  s.tube = leaf.tube
  return s
end

local function snapshot_family(mob)
  local out = {}
  for _, leaf in ipairs(mob:family_leaves()) do out[#out + 1] = snapshot(leaf) end
  return out
end

--- Copies a snapshot's state back onto its leaf.
local function restore_leaf(leaf, s)
  for _, key in ipairs(STATE_KEYS) do leaf[key] = s[key] end
  leaf.points = s.points
  leaf.version = (leaf.version or 0) + 1
  if not I.drawing then I.mark_dirty(leaf) end
end

--- Alpha of submobject `i` of `n` with `lag` (manim's lag_ratio).
local function sub_alpha(alpha, i, n, lag)
  if lag == 0 or n <= 1 then return alpha end
  local full = (n - 1) * lag + 1
  return max(0, min(1, alpha * full - (i - 1) * lag))
end
I.sub_alpha = sub_alpha

local function with_opacity(s, factor)
  local c = {}
  for k, v in pairs(s) do c[k] = v end
  c.stroke_opacity = (s.stroke_opacity or 1) * factor
  c.fill_opacity = (s.fill_opacity or 0) * factor
  return c
end

local function lerp(a, b, t) return a + (b - a) * t end

--- Points moving from `pa` to `pb` along arcs of `arc.angle` radians about
--- `arc.axis` (manim's path_along_arc), at progress `t`.
local function along_arc(pa, pb, t, arc)
  local axis = normalize(tovec(arc.axis or M.OUT))
  local half_tan = math.tan(arc.angle / 2)
  local out = {}
  for i = 1, #pa, 3 do
    local a, b = vec(pa[i], pa[i + 1], pa[i + 2]), vec(pb[i], pb[i + 1], pb[i + 2])
    local half = (b - a) / 2
    local centre = a + half + I.cross(axis, half) / half_tan
    out[i], out[i + 1], out[i + 2] = rotate_point(a, arc.angle * t, axis, centre)
  end
  return out
end

--- Interpolated state between two snapshots of the same shape, straight or
--- along `arc` (`{ angle, axis }`).
local function interpolate_state(a, b, t, arc)
  local s = {}
  for k, v in pairs(b) do s[k] = v end
  local pa, pb = a.points, b.points
  local pts = {}
  if #pa == #pb and arc and math.abs(arc.angle) > 1e-6 then
    pts = along_arc(pa, pb, t, arc)
  elseif #pa == #pb then
    for i = 1, #pa do pts[i] = pa[i] + (pb[i] - pa[i]) * t end
  else
    pts = t < 0.5 and pa or pb
  end
  s.points = pts
  s.source = a.source
  for _, key in ipairs({ 'stroke_width', 'stroke_opacity', 'fill_opacity', 'radius', 'tip_length', 'value' }) do
    if a[key] and b[key] then s[key] = lerp(a[key], b[key], t) end
  end
  if a.stroke_color and b.stroke_color then s.stroke_color = lerp_rgb(a.stroke_color, b.stroke_color, t) end
  if a.fill_color and b.fill_color then s.fill_color = lerp_rgb(a.fill_color, b.fill_color, t) end
  return s
end

local MORPHABLE = { path = true, arrow = true, dot = true, text = true, surface = true }

--- A surface snapshot's grid of points resampled bilinearly to `nu` by `nv`.
local function resample_surface(s, nu, nv)
  if s.nu == nu and s.nv == nv then return s end
  local c = {}
  for k, v in pairs(s) do c[k] = v end
  local pts, row = s.points, s.nu + 1
  local function at(i, j, d) return pts[3 * (j * row + i) + d] end
  local out = {}
  for j = 0, nv do
    local y = j / nv * s.nv
    local j0 = min(floor(y), s.nv - 1)
    local fy = y - j0
    for i = 0, nu do
      local x = i / nu * s.nu
      local i0 = min(floor(x), s.nu - 1)
      local fx = x - i0
      for d = 1, 3 do
        local bottom = at(i0, j0, d) + (at(i0 + 1, j0, d) - at(i0, j0, d)) * fx
        local top = at(i0, j0 + 1, d) + (at(i0 + 1, j0 + 1, d) - at(i0, j0 + 1, d)) * fx
        out[#out + 1] = bottom + (top - bottom) * fy
      end
    end
  end
  c.points, c.nu, c.nv, c.vertex_colors = out, nu, nv, nil
  return c
end

--- Brings two snapshots to the same number of points so they can morph.
local function align_pair(a, b)
  if not (MORPHABLE[a.kind] and MORPHABLE[b.kind]) then return a, b end
  if a.kind == 'surface' and b.kind == 'surface' then
    local nu, nv = max(a.nu, b.nu), max(a.nv, b.nv)
    return resample_surface(a, nu, nv), resample_surface(b, nu, nv)
  end
  if a.kind == 'surface' or b.kind == 'surface' then return a, b end
  local na, nb = count(a.points), count(b.points)
  if na == nb and a.closed == b.closed then return a, b end
  local n = max(na, nb, 2)
  local ca, cb = {}, {}
  for k, v in pairs(a) do ca[k] = v end
  for k, v in pairs(b) do cb[k] = v end
  ca.points, cb.points = resample(a.points, a.closed, n + (a.closed and 1 or 0)),
    resample(b.points, b.closed, n + (b.closed and 1 or 0))
  if a.closed ~= b.closed then
    ca.closed, cb.closed = false, false
  elseif a.closed then
    -- Resampling closed loops repeats the first point at the end; drop it.
    for _ = 1, 3 do table.remove(ca.points) table.remove(cb.points) end
  end
  return ca, cb
end

--- A snapshot collapsed to a point, for leaves that appear from nothing.
local function collapsed(s, at)
  local c = {}
  for k, v in pairs(s) do c[k] = v end
  local pts = {}
  for i = 1, #s.points, 3 do pts[i], pts[i + 1], pts[i + 2] = at[1], at[2], at[3] end
  c.points = pts
  c.stroke_opacity, c.fill_opacity = 0, 0
  if c.radius then c.radius = 0 end
  return c
end

local function center_of(states)
  local lo, hi = vec(math.huge, math.huge, math.huge), vec(-math.huge, -math.huge, -math.huge)
  for _, s in ipairs(states) do
    for i = 1, #s.points, 3 do
      for d = 1, 3 do
        lo[d] = min(lo[d], s.points[i + d - 1])
        hi[d] = max(hi[d], s.points[i + d - 1])
      end
    end
  end
  if lo[1] == math.huge then return vec() end
  return (lo + hi) / 2
end

--- The state tree of a mobject: the mobject, its own snapshot (unless it
--- is a group) and the trees of its submobjects.
local function state_tree(mob)
  local node = { mob = mob, state = mob.kind ~= 'group' and snapshot(mob) or nil, children = {} }
  for i, sub in ipairs(mob.submobjects) do node.children[i] = state_tree(sub) end
  return node
end

--- A copy of tree `node`. On the source side (`new`) it is a piece the
--- mobject gains (no leaf draws its states); on the target side it still
--- names the target mobject it copies.
local function copy_tree(node, new)
  local c = { mob = not new and node.mob or nil, leaf_only = node.leaf_only, new = new, children = {} }
  if node.state then
    local s = {}
    for k, v in pairs(node.state) do s[k] = v end
    if new then s.source = nil end
    c.state = s
  end
  for i, child in ipairs(node.children) do c.children[i] = copy_tree(child, new) end
  return c
end

--- Tree `node` collapsed to the point `at`, invisible, with no sources: what
--- an empty side morphs from or into (manim's null point mobjects).
local function collapsed_tree(node, at)
  local c = { new = true, children = {} }
  if node.state then
    c.state = collapsed(node.state, at)
    c.state.source = nil
  end
  for i, child in ipairs(node.children) do c.children[i] = collapsed_tree(child, at) end
  return c
end

--- `node`'s children padded to `n` as manim's `add_n_more_submobjects`:
--- each child is followed by the copies split off it (repeated as evenly
--- as possible), and a node without children grows `other`'s children
--- from its centre.
local function padded_children(node, n, other, at, from_side)
  local children = node.children
  local curr = #children
  if curr >= n then return children end
  local out = {}
  if curr == 0 then
    for i, child in ipairs(other) do out[i] = collapsed_tree(child, at) end
    return out
  end
  local split = {}
  for k = 0, n - 1 do
    local i = floor(k * curr / n) + 1
    split[i] = (split[i] or 0) + 1
  end
  for i, child in ipairs(children) do
    out[#out + 1] = child
    for _ = 2, split[i] or 1 do out[#out + 1] = copy_tree(child, from_side) end
  end
  return out
end

--- Aligns two state trees as manim's `align_family` (after
--- `null_point_align`): a mobject with points paired with a group joins
--- that group's level as its first child, children are paired in order
--- after padding the shorter list, recursively. Appends the leaf state
--- pairs to `out.from`/`out.to`, and to `out.rebuilds` each source mobject
--- whose submobjects the padding changed, with its new children paired
--- with their targets. `ca`/`cb` are the fallback centres.
local function align_trees(a, b, ca, cb, out)
  local pushed = false
  if a.state and not b.state then
    a = { mob = a.mob, new = a.new, children = { { state = a.state, children = {}, itself = true }, unpack(a.children) } }
    pushed = true
  elseif b.state and not a.state then
    b = { mob = b.mob, children = { { mob = b.mob, leaf_only = true, state = b.state, children = {} }, unpack(b.children) } }
  end
  if a.state then
    out.from[#out.from + 1], out.to[#out.to + 1] = a.state, b.state
  end
  local n = max(#a.children, #b.children)
  local at_a = a.state and center_of({ a.state }) or ca
  local at_b = b.state and center_of({ b.state }) or cb
  local ac = padded_children(a, n, b.children, at_a, true)
  local bc = padded_children(b, n, a.children, at_b, false)
  if a.mob and not a.new and (pushed or #a.children < n) then
    local kids = {}
    for i = 1, n do kids[i] = { node = ac[i], target = bc[i] } end
    out.rebuilds[#out.rebuilds + 1] = { mob = a.mob, kids = kids }
  end
  for i = 1, n do align_trees(ac[i], bc[i], ca, cb, out) end
end

--- Pairs the leaf states of two mobjects' families as manim aligns them
--- (structure by structure, not by flat order), each pair resampled to the
--- same number of points once (not every frame). A `from` state without a
--- source is a piece the mobject gains; a `to` state without one is a
--- piece that shrinks away. Also returns the structure changes to make at
--- the end (see `align_trees`).
local function align_families(mob, target, start_states, end_states)
  local out = { from = {}, to = {}, rebuilds = {} }
  align_trees(state_tree(mob), state_tree(target), center_of(start_states), center_of(end_states), out)
  local a, b = {}, {}
  for i = 1, #out.from do a[i], b[i] = align_pair(out.from[i], out.to[i]) end
  return a, b, out.rebuilds
end

--- Gives each source mobject the submobjects alignment padded it to, in
--- manim's order: pieces it gains are copies of their targets.
local function rebuild_structure(rebuilds)
  for _, r in ipairs(rebuilds) do
    local subs = {}
    for _, kid in ipairs(r.kids) do
      if kid.node.itself then
        -- The mobject's own points (manim pushes a copy into its
        -- submobjects; here the mobject keeps them).
      elseif not kid.node.new then
        subs[#subs + 1] = kid.node.mob
      elseif kid.target.mob then
        local piece = kid.target.mob:copy()
        -- A target with points that was pushed into its own group: only
        -- its points, its submobjects pair on their own.
        if kid.target.leaf_only then piece.submobjects = {} end
        subs[#subs + 1] = piece
      end
    end
    r.mob.submobjects = subs
  end
end

--- How far a crossfade from one text to another has gone at morph progress
--- `t`: the old text alone over the first quarter, the new one alone over
--- the last (smoothly between). manim morphs the glyph outlines, so a
--- transform's frames show one formula, not two stacked at half opacity;
--- a linear crossfade showed both for the whole run (glyphs looked garbled
--- in any frame caught mid-transform).
local function crossfade(t)
  local x = min(1, max(0, (t - 0.25) / 0.5))
  return x * x * (3 - 2 * x)
end

--- States morphing pairwise from `a` to `b` at `t`, text crossfading.
local function morph(a, b, t, lag, arc)
  local out = {}
  for i = 1, #a do
    local ti = sub_alpha(t, i, #a, lag or 0)
    local s, e = align_pair(a[i], b[i])
    if s.kind == e.kind and (s.kind ~= 'text' or s.text == e.text) then
      out[#out + 1] = interpolate_state(s, e, ti, arc)
    elseif s.kind == 'text' or e.kind == 'text' or s.kind ~= e.kind then
      local moving_s = interpolate_state(s, { points = #s.points == #e.points and e.points or s.points }, ti)
      for k, v in pairs(s) do if moving_s[k] == nil then moving_s[k] = v end end
      moving_s.points = #s.points == #e.points and moving_s.points or s.points
      out[#out + 1] = with_opacity(moving_s, 1 - crossfade(ti))
      local moving_e = {}
      for k, v in pairs(e) do moving_e[k] = v end
      if #s.points == #e.points then
        local pts = {}
        for k = 1, #e.points do pts[k] = s.points[k] + (e.points[k] - s.points[k]) * ti end
        moving_e.points = pts
      end
      moving_e.source = nil
      out[#out + 1] = with_opacity(moving_e, crossfade(ti))
    end
  end
  return out
end

function Animation:_begin(scene) end
function Animation:_finish(scene) end
--- Leaf states to draw at `alpha` (after the rate function).
function Animation:_states(alpha) return {} end
--- Leaves this animation draws itself while it runs.
function Animation:_claims()
  return self.start_states and self.mobject:family_leaves() or {}
end

--- Morphs a mobject into a target's shape and style; `opts.path_arc`
--- (radians, about `opts.path_arc_axis`, OUT) moves points along arcs.
local Transform = anim_class()

function M.Transform(mob, target, opts)
  local a = animation(Transform, mob, opts)
  a.target = target
  return a
end

function Transform:_target() return self.target end

function Transform:_begin(scene)
  scene:_ensure_added(self.mobject)
  self.start_states = snapshot_family(self.mobject)
  self.claimed = self.mobject:family_leaves()
  local target = self:_target()
  self.end_states = snapshot_family(target)
  self.from, self.to, self.rebuilds = align_families(self.mobject, target, self.start_states, self.end_states)
end

function Transform:_finish()
  -- A rate function that ends where it began (there_and_back, wiggle)
  -- leaves the mobject as it was, as in manim.
  if math.abs(self.rate_func(1)) < 1e-9 then return end
  -- The mobject takes the target's shape piece by piece, as aligned: its
  -- leaves become their target pieces (or shrink away), and pieces split
  -- off it join it, in manim's order, as copies of their targets.
  for i, s in ipairs(self.from) do
    if s.source then
      local t = self.to[i]
      restore_leaf(s.source, t.source and snapshot(t.source) or t)
    end
  end
  rebuild_structure(self.rebuilds)
end

function Transform:_states(alpha)
  local arc = self.opts.path_arc and { angle = self.opts.path_arc, axis = self.opts.path_arc_axis }
  return morph(self.from, self.to, alpha, self.lag_ratio, arc)
end
function Transform:_claims() return self.claimed or {} end

--- Morphs `mob` into `target`, which replaces it in the scene.
function M.ReplacementTransform(mob, target, opts)
  local a = M.Transform(mob, target, opts)
  a._finish = function(self, scene)
    scene:remove(self.mobject)
    scene:add(self.target)
  end
  return a
end

--- A copy of `mob` morphs into `target`, which stays.
function M.TransformFromCopy(mob, target, opts)
  local a = M.Transform(mob:copy(), target, opts)
  a._finish = function(self, scene)
    scene:remove(self.mobject)
    scene:add(self.target)
  end
  return a
end

M.FadeTransform = M.ReplacementTransform
M.TransformMatchingTex = M.ReplacementTransform
M.TransformMatchingShapes = M.ReplacementTransform

--- Transform to `mob.target`, set up with `generate_target`.
function M.MoveToTarget(mob, opts)
  local a = M.Transform(mob, mob.target, opts)
  return a
end

function M.Restore(mob, opts)
  return M.Transform(mob, mob.saved_state, opts)
end

--- Transform to a copy with `f` applied: `f(copy)` changes it in place.
function M.ApplyMethod(mob, f, opts)
  local a = M.Transform(mob, nil, opts)
  a._target = function(self)
    if not self.built then
      self.built = mob:copy()
      f(self.built)
    end
    return self.built
  end
  return a
end

--- Applies a matrix with every point moving in a straight line.
function M.ApplyMatrix(matrix, mob, opts)
  return M.ApplyMethod(mob, function(c) c:apply_matrix(matrix, opts) end, opts)
end

function M.ApplyFunction(f, mob, opts)
  return M.ApplyMethod(mob, function(c)
    local result = f(c)
    if result and result ~= c then
      for i, leaf in ipairs(c:family_leaves()) do
        local r = result:family_leaves()[i]
        if r then restore_leaf(leaf, snapshot(r)) end
      end
    end
  end, opts)
end

function M.ApplyPointwiseFunction(f, mob, opts)
  return M.ApplyMethod(mob, function(c) c:apply_function(f) end, opts)
end

function M.ApplyComplexFunction(f, mob, opts)
  return M.ApplyMethod(mob, function(c) c:apply_complex_function(f) end, opts)
end

function M.Rotate(mob, angle, opts)
  opts = opts or {}
  local a = M.Transform(mob, nil, opts)
  a._target = function(self)
    if not self.built then self.built = mob:copy():rotate(angle, opts) end
    return self.built
  end
  -- Points travel along arcs rather than chords.
  a._states = function(self, alpha)
    local c = {}
    local axis = normalize(tovec(opts.axis or M.OUT))
    local center = opts.about_point and tovec(opts.about_point) or center_of(self.start_states)
    for _, s in ipairs(self.start_states) do
      local r = {}
      for k, v in pairs(s) do r[k] = v end
      local pts = {}
      for i = 1, #s.points, 3 do
        pts[i], pts[i + 1], pts[i + 2] = rotate_point({ s.points[i], s.points[i + 1], s.points[i + 2] },
          angle * alpha, axis, center)
      end
      r.points = pts
      c[#c + 1] = r
    end
    return c
  end
  return a
end
M.Rotating = M.Rotate

--- The `.animate` proxy: method calls are recorded and replayed on a copy.
local MethodAnimation = {}

function M._MethodAnimation(mob, opts)
  local a = M.Transform(mob, nil, opts)
  a.calls = {}
  a._target = function(self)
    if not self.built then
      self.built = mob:copy()
      for _, call in ipairs(self.calls) do self.built[call[1]](self.built, unpack(call[2], 1, call[3])) end
    end
    return self.built
  end
  return setmetatable(a, MethodAnimation)
end
MethodAnimation.__index = function(self, key)
  local value = Transform[key]
  if value ~= nil then return value end
  if Mobject[key] or (self.mobject and self.mobject[key]) then
    return function(proxy, ...)
      local calls = rawget(proxy, 'calls')
      calls[#calls + 1] = { key, { ... }, select('#', ...) }
      return proxy
    end
  end
  return nil
end

--- Draws the stroke along the path (and fades the fill in).
local Create = anim_class()

function M.Create(mob, opts)
  return animation(Create, mob, opts)
end
M.ShowCreation = M.Create

function Create:_begin(scene)
  scene:_ensure_added(self.mobject)
  self.start_states = snapshot_family(self.mobject)
  self.claimed = self.mobject:family_leaves()
end

function Create:_claims() return self.claimed end

--- A snapshot drawn up to fraction `t` of its path.
local function partial_state(s, t, fill_t)
  local c = {}
  for k, v in pairs(s) do c[k] = v end
  if s.kind == 'path' then
    c.points = partial_path(s.points, s.closed, 0, t)
    c.partial = true
    c.closed = false
    c.fill_points = s.points
    c.fill_opacity = (s.fill_opacity or 0) * (fill_t or t)
  elseif s.kind == 'arrow' then
    local a, b = point_at(s.points, 1), point_at(s.points, 2)
    local e = a + (b - a) * t
    c.points = { a[1], a[2], a[3], e[1], e[2], e[3] }
  elseif s.kind == 'surface' then
    local rows = floor(t * s.nv + 0.5)
    if rows < 1 then return nil end
    c.nv = rows
    local pts = {}
    for i = 1, (rows + 1) * (s.nu + 1) * 3 do pts[i] = s.points[i] end
    c.points = pts
  else
    c = with_opacity(s, t)
  end
  return c
end

function Create:_states(alpha)
  local out = {}
  local n = #self.start_states
  for i, s in ipairs(self.start_states) do
    local t = sub_alpha(alpha, i, n, self.lag_ratio)
    if t > 0 then
      local p = partial_state(s, t)
      if p then out[#out + 1] = p end
    end
  end
  return out
end

--- Shows the outline, then fills it (manim's DrawBorderThenFill).
function M.DrawBorderThenFill(mob, opts)
  local a = M.Create(mob, opts)
  a._states = function(self, alpha)
    local out = {}
    for _, s in ipairs(self.start_states) do
      local p = partial_state(s, min(1, alpha * 2), max(0, alpha * 2 - 1))
      if p then out[#out + 1] = p end
    end
    return out
  end
  return a
end

--- Writes text and draws shapes, one submobject after another.
function M.Write(mob, opts)
  opts = opts or {}
  local n = #mob:family_leaves()
  if opts.lag_ratio == nil then opts.lag_ratio = n > 1 and min(0.4, 4 / n) or 0 end
  if opts.run_time == nil then opts.run_time = n < 15 and 1 or 2 end
  return M.Create(mob, opts)
end

--- Undraws and removes the mobject.
function M.Uncreate(mob, opts)
  local a = M.Create(mob, opts)
  local states = a._states
  a._states = function(self, alpha) return states(self, 1 - alpha) end
  a._finish = function(self, scene) scene:remove(self.mobject) end
  return a
end
M.Unwrite = M.Uncreate

local Fade = anim_class()

--- Fades in, moving by `opts.shift` and growing from `opts.scale`.
function M.FadeIn(mob, opts)
  local a = animation(Fade, mob, opts)
  a.direction = 1
  return a
end

--- Fades out and removes the mobject.
function M.FadeOut(mob, opts)
  local a = animation(Fade, mob, opts)
  a.direction = -1
  return a
end

function M.FadeInFromDown(mob, opts)
  opts = opts or {}
  opts.shift = M.UP
  return M.FadeIn(mob, opts)
end

function M.FadeOutAndShift(mob, direction, opts)
  opts = opts or {}
  opts.shift = direction or M.DOWN
  return M.FadeOut(mob, opts)
end

function Fade:_begin(scene)
  scene:_ensure_added(self.mobject)
  self.start_states = snapshot_family(self.mobject)
  self.claimed = self.mobject:family_leaves()
  self.center = center_of(self.start_states)
end

function Fade:_claims() return self.claimed end

function Fade:_finish(scene)
  if self.direction < 0 then scene:remove(self.mobject) end
end

function Fade:_states(alpha)
  local shown = self.direction > 0 and alpha or 1 - alpha
  local shift = self.opts.shift and tovec(self.opts.shift) or vec()
  local scale = self.opts.scale or 1
  -- Fading in arrives from -shift; fading out leaves towards +shift.
  local offset = self.direction > 0 and shift * (alpha - 1) or shift * alpha
  local grow = lerp(scale, 1, shown)
  local c = self.center
  local out = {}
  local n = #self.start_states
  for i, s in ipairs(self.start_states) do
    local t = sub_alpha(shown, i, n, self.lag_ratio)
    local f = with_opacity(s, t)
    local pts = {}
    for k = 1, #s.points, 3 do
      for d = 0, 2 do
        pts[k + d] = c[d + 1] + (s.points[k + d] - c[d + 1]) * grow + offset[d + 1]
      end
    end
    f.points = pts
    out[#out + 1] = f
  end
  return out
end

--- Grows from a point (the centre by default).
local Grow = anim_class()

function M.GrowFromPoint(mob, point, opts)
  local a = animation(Grow, mob, opts)
  a.point = point
  return a
end

function M.GrowFromCenter(mob, opts) return M.GrowFromPoint(mob, nil, opts) end

function M.GrowFromEdge(mob, edge, opts)
  local a = M.GrowFromPoint(mob, nil, opts)
  a.edge = edge
  return a
end

--- Grows an arrow out of its start.
function M.GrowArrow(arrow, opts)
  local a = M.GrowFromPoint(arrow, nil, opts)
  a.from_start = true
  return a
end

function M.SpinInFromNothing(mob, opts)
  local a = M.GrowFromCenter(mob, opts)
  a.spin = true
  return a
end

function Grow:_begin(scene)
  scene:_ensure_added(self.mobject)
  self.start_states = snapshot_family(self.mobject)
  self.claimed = self.mobject:family_leaves()
  if self.from_start then
    self.origin = self.mobject:get_start()
  elseif self.edge then
    self.origin = self.mobject:get_critical_point(self.edge)
  else
    self.origin = self.point and tovec(self.point) or center_of(self.start_states)
  end
end

function Grow:_claims() return self.claimed end

function Grow:_states(alpha)
  local c = self.origin
  local out = {}
  for _, s in ipairs(self.start_states) do
    local g = {}
    for k, v in pairs(s) do g[k] = v end
    local pts = {}
    for k = 1, #s.points, 3 do
      local p = { c[1] + (s.points[k] - c[1]) * alpha, c[2] + (s.points[k + 1] - c[2]) * alpha,
        c[3] + (s.points[k + 2] - c[3]) * alpha }
      if self.spin then
        p = { rotate_point(p, (1 - alpha) * PI / 2, M.OUT, c) }
      end
      pts[k], pts[k + 1], pts[k + 2] = p[1], p[2], p[3]
    end
    g.points = pts
    if g.radius then g.radius = g.radius * alpha end
    if g.tip_length then g.tip_length = g.tip_length * alpha end
    out[#out + 1] = g
  end
  return out
end

--- Briefly enlarges and recolours the mobject (YELLOW, 1.2 times).
local Indicate = anim_class()

function M.Indicate(mob, opts)
  opts = opts or {}
  local a = animation(Indicate, mob, opts)
  if not opts.rate_func then a.rate_func = M.there_and_back end
  a.color = rgb(opts.color or M.YELLOW)
  a.scale = opts.scale_factor or 1.2
  return a
end

function Indicate:_begin(scene)
  self.start_states = snapshot_family(self.mobject)
  self.claimed = self.mobject:family_leaves()
  self.center = center_of(self.start_states)
end

function Indicate:_claims() return self.claimed end

function Indicate:_states(alpha)
  local c = self.center
  local grow = lerp(1, self.scale, alpha)
  local out = {}
  for _, s in ipairs(self.start_states) do
    local g = {}
    for k, v in pairs(s) do g[k] = v end
    local pts = {}
    for k = 1, #s.points, 3 do
      for d = 0, 2 do pts[k + d] = c[d + 1] + (s.points[k + d] - c[d + 1]) * grow end
    end
    g.points = pts
    -- Backings keep their colour (manim's BackgroundRectangle ignores
    -- colour changes); a yellow FocusOn turned "= 0"'s backing into a block.
    local backing = s.source and s.source.backing
    if g.stroke_color and not backing then g.stroke_color = lerp_rgb(g.stroke_color, self.color, alpha) end
    if g.fill_color and not backing then g.fill_color = lerp_rgb(g.fill_color, self.color, alpha) end
    if g.radius then g.radius = g.radius * grow end
    out[#out + 1] = g
  end
  return out
end

--- manim's FocusOn: a translucent grey spotlight shrinking from the whole
--- frame onto `focus` (a mobject or point); the mobject itself is untouched.
--- `opts.opacity` (0.2), `opts.color` (GREY), `opts.run_time` (1 here; 2 in
--- manim, kept at 1 so ported scenes keep their timing).
function M.FocusOn(focus, opts)
  opts = opts or {}
  local point = type(focus) == 'table' and focus.get_center and focus:get_center() or I.tovec(focus)
  local color = opts.color or M.GREY
  -- Circles, not Dots: `pl:dot` facets show at a frame-sized radius.
  local spot = M.Circle({ radius = M.FRAME_WIDTH, stroke_width = 0, fill_color = color, fill_opacity = 0 })
  local target = M.Circle({ radius = 1e-3, stroke_width = 0, fill_color = color, fill_opacity = opts.opacity or 0.2 })
  target:move_to(point)
  return M.Transform(spot, target, { run_time = opts.run_time or 1, remover = true })
end

M.WiggleOutThenIn = M.Indicate

--- Lines flying out of a point and vanishing.
local Flash = anim_class()

function M.Flash(point, opts)
  opts = opts or {}
  local a = animation(Flash, nil, opts)
  a.point = point
  a.color = rgb(opts.color or M.YELLOW)
  a.lines = opts.num_lines or 12
  a.radius = opts.flash_radius or 0.3
  a.length = opts.line_length or 0.2
  return a
end

function Flash:_begin(scene)
  local p = self.point
  if getmetatable(p) == Mobject or (type(p) == 'table' and p.get_center) then p = p:get_center() end
  self.center = tovec(p)
end

function Flash:_claims() return {} end

function Flash:_states(alpha)
  local out = {}
  local c = self.center
  for i = 1, self.lines do
    local angle = TAU * i / self.lines
    local d = vec(cos(angle), sin(angle), 0)
    -- Each line runs outwards and shrinks to its outer end.
    local p0 = c + d * (self.radius + self.length * alpha)
    local p1 = c + d * (self.radius + self.length)
    out[#out + 1] = {
      kind = 'path', points = { p0[1], p0[2], p0[3], p1[1], p1[2], p1[3] }, closed = false,
      stroke_color = self.color, stroke_width = 3, stroke_opacity = 1 - alpha * 0.5, fill_opacity = 0,
    }
  end
  return out
end

--- Calls `f(mob)` on a fresh copy of the mobject every frame.
local Updater = anim_class()

function M.UpdateFromFunc(mob, f, opts)
  local a = animation(Updater, mob, opts)
  a.rate_func = M.linear
  a.f = function(m) f(m) end
  return a
end

--- Calls `f(mob, alpha)` on a fresh copy every frame.
function M.UpdateFromAlphaFunc(mob, f, opts)
  local a = animation(Updater, mob, opts)
  a.f = f
  return a
end

function Updater:_begin(scene)
  scene:_ensure_added(self.mobject)
  self.base = self.mobject:copy()
  self.claimed = self.mobject:family_leaves()
end

function Updater:_claims() return self.claimed end

function Updater:_finish(scene)
  -- Ends where the rate function ends (there_and_back: where it began).
  local c = self.base:copy()
  self.f(c, self.rate_func(1))
  for i, leaf in ipairs(self.mobject:family_leaves()) do
    local r = c:family_leaves()[i]
    if r then restore_leaf(leaf, snapshot(r)) end
  end
end

function Updater:_states(alpha)
  local c = self.base:copy()
  self.f(c, alpha)
  local out = snapshot_family(c)
  for i, s in ipairs(out) do s.source = self.claimed[i] end
  return out
end

--- Moves a value tracker to `value`.
function M.ChangeValue(tracker, value, opts)
  local target = M.ValueTracker(value)
  return M.Transform(tracker, target, opts)
end

--- Plays animations together; `lag_ratio` staggers their starts.
local Group = anim_class()

function M.AnimationGroup(...)
  local args = { ... }
  local opts = {}
  if #args > 0 and getmetatable(args[#args]) == nil then opts = table.remove(args) end
  local a = animation(Group, nil, opts)
  a.animations = args
  a.rate_func = opts.rate_func or M.linear
  -- Children keep their own run times; the group spans them.
  local longest = 0
  local lag = opts.lag_ratio or 0
  a.offsets = {}
  local start = 0
  for i, child in ipairs(args) do
    a.offsets[i] = start
    longest = max(longest, start + child.run_time)
    start = start + child.run_time * lag
  end
  a.run_time = opts.run_time or longest
  a.span = longest
  return a
end

function M.LaggedStart(...)
  local args = { ... }
  local opts = {}
  if #args > 0 and getmetatable(args[#args]) == nil then opts = table.remove(args) end
  opts.lag_ratio = opts.lag_ratio or 0.05
  args[#args + 1] = opts
  return M.AnimationGroup(unpack(args))
end

--- `anim_class(mob, ...)` for every submobject, lagged.
function M.LaggedStartMap(anim, group, opts)
  opts = opts or {}
  local list = {}
  for _, sub in ipairs(group.submobjects) do list[#list + 1] = anim(sub, { run_time = opts.sub_run_time }) end
  list[#list + 1] = { lag_ratio = opts.lag_ratio or 0.05, run_time = opts.run_time }
  return M.LaggedStart(unpack(list))
end

--- Plays animations one after another.
function M.Succession(...)
  local args = { ... }
  local opts = {}
  if #args > 0 and getmetatable(args[#args]) == nil then opts = table.remove(args) end
  opts.lag_ratio = 1
  args[#args + 1] = opts
  return M.AnimationGroup(unpack(args))
end

function Group:_window(i)
  local child = self.animations[i]
  return self.offsets[i] / self.span, (self.offsets[i] + child.run_time) / self.span
end

function Group:_begin(scene)
  -- Children that start later begin after earlier ones have finished, so
  -- a succession builds on what came before.
  local order = {}
  for i = 1, #self.animations do order[i] = i end
  table.sort(order, function(a, b) return self.offsets[a] < self.offsets[b] end)
  self.finished = {}
  for _, i in ipairs(order) do
    local s = self:_window(i)
    for _, j in ipairs(order) do
      local _, e = self:_window(j)
      if e <= s + 1e-9 and not self.finished[j] then
        I.finish_animation(self.animations[j], scene)
        self.finished[j] = true
      end
    end
    self.animations[i]:_begin(scene)
  end
end

function Group:_finish(scene)
  for i, child in ipairs(self.animations) do
    if not self.finished[i] then I.finish_animation(child, scene) end
  end
end

function Group:_claims()
  local out = {}
  for _, child in ipairs(self.animations) do
    for _, leaf in ipairs(child:_claims()) do out[#out + 1] = leaf end
  end
  return out
end

function Group:_states(alpha)
  local out = {}
  for i, child in ipairs(self.animations) do
    -- Children not started yet show their start, finished ones their end.
    local s, e = self:_window(i)
    local local_alpha = e > s and max(0, min(1, (alpha - s) / (e - s))) or 1
    for _, state in ipairs(child:_states(child.rate_func(local_alpha))) do out[#out + 1] = state end
  end
  return out
end

--- Moves every point of the mobject by `f(x, y, z, t)` (returning the new
--- x, y, z) as `t` runs from 0 to 1; the mobject ends as `f(..., 1)` leaves
--- it (manim's Homotopy).
function M.Homotopy(f, mob, opts)
  local a = M.UpdateFromAlphaFunc(mob, function(c, t)
    c:apply_function(function(p)
      local x, y, z = f(p[1], p[2], p[3], t)
      return vec(x, y, z)
    end)
  end, opts)
  return a
end

--- A pulse running left to right through the mobject, nudging its points
--- `amplitude` (0.2) along `direction` (UP) and back (manim's ApplyWave).
function M.ApplyWave(mob, opts)
  opts = opts or {}
  local lo, hi = mob:get_bounds()
  local left, right = lo[1], hi[1]
  local nudge = tovec(opts.direction or M.UP) * (opts.amplitude or 0.2)
  local o = { run_time = opts.run_time or 1, rate_func = M.linear }
  return M.Homotopy(function(x, y, z, t)
    local alpha = right > left and (x - left) / (right - left) or 0
    local k = M.there_and_back(t ^ math.exp(2 * (alpha - 0.5)))
    return x + nudge[1] * k, y + nudge[2] * k, z + nudge[3] * k
  end, mob, o)
end

--- Does nothing for its run time (a pause inside a group).
function M.Wait(run_time)
  local a = animation(anim_class(), nil, { run_time = run_time or 1 })
  a._claims = function() return {} end
  return a
end

I.lerp, I.snapshot = lerp, snapshot
