-- Scenes: the timeline of adds, plays and waits, checkpoints of what changed,
-- the camera, and drawing at any time.

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local sin, cos, atan2, floor, min, max, PI, unpack = math.sin, math.cos, math.atan2, math.floor, math.min, math.max, math.pi, unpack or table.unpack
local tovec, vec, smooth, flat, lerp, snapshot = I.tovec, I.vec, I.smooth, I.flat, I.lerp, I.snapshot
local draw_state = I.draw_state

local Scene = {}
Scene.__index = Scene

--- A 2D scene: orthographic, front facing, manim's 14.22 x 8 unit frame.
function M.Scene(opts)
  opts = opts or {}
  local frame_height = opts.frame_height or M.FRAME_HEIGHT
  local s = setmetatable({
    time = 0,
    mobjects = {},
    checkpoints = {},
    histories = {},
    segments = {},
    three_d = opts.three_d or false,
    background = opts.background == nil and M.BLACK or opts.background,
    title = opts.title,
    description = opts.description,
    frame_width = opts.frame_width or frame_height * M.FRAME_WIDTH / M.FRAME_HEIGHT,
    frame_height = frame_height,
    fit = opts.fit,
    camera_events = {},
    camera_state = {
      phi = 0, theta = -PI / 2, focus = vec(), height = frame_height,
    },
    ambient = {},
    params = {},
    -- Leaves changed since the last checkpoint, and how much of the
    -- registry (mobjects made) checkpoints have seen.
    dirty = {},
    registry_seen = 0,
  }, Scene)
  I.dirty_sets[#I.dirty_sets + 1] = s.dirty
  I.frame_radii = { s.frame_width / 2, s.frame_height / 2 }
  s:_checkpoint()
  return s
end

--- A 3D scene: perspective, z up, orbitable, with camera moves.
function M.ThreeDScene(opts)
  opts = opts or {}
  opts.three_d = true
  local s = M.Scene(opts)
  return s
end

--- Sets the scene's description, the text alternative of the render
--- (`t.description`).
function Scene:describe(text)
  self.description = text
  return self
end

--- Makes `mob` drawn from now on, if it is not already.
function Scene:_ensure_added(mob)
  for _, m in ipairs(self.mobjects) do if m == mob then return end end
  self.mobjects[#self.mobjects + 1] = mob
end

function Scene:add(...)
  for _, mob in ipairs({ ... }) do
    self:remove(mob)
    self.mobjects[#self.mobjects + 1] = mob
    -- Clocked mobjects (AnimatedStreamLines, always_rotate) start here.
    if mob.on_scene_add then mob:on_scene_add(self) end
  end
  self:_checkpoint()
  return self
end

--- Adds mobjects to be drawn on top of everything else.
function Scene:add_foreground_mobjects(...)
  for _, mob in ipairs({ ... }) do mob:set_z_index(max(mob.z_index or 0, 100)) end
  return self:add(...)
end
Scene.add_foreground_mobject = Scene.add_foreground_mobjects

function Scene:add_fixed_in_frame_mobjects(...)
  for _, mob in ipairs({ ... }) do mob:fix_in_frame() end
  return self:add(...)
end

--- Stands for `leaf` without its submobjects in the scene's list.
local Alone = {}
Alone.__index = Alone

local function alone(leaf)
  return setmetatable({ kind = 'group', leaf = leaf, submobjects = {}, points = {} }, Alone)
end

function Alone:family_leaves(out)
  out = out or {}
  out[#out + 1] = self.leaf
  return out
end

function Alone:get_family(out)
  out = out or {}
  out[#out + 1] = self
  out[#out + 1] = self.leaf
  return out
end

--- Takes `mobs` out of the scene, family and all: members added on their
--- own go too, and groups holding them are broken up (manim's restructure).
function Scene:remove(...)
  local gone = {}
  for _, mob in ipairs({ ... }) do
    for _, member in ipairs(mob:get_family()) do gone[member] = true end
  end
  local function holds_gone(mob)
    local leaf = rawget(mob, 'leaf')
    if gone[mob] or (leaf and gone[leaf]) then return true end
    for _, sub in ipairs(mob.submobjects) do
      if holds_gone(sub) then return true end
    end
    return false
  end
  local function keep(mob, out)
    if gone[mob] then return end
    if not holds_gone(mob) then
      out[#out + 1] = mob
      return
    end
    -- A leaf with points still draws itself, without its children.
    if mob.kind ~= 'group' then out[#out + 1] = alone(mob) end
    for _, sub in ipairs(mob.submobjects) do keep(sub, out) end
  end
  local kept = {}
  for _, mob in ipairs(self.mobjects) do keep(mob, kept) end
  self.mobjects = kept
  -- A play's finishing animations remove many mobjects: it checkpoints once.
  if not self.finishing then self:_checkpoint() end
  return self
end

function Scene:clear()
  self.mobjects = {}
  self:_checkpoint()
  return self
end

--- Whether snapshot `s` already holds `leaf`'s state: the same points
--- array (they are copy on write) and the same state fields.
local function same_state(s, leaf)
  if s.points ~= leaf.points then return false end
  for _, key in ipairs(I.STATE_KEYS) do
    local a, b = s[key], leaf[key]
    if a ~= b then
      if type(a) ~= 'table' or type(b) ~= 'table' or #a ~= #b then return false end
      for i = 1, #a do if a[i] ~= b[i] then return false end end
    end
  end
  return true
end

--- Snapshots `leaf` into its history if it changed.
function Scene:_record(leaf)
  if leaf.kind == 'group' then return end
  local history = self.histories[leaf]
  if not history then
    history = {}
    self.histories[leaf] = history
  end
  local last = history[#history]
  if last and (last.version == leaf.version or same_state(last, leaf)) then
    last.version = leaf.version
    return
  end
  local s = snapshot(leaf)
  s.version = leaf.version
  s.time = self.time
  if last and last.time == self.time then history[#history] = s else history[#history + 1] = s end
end

--- Records which leaves are drawn from now on and snapshots the changed
--- ones. Only leaves with a use get a history: those drawn now, drawn
--- before, and value trackers (read by `always_redraw`); a leaf that joins
--- later is snapshotted when it does. Animation targets and other helpers
--- never drawn keep no history.
function Scene:_checkpoint()
  self.settled = false
  local leaves = {}
  local seen = {}
  for _, mob in ipairs(self.mobjects) do
    for _, leaf in ipairs(mob:family_leaves()) do
      if not seen[leaf] then
        seen[leaf] = true
        leaves[#leaves + 1] = leaf
      end
    end
  end
  local histories = self.histories
  local function wanted(leaf) return seen[leaf] or histories[leaf] or leaf.kind == 'value' end
  local registry = I.registry
  for i = self.registry_seen + 1, #registry do
    if wanted(registry[i]) then self:_record(registry[i]) end
  end
  self.registry_seen = #registry
  local dirty = self.dirty
  for leaf in pairs(dirty) do
    if wanted(leaf) then self:_record(leaf) end
    dirty[leaf] = nil
  end
  for _, leaf in ipairs(leaves) do
    if not histories[leaf] then self:_record(leaf) end
  end
  local index = {}
  for i, leaf in ipairs(leaves) do index[leaf] = i end
  local stable = {}
  for i, leaf in ipairs(leaves) do stable[i] = { leaf, leaf.z_index or 0, i } end
  -- A backing (BackgroundRectangle) draws right before the first leaf of
  -- the mobject it backs, above whatever was drawn before that mobject.
  for _, entry in ipairs(stable) do
    local backed = entry[1].backing
    if backed then
      local first
      for _, leaf in ipairs(backed:family_leaves()) do
        local i = index[leaf]
        if i and leaf ~= entry[1] and not leaf.backing then
          local z = leaf.z_index or 0
          if not first or z < first[2] or (z == first[2] and i < first[3]) then first = { leaf, z, i } end
        end
      end
      if first then entry[2], entry[3] = first[2], first[3] - 0.5 + entry[3] * 1e-9 end
    end
  end
  table.sort(stable, function(a, b)
    if a[2] ~= b[2] then return a[2] < b[2] end
    return a[3] < b[3]
  end)
  for i, entry in ipairs(stable) do leaves[i] = entry[1] end
  local list = self.checkpoints
  if list[#list] and list[#list].time == self.time then
    list[#list].leaves = leaves
  else
    list[#list + 1] = { time = self.time, leaves = leaves }
  end
end

--- Gives every animation of a play the play's options, as manim: `run_time`,
--- `rate_func`, `lag_ratio`, and the rest (`path_arc`, `path_arc_axis`,
--- `remover`, ...) as the 2015-2019 manim's `update_config` did.
local function apply_play_options(args, opts)
  local extra
  for k, v in pairs(opts) do
    if k ~= 'run_time' and k ~= 'rate_func' and k ~= 'lag_ratio' then
      extra = extra or {}
      extra[k] = v
    end
  end
  for _, a in ipairs(args) do
    if opts.run_time then a.run_time = opts.run_time end
    if opts.rate_func then a.rate_func = opts.rate_func end
    if opts.lag_ratio then a.lag_ratio = opts.lag_ratio end
    if extra then
      -- A fresh table: callers share option tables between animations.
      local own = {}
      for k, v in pairs(a.opts or {}) do own[k] = v end
      for k, v in pairs(extra) do own[k] = v end
      a.opts = own
    end
  end
end

--- Plays animations together, then moves the scene clock on.
--- The last argument may be `{ run_time, rate_func, lag_ratio, ... }`; its
--- options apply to every animation (`path_arc` too).
function Scene:play(...)
  local args = { ... }
  local opts = {}
  if #args > 0 and getmetatable(args[#args]) == nil and args[#args].mobject == nil and not args[#args].calls then
    opts = table.remove(args)
  end
  if #args == 0 then return self end
  -- As in manim, a run time given to `play` is every animation's; without
  -- one each keeps its own and the play lasts as long as the longest.
  apply_play_options(args, opts)
  if self.skipping then
    -- manim's skipping: the animations' end states, no time passes.
    self.finishing = true
    for _, a in ipairs(args) do
      a:_begin(self)
      I.finish_animation(a, self)
    end
    self.finishing = false
    self:_checkpoint()
    return self
  end
  local run_time = 0
  for _, a in ipairs(args) do run_time = max(run_time, a.run_time) end
  for _, a in ipairs(args) do a:_begin(self) end
  self:_checkpoint()
  local t0 = self.time
  local claims = {}
  for _, a in ipairs(args) do
    for _, leaf in ipairs(a:_claims()) do claims[leaf] = a end
  end
  self.segments[#self.segments + 1] = {
    t0 = t0, t1 = t0 + run_time, animations = args, claims = claims, run_time = run_time,
  }
  -- Animations finish at the play's end: what they remove (FadeOut,
  -- ReplacementTransform) stays drawn while they run.
  self.time = t0 + run_time
  self.finishing = true
  for _, a in ipairs(args) do I.finish_animation(a, self) end
  self.finishing = false
  self:_checkpoint()
  return self
end

function Scene:wait(duration)
  if self.skipping then return self end
  self:_checkpoint()
  self.time = self.time + (duration or 1)
  self:_checkpoint()
  return self
end

--- Starts skipping (manim's `force_skipping`): plays leave their end
--- states and waits do nothing, without taking time, until
--- `revert_to_original_skipping_status`. Ports use it to reach the end of an
--- earlier scene that a later one continues from.
function Scene:force_skipping()
  self.skipping = true
  return self
end

--- Stops skipping.
function Scene:revert_to_original_skipping_status()
  self.skipping = false
  return self
end

--- Seconds the scene lasts.
function Scene:duration() return self.time end

local function camera_copy(c)
  return { phi = c.phi, theta = c.theta, focus = tovec(c.focus), height = c.height }
end

--- Sets the 3D camera: `phi` (from the z axis), `theta` (about it, -90
--- degrees looks along +y), `zoom` and `focus`, in radians.
function Scene:set_camera_orientation(opts)
  local c = self.camera_state
  if opts.phi then c.phi = opts.phi end
  if opts.theta then c.theta = opts.theta end
  if opts.zoom then c.height = self.frame_height / opts.zoom end
  if opts.frame_center or opts.focus then c.focus = tovec(opts.frame_center or opts.focus) end
  self.camera_events[#self.camera_events + 1] = { t0 = self.time, t1 = self.time, to = camera_copy(c) }
  return self
end

--- Animates the camera to new angles, zoom or focus over `run_time`.
function Scene:move_camera(opts)
  local from = camera_copy(self.camera_state)
  self:set_camera_orientation(opts)
  local to = camera_copy(self.camera_state)
  local run_time = opts.run_time or 1
  self.camera_events[#self.camera_events] = {
    t0 = self.time, t1 = self.time + run_time, from = from, to = to, rate_func = opts.rate_func or smooth,
  }
  if opts.added_anims and #opts.added_anims > 0 then
    local list = {}
    for _, a in ipairs(opts.added_anims) do list[#list + 1] = a end
    list[#list + 1] = { run_time = run_time }
    self:play(unpack(list))
  else
    self:wait(run_time)
  end
  return self
end

--- Turns the camera about the z axis at `rate` radians per second until stopped.
function Scene:begin_ambient_camera_rotation(rate)
  self.ambient[#self.ambient + 1] = { t0 = self.time, rate = rate or 0.02 }
  return self
end

--- Stops the rotation; the angle it turned stays, so later moves to an
--- angle end there.
function Scene:stop_ambient_camera_rotation()
  local last = self.ambient[#self.ambient]
  if last and not last.t1 then
    last.t1 = self.time
    local c = self.camera_state
    c.theta = c.theta + last.rate * (last.t1 - last.t0)
    self.camera_events[#self.camera_events + 1] = { t0 = self.time, t1 = self.time, to = camera_copy(c) }
  end
  return self
end

--- The camera (manim angles, focus and frame height) at time `t`.
function Scene:camera_at(t)
  local c = { phi = 0, theta = -PI / 2, focus = vec(), height = self.frame_height }
  for _, e in ipairs(self.camera_events) do
    if t >= e.t1 then
      c = camera_copy(e.to)
    elseif t > e.t0 and e.from then
      local a = e.rate_func((t - e.t0) / (e.t1 - e.t0))
      c = {
        phi = lerp(e.from.phi, e.to.phi, a), theta = lerp(e.from.theta, e.to.theta, a),
        focus = e.from.focus + (e.to.focus - e.from.focus) * a, height = lerp(e.from.height, e.to.height, a),
      }
    end
  end
  -- A stopped rotation's angle is in the keys from its stop on.
  for _, r in ipairs(self.ambient) do
    if t > r.t0 and t < (r.t1 or math.huge) then c.theta = c.theta + r.rate * (t - r.t0) end
  end
  return c
end

--- Manim coordinates (z up in 3D) to world coordinates (y up).
local function to_world(p, three_d)
  if three_d then return vec(p[1], p[3], -p[2]) end
  return tovec(p)
end

--- The orbit camera pose for a manim camera.
function Scene:_pose(c, time)
  local tan_half = math.tan(PI / 8)
  local radius = c.height / (2 * tan_half)
  local yaw, pitch = 0, 0
  if self.three_d then
    pitch = PI / 2 - c.phi
    yaw = atan2(cos(c.theta), -sin(c.theta))
    local limit = PI / 2 - 1e-3
    pitch = max(-limit, min(limit, pitch))
  end
  local f = to_world(c.focus, self.three_d)
  return { time = time, focus = { f[1], f[2], f[3] }, yaw = yaw, pitch = pitch, radius = radius }
end

--- Camera keyframes for `t.camera`: samples every 1/15 s while the camera
--- moves, and a key just outside each move so the spline holds still
--- between moves. A long scene with a few moves stays a few keys, not one
--- per frame of the whole timeline.
function Scene:camera_keys()
  local step = 1 / 15
  local moves = {}
  for _, e in ipairs(self.camera_events) do
    if e.t1 > e.t0 then
      moves[#moves + 1] = { e.t0, e.t1 }
    elseif e.t1 > 0 then
      -- A jump: one step to get there.
      moves[#moves + 1] = { max(0, e.t1 - step), e.t1 }
    end
  end
  for _, r in ipairs(self.ambient) do moves[#moves + 1] = { r.t0, r.t1 or self.time } end
  table.sort(moves, function(a, b) return a[1] < b[1] end)
  local merged = {}
  for _, m in ipairs(moves) do
    local last = merged[#merged]
    if last and m[1] <= last[2] + 2 * step then last[2] = max(last[2], m[2]) else merged[#merged + 1] = { m[1], m[2] } end
  end
  local keys = { self:_pose(self:camera_at(0), 0) }
  local function key(t)
    t = min(self.time, max(0, t))
    if t > keys[#keys].time + 1e-9 then keys[#keys + 1] = self:_pose(self:camera_at(t), t) end
  end
  for _, m in ipairs(merged) do
    key(m[1] - step)
    local n = math.ceil((m[2] - m[1]) / step)
    for i = 0, n do key(m[1] + (m[2] - m[1]) * i / max(1, n)) end
    key(m[2] + step)
  end
  return keys
end

--- Waits until the scene is in step with time `source` of the video it
--- adapts: as long after the last section with a `source` as the video
--- runs between the two (scenes play their animations quicker than videos
--- show them, and a narration retimed from the video's captions needs the
--- video's pace). Does nothing when the scene is already that far.
function Scene:sync(source)
  local anchor = self.source_anchor
  if anchor then
    local due = anchor.time + (source - anchor.source)
    if due > self.time + 1e-9 then self:wait(due - self.time) end
  end
  return self
end

--- Starts a named section of the timeline here (`t.timeline.sections`,
--- ticks on the timeline bar). `opts.source` is where the section starts in
--- the video the scene adapts, in seconds: the scene first `sync`s to it,
--- and caption retiming (`just narrate`) maps the video's captions onto
--- the sections.
function Scene:section(name, opts)
  -- Replayed steps (between force_skipping and its revert) are not on the
  -- timeline, so their sections are not either.
  if self.skipping then return self end
  local source = opts and opts.source
  if source then
    self:sync(source)
    self.source_anchor = { time = self.time, source = source }
  end
  self.sections = self.sections or {}
  self.sections[#self.sections + 1] = { time = self.time, name = name, source = source }
  return self
end

--- Whether the view keeps the whole frame in sight on any canvas: `fit`
--- says, else 2D scenes do unless the script frames the camera itself.
function Scene:_contains()
  if self.fit then return self.fit == 'contain' end
  return not self.three_d and #self.camera_events == 0
end

--- A tracker following the scene parameter `name` (see `m.Parameter`). With
--- `spec` (a `t.params` entry without the name) the scene also declares it,
--- so `install` or `configure` add it to `t.params`.
function Scene:param(name, spec)
  if not spec then return M.Parameter(name) end
  local entry = { name }
  for k, v in pairs(spec) do entry[k] = v end
  self.params[#self.params + 1] = entry
  local default = spec.default
  if default == nil then default = spec.min or (spec.choices and spec.choices[1]) end
  return M.Parameter(name, default)
end

--- Fills the config table: title, description, duration, view, camera keys
--- and parameters.
function Scene:configure(t)
  self:_checkpoint()
  if self.title then t.title = self.title end
  if self.description then t.description = self.description end
  t.timeline.duration = self.time > 0 and self.time or 1
  t.timeline.loop = false
  if self.sections then t.timeline.sections = self.sections end
  if self.three_d then
    t.view = { projection = 'perspective', orbit = true, grid = false, shading = 'lit',
      background = self.background or nil }
  else
    t.view = { projection = 'orthographic', orbit = false, grid = false, shading = 'flat',
      background = self.background or nil }
  end
  -- The keys frame the height; a canvas narrower than the frame widens the
  -- view instead of cropping its sides.
  if self:_contains() then t.view.frameAspect = self.frame_width / self.frame_height end
  t.camera = self:camera_keys()
  if #self.params > 0 then t.params = self.params end
end

--- The checkpoint in effect at time `t`.
local function checkpoint_at(list, t)
  local lo, hi = 1, #list
  if t < list[1].time then return list[1] end
  while lo < hi do
    local mid = floor((lo + hi + 1) / 2)
    if list[mid].time <= t then lo = mid else hi = mid - 1 end
  end
  return list[lo]
end

--- The snapshot of `leaf` in effect at time `t`.
function Scene:_history_state(leaf, t)
  local history = self.histories[leaf]
  if not history or #history == 0 then return nil end
  return checkpoint_at(history, t)
end

--- Segments running at time `t`.
function Scene:_active(t)
  local out = {}
  for _, seg in ipairs(self.segments) do
    if t >= seg.t0 and t < seg.t1 then out[#out + 1] = seg end
  end
  return out
end

--- What is on screen at time `t`: the leaves in drawing order, the running
--- animations' states, and a reader giving any leaf's state at `t`.
function Scene:_prepare(t)
  -- Changes after the last play or wait count from then on.
  if not self.settled then
    self:_checkpoint()
    self.settled = true
  end
  local frame = { leaves = checkpoint_at(self.checkpoints, t).leaves, active = self:_active(t) }
  local claimed_by, states_of, now = {}, {}, {}
  local scene = self
  -- Animations build mobjects while they compute states (updaters,
  -- transform targets): like `always_redraw` builders while drawing, those
  -- are not registered or marked changed, and mobject queries answer for
  -- time `t`, or every frame of playback would add to the timeline.
  local previous = I.drawing
  I.drawing = previous or { time = t, state_of = function(leaf) return scene:_history_state(leaf, t) end }
  local ok, err = pcall(function()
    for _, seg in ipairs(frame.active) do
      for _, a in ipairs(seg.animations) do
        -- Each animation runs over its own run time from the play's start.
        local raw = a.run_time > 0 and (t - seg.t0) / a.run_time or 1
        local states = a:_states(a.rate_func(max(0, min(1, raw))))
        states_of[a] = states
        for leaf, owner in pairs(seg.claims) do if owner == a then claimed_by[leaf] = a end end
        for _, s in ipairs(states) do if s.source then now[s.source] = s end end
      end
    end
  end)
  I.drawing = previous
  if not ok then error(err, 0) end
  frame.claimed_by, frame.states_of = claimed_by, states_of
  frame.reader = {
    time = t,
    state_of = function(leaf) return now[leaf] or scene:_history_state(leaf, t) end,
  }
  return frame
end

--- Runs `f` with every mobject query (`get_center`, `get_value`, ...)
--- answering for time `t`, and returns what `f` returns.
function Scene:evaluate(t, f)
  local frame = self:_prepare(t)
  local previous = I.drawing
  I.drawing = frame.reader
  local results = { pcall(f) }
  I.drawing = previous
  if not results[1] then error(results[2], 0) end
  return unpack(results, 2)
end

--- Draws the scene as it is at time `t` (the timeline's time by default).
function Scene:draw(pl, t)
  t = t or pipeline.timeline.getTime()
  local frame = self:_prepare(t)
  local previous = I.drawing
  I.drawing = frame.reader
  local view = self:camera_at(t)
  local ctx = { style = self.three_d and 'tube' or 'flat', three_d = self.three_d, hud = {},
    stroke_scale = view.height / self.frame_height, frame = frame, view = view }
  local camera = self.three_d and view
  pl:push()
  if self.three_d then
    pl:transform({ { 1, 0, 0 }, { 0, 0, 1 }, { 0, -1, 0 } })
    local e = select(4, self:_eye(camera))
    ctx.eye = vec(e[1], -e[3], e[2])
  end
  local ok, err = pcall(function()
    self:_draw_states(pl, ctx, camera)
    self:_draw_hud(pl, ctx.hud, camera)
  end)
  pl:pop()
  I.drawing = previous
  if not ok then error(err, 0) end
end

--- An animation's states with each backing moved right before the first
--- state of what it backs: a Tex's backing is its submobject, so the family
--- order would draw it over the text.
local function backings_first(states)
  local index, order = {}, {}
  for i, s in ipairs(states) do
    if s.source then index[s.source] = i end
    order[i] = { s, i }
  end
  local moved = false
  for _, entry in ipairs(order) do
    local backed = entry[1].source and entry[1].source.backing
    if backed then
      for _, leaf in ipairs(backed:family_leaves()) do
        local i = index[leaf]
        if i and not leaf.backing then
          if i < entry[2] then entry[2], moved = i - 0.5 + entry[2] * 1e-9, true end
          break
        end
      end
    end
  end
  if not moved then return states end
  table.sort(order, function(a, b) return a[2] < b[2] end)
  local out = {}
  for i, entry in ipairs(order) do out[i] = entry[1] end
  return out
end

--- Draws what is on screen in `ctx.frame` (see `_prepare`) in order.
function Scene:_draw_states(pl, ctx, camera)
  local frame = ctx.frame
  local claimed_by, states_of = frame.claimed_by, frame.states_of
  local drawn = {}
  for _, leaf in ipairs(frame.leaves) do
    local owner = claimed_by[leaf]
    if owner then
      if not drawn[owner] then
        drawn[owner] = true
        for _, s in ipairs(backings_first(states_of[owner])) do self:_draw_one(pl, s, ctx, camera) end
      end
    elseif leaf.kind == 'dynamic' then
      self:_draw_dynamic(pl, self:_history_state(leaf, frame.reader.time) or leaf, ctx, camera)
    else
      local s = self:_history_state(leaf, frame.reader.time)
      if s then self:_draw_one(pl, s, ctx, camera) end
    end
  end
  -- Animations of mobjects not in the scene (flashes) draw last.
  for _, seg in ipairs(frame.active) do
    for _, a in ipairs(seg.animations) do
      if not drawn[a] and #a:_claims() == 0 then
        for _, s in ipairs(states_of[a]) do self:_draw_one(pl, s, ctx, camera) end
      end
    end
  end
end

--- A fixed-in-frame state of a 2D scene where the camera `view` shows it:
--- frame coordinates follow the camera's focus and zoom, so the state keeps
--- its place and size on screen.
local function in_view(s, view, frame_height)
  local k, f = view.height / frame_height, tovec(view.focus)
  if k == 1 and f[1] == 0 and f[2] == 0 and f[3] == 0 then return s end
  local function map(points)
    local out = {}
    for i = 1, #points, 3 do
      out[i], out[i + 1], out[i + 2] = f[1] + points[i] * k, f[2] + points[i + 1] * k, f[3] + points[i + 2] * k
    end
    return out
  end
  local c = {}
  for key, v in pairs(s) do c[key] = v end
  c.points = map(s.points)
  if s.fill_points then c.fill_points = map(s.fill_points) end
  if s.radius then c.radius = s.radius * k end
  if s.tip_length then c.tip_length = s.tip_length * k end
  return c
end

--- Draws what a redrawn (`always_redraw`) leaf builds from its state `s`:
--- the builder gets the state (its style fields as animated), and the
--- state's `stroke_opacity` fades everything built (unless the leaf is
--- `styled`: its builder applies the style itself), so FadeIn/FadeOut and
--- style Transforms of a redrawn mobject show while they run.
function Scene:_draw_dynamic(pl, s, ctx, camera)
  local built = s.builder and s.builder(s)
  if not built then return end
  local fade = s.stroke_opacity or 1
  if fade <= 0 then return end
  local states = {}
  for _, sub in ipairs(built:family_leaves()) do
    local state = snapshot(sub)
    if fade < 1 and not (s.source or s).styled then
      state.stroke_opacity = (state.stroke_opacity or 1) * fade
      state.fill_opacity = (state.fill_opacity or 0) * fade
    end
    states[#states + 1] = state
  end
  -- Backings (a leaf's own `add_background_rectangle`) draw first.
  for _, state in ipairs(backings_first(states)) do self:_draw_one(pl, state, ctx, camera) end
end

--- Draws a state; fixed-in-frame ones in 3D wait for `_draw_hud`.
function Scene:_draw_one(pl, s, ctx, camera)
  if s.kind == 'value' or s.kind == 'group' then return end
  if s.kind == 'dynamic' then return self:_draw_dynamic(pl, s, ctx, camera) end
  if s.fixed_in_frame then
    if self.three_d and camera then
      ctx.hud[#ctx.hud + 1] = s
      return
    end
    if not self.three_d and ctx.view then s = in_view(s, ctx.view, self.frame_height) end
  end
  draw_state(pl, s, ctx)
end

--- The camera's right, up and back axes and eye position in world
--- coordinates (y up), and its pose.
function Scene:_eye(camera)
  local pose = self:_pose(camera, 0)
  local sy, cy = sin(pose.yaw), cos(pose.yaw)
  local sp, cp = sin(-pose.pitch), cos(-pose.pitch)
  local back = vec(sy * cp, -sp, cy * cp)
  local f = pose.focus
  return vec(cy, 0, -sy), vec(sy * sp, cp, cy * sp), back, vec(f[1], f[2], f[3]) + back * pose.radius, pose
end

-- Fixed-in-frame states sit this fraction of the camera distance in front
-- of the eye, so the scene's 3D content does not cover them.
local HUD_DEPTH = 0.25
-- Each later state sits this much closer still (as a fraction of the HUD's
-- distance), so a backing never covers the text drawn after it.
local HUD_STEP = 2e-4

--- Draws fixed-in-frame states over the 3D scene in their drawing order, in
--- frame coordinates: the frame (`frame_height` tall at zoom 1) fills the
--- view at any zoom, distance or angle.
function Scene:_draw_hud(pl, states, camera)
  if #states == 0 then return end
  local right, up, back, eye, pose = self:_eye(camera)
  -- The camera's view of the frame at its focus, scaled down to each depth.
  local at_focus = camera.height / self.frame_height
  local flat_ctx = { style = 'flat', three_d = false }
  for k, s in ipairs(states) do
    local depth = pose.radius * HUD_DEPTH * max(0.5, 1 - (k - 1) * HUD_STEP)
    local scale = at_focus * depth / pose.radius
    local o = eye - back * depth
    pl:push()
    pl:origin()
    pl:translate(o[1], o[2], o[3])
    pl:transform({ { right[1] * scale, up[1] * scale, back[1] * scale },
      { right[2] * scale, up[2] * scale, back[2] * scale },
      { right[3] * scale, up[3] * scale, back[3] * scale } })
    draw_state(pl, s, flat_ctx)
    pl:pop()
  end
end

--- Defines `pipeline.conf` and `pipeline.draw` for this scene, keeping any
--- the script already has: its `conf` runs after the scene's settings, its
--- `draw` after the scene is drawn.
function Scene:install()
  local conf, draw = pipeline.conf, pipeline.draw
  local scene = self
  function pipeline.conf(t)
    scene:configure(t)
    local keys, aspect = t.camera, t.view.frameAspect
    if conf then conf(t) end
    -- A script that sets its own camera frames it for the canvas itself.
    if t.camera ~= keys and not scene.fit and type(t.view) == 'table' and t.view.frameAspect == aspect then
      t.view.frameAspect = nil
    end
  end
  function pipeline.draw(pl)
    scene:draw(pl, pipeline.timeline.getTime())
    if draw then draw(pl) end
  end
  return self
end

I.Scene = Scene
