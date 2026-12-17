-- Scenes: the timeline of adds, plays and waits, checkpoints of what changed,
-- the camera, and drawing at any time.

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local sin, cos, atan2, floor, min, max, PI, unpack = math.sin, math.cos, math.atan2, math.floor, math.min, math.max, math.pi, unpack or table.unpack
local tovec, vec, smooth, flat, lerp, snapshot = I.tovec, I.vec, I.smooth, I.flat, I.lerp, I.snapshot
local draw_state = I.draw_state

local Scene = {}
Scene.__index = Scene
M.SceneClass = Scene

--- A 2D scene: orthographic, front facing, manim's 8 unit tall frame.
function M.Scene(opts)
  opts = opts or {}
  local s = setmetatable({
    time = 0,
    mobjects = {},
    checkpoints = {},
    histories = {},
    segments = {},
    three_d = opts.three_d or false,
    background = opts.background == nil and M.BLACK or opts.background,
    title = opts.title,
    camera_events = {},
    camera_state = {
      phi = 0, theta = -PI / 2, focus = vec(), height = M.FRAME_HEIGHT,
    },
    ambient = {},
  }, Scene)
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

--- Makes `mob` drawn from now on, if it is not already.
function Scene:_ensure_added(mob)
  for _, m in ipairs(self.mobjects) do if m == mob then return end end
  self.mobjects[#self.mobjects + 1] = mob
end

function Scene:add(...)
  for _, mob in ipairs({ ... }) do
    self:remove(mob)
    self.mobjects[#self.mobjects + 1] = mob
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

function Scene:remove(...)
  for _, mob in ipairs({ ... }) do
    for i = #self.mobjects, 1, -1 do
      if self.mobjects[i] == mob then table.remove(self.mobjects, i) end
    end
  end
  self:_checkpoint()
  return self
end

function Scene:clear()
  self.mobjects = {}
  self:_checkpoint()
  return self
end

--- Records which leaves are drawn from now on and snapshots the changed ones.
function Scene:_checkpoint()
  self.settled = false
  for _, leaf in ipairs(I.registry) do
    if leaf.kind ~= 'group' then
      local history = self.histories[leaf]
      if not history then
        history = {}
        self.histories[leaf] = history
      end
      local last = history[#history]
      if not last or last.version ~= leaf.version then
        local s = snapshot(leaf)
        s.version = leaf.version
        s.time = self.time
        if last and last.time == self.time then history[#history] = s else history[#history + 1] = s end
      end
    end
  end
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
  local stable = {}
  for i, leaf in ipairs(leaves) do stable[i] = { leaf, i } end
  table.sort(stable, function(a, b)
    local za, zb = a[1].z_index or 0, b[1].z_index or 0
    if za ~= zb then return za < zb end
    return a[2] < b[2]
  end)
  for i, pair in ipairs(stable) do leaves[i] = pair[1] end
  local list = self.checkpoints
  if list[#list] and list[#list].time == self.time then
    list[#list].leaves = leaves
  else
    list[#list + 1] = { time = self.time, leaves = leaves }
  end
end

--- Plays animations together, then moves the scene clock on.
--- The last argument may be `{ run_time, rate_func, lag_ratio }`.
function Scene:play(...)
  local args = { ... }
  local opts = {}
  if #args > 0 and getmetatable(args[#args]) == nil and args[#args].mobject == nil and not args[#args].calls then
    opts = table.remove(args)
  end
  if #args == 0 then return self end
  local run_time = opts.run_time
  if not run_time then
    run_time = 0
    for _, a in ipairs(args) do run_time = max(run_time, a.run_time) end
  end
  for _, a in ipairs(args) do
    if opts.rate_func then a.rate_func = opts.rate_func end
    if opts.lag_ratio then a.lag_ratio = opts.lag_ratio end
    a:_begin(self)
  end
  self:_checkpoint()
  local t0 = self.time
  local claims = {}
  for _, a in ipairs(args) do
    for _, leaf in ipairs(a:_claims()) do claims[leaf] = a end
  end
  self.segments[#self.segments + 1] = {
    t0 = t0, t1 = t0 + run_time, animations = args, claims = claims, run_time = run_time,
  }
  for _, a in ipairs(args) do a:_finish(self) end
  self.time = t0 + run_time
  self:_checkpoint()
  return self
end

function Scene:wait(duration)
  self:_checkpoint()
  self.time = self.time + (duration or 1)
  self:_checkpoint()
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
  if opts.zoom then c.height = M.FRAME_HEIGHT / opts.zoom end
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

function Scene:stop_ambient_camera_rotation()
  local last = self.ambient[#self.ambient]
  if last and not last.t1 then last.t1 = self.time end
  return self
end

--- The camera (manim angles, focus and frame height) at time `t`.
function Scene:camera_at(t)
  local c = { phi = 0, theta = -PI / 2, focus = vec(), height = M.FRAME_HEIGHT }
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
  for _, r in ipairs(self.ambient) do
    local stop = r.t1 or math.huge
    if t > r.t0 then c.theta = c.theta + r.rate * (min(t, stop) - r.t0) end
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

--- Camera keyframes for `t.camera`, sampled where the camera moves.
function Scene:camera_keys()
  local keys = { self:_pose(self:camera_at(0), 0) }
  local moving = #self.ambient > 0
  for _, e in ipairs(self.camera_events) do if e.t1 > 0 then moving = true end end
  if not moving then return keys end
  local step = 1 / 15
  local n = math.ceil(self.time / step)
  for i = 1, n do
    local t = min(self.time, i * step)
    keys[#keys + 1] = self:_pose(self:camera_at(t), t)
  end
  return keys
end

--- Fills the config table: duration, view and camera keys.
function Scene:configure(t)
  self:_checkpoint()
  if self.title then t.title = self.title end
  t.timeline.duration = self.time > 0 and self.time or 1
  t.timeline.loop = false
  if self.three_d then
    t.view = { projection = 'perspective', orbit = true, grid = false, shading = 'lit',
      background = self.background or nil }
  else
    t.view = { projection = 'orthographic', orbit = false, grid = false, shading = 'flat',
      background = self.background or nil }
  end
  t.camera = self:camera_keys()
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
  for _, seg in ipairs(frame.active) do
    local raw = (t - seg.t0) / seg.run_time
    for _, a in ipairs(seg.animations) do
      local states = a:_states(a.rate_func(max(0, min(1, raw))))
      states_of[a] = states
      for leaf, owner in pairs(seg.claims) do if owner == a then claimed_by[leaf] = a end end
      for _, s in ipairs(states) do if s.source then now[s.source] = s end end
    end
  end
  local scene = self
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
  local claimed_by, states_of = frame.claimed_by, frame.states_of
  local active = frame.active
  local previous = I.drawing
  I.drawing = frame.reader
  local ctx = { style = self.three_d and 'tube' or 'flat', three_d = self.three_d }
  local camera = self.three_d and self:camera_at(t)
  pl:push()
  if self.three_d then
    pl:transform({ { 1, 0, 0 }, { 0, 0, 1 }, { 0, -1, 0 } })
  end
  local drawn = {}
  local ok, err = pcall(function()
    for _, leaf in ipairs(frame.leaves) do
      local owner = claimed_by[leaf]
      if owner then
        if not drawn[owner] then
          drawn[owner] = true
          for _, s in ipairs(states_of[owner]) do self:_draw_one(pl, s, ctx, camera) end
        end
      elseif leaf.kind == 'dynamic' then
        local built = leaf.builder()
        if built then
          for _, sub in ipairs(built:family_leaves()) do self:_draw_one(pl, snapshot(sub), ctx, camera) end
        end
      else
        local s = self:_history_state(leaf, t)
        if s then self:_draw_one(pl, s, ctx, camera) end
      end
    end
    -- Animations of mobjects not in the scene (flashes) draw last.
    for _, seg in ipairs(active) do
      for _, a in ipairs(seg.animations) do
        if not drawn[a] and #a:_claims() == 0 then
          for _, s in ipairs(states_of[a]) do self:_draw_one(pl, s, ctx, camera) end
        end
      end
    end
  end)
  pl:pop()
  I.drawing = previous
  if not ok then error(err, 0) end
end

--- Draws a state, placing fixed-in-frame ones relative to the camera.
function Scene:_draw_one(pl, s, ctx, camera)
  if s.kind == 'value' or s.kind == 'group' then return end
  if s.fixed_in_frame and self.three_d and camera then
    local pose = self:_pose(camera, 0)
    local scale = camera.height / M.FRAME_HEIGHT
    local sy, cy = sin(pose.yaw), cos(pose.yaw)
    local sp, cp = sin(-pose.pitch), cos(-pose.pitch)
    local right = vec(cy, 0, -sy)
    local up = vec(sy * sp, cp, cy * sp)
    local f = pose.focus
    pl:push()
    pl:origin()
    pl:translate(f[1], f[2], f[3])
    pl:transform({ { right[1] * scale, up[1] * scale, 0 }, { right[2] * scale, up[2] * scale, 0 },
      { right[3] * scale, up[3] * scale, 1 } })
    draw_state(pl, s, { style = 'flat', three_d = false })
    pl:pop()
    return
  end
  draw_state(pl, s, ctx)
end

--- Defines `pipeline.conf` and `pipeline.draw` for this scene, keeping any
--- the script already has: its `conf` runs after the scene's settings, its
--- `draw` after the scene is drawn.
function Scene:install()
  local conf, draw = pipeline.conf, pipeline.draw
  local scene = self
  function pipeline.conf(t)
    scene:configure(t)
    if conf then conf(t) end
  end
  function pipeline.draw(pl)
    scene:draw(pl, pipeline.timeline.getTime())
    if draw then draw(pl) end
  end
  return self
end
