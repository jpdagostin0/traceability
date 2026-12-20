-- Stream lines: trajectories of a vector field drawn as curves (manim's
-- StreamLines) and flashes running along them over and over
-- (AnimatedStreamLines), the flowing fluid of the 2018 divergence and curl
-- scenes. Also ambient motion (`m.always_rotate`): a scene is a timeline,
-- so anything manim moves with a dt updater is drawn from the time being
-- shown (`m.frame_time`) instead.

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local floor, sqrt, min, max, abs = math.floor, math.sqrt, math.min, math.max, math.abs
local vec, rgb, new_mobject = I.vec, I.rgb, I.new_mobject

-- A small LCG in [0, 1): deterministic and independent of math.random.
local function lcg(seed)
  local s = floor(seed or 1) % 2147483647
  if s <= 0 then s = s + 2147483646 end
  return function()
    s = (s * 16807) % 2147483647
    return (s - 1) / 2147483646
  end
end

--- manim's start points: a grid `delta_x` by `delta_y` (0.5) over
--- `x_min..x_max` (-8..8) and `y_min..y_max` (-4..4), `n_repeats` (1) times,
--- each point pushed up and right by up to `noise_factor` (delta_y / 2).
local function grid_start_points(cfg, random)
  local x0, x1 = cfg.x_min or -8, cfg.x_max or 8
  local y0, y1 = cfg.y_min or -4, cfg.y_max or 4
  local dx, dy = cfg.delta_x or 0.5, cfg.delta_y or 0.5
  local noise = cfg.noise_factor or dy / 2
  local out = {}
  for _ = 1, cfg.n_repeats or 1 do
    for i = 0, floor((x1 - x0) / dx + 1e-6) do
      for j = 0, floor((y1 - y0) / dy + 1e-6) do
        out[#out + 1] = vec(x0 + i * dx + noise * random(), y0 + j * dy + noise * random(), 0)
      end
    end
  end
  return out
end

--- Curves following `func` from many start points for `virtual_time` (3)
--- each (manim's StreamLines). Start points come from
--- `start_points_generator(start_points_generator_config)` (a list of
--- points) or a jittered grid (`x_min`, `x_max`, `y_min`, `y_max`,
--- `delta_x`, `delta_y`, `n_repeats`, `noise_factor` in
--- `start_points_generator_config` or the options themselves; seeded by
--- `random_seed`). As in manim,
--- lines are Euler steps of `dt` (0.05) that stop beyond `cutoff_norm`
--- (15), kept as at most `n_anchors_per_line` (30) points evenly spaced in
--- time. With `color_lines_by_magnitude` (true) lines are coloured by the
--- field's magnitude along `colors` (DEFAULT_SCALAR_FIELD_COLORS) between
--- `min_magnitude` (0.5) and `max_magnitude` (1.5); passing flashes take
--- the colour where they are. Otherwise `color` (BLUE_D). `stroke_width`
--- (1), `stroke_opacity` (1). Lines keep `duration`.
--- manimgl's keywords (the 2020+ videos) work too: the grid from `x_range`/
--- `y_range` (`{ min, max, step }`, -8..8 and -4..4 by 1) times `step_multiple`
--- (0.5), jittered by `noise_factor` (half a y step); lines stop once
--- `arc_len` long (or after `max_time_steps`, 200) and keep
--- `n_samples_per_line` points; `magnitude_range`, `color_by_magnitude`,
--- `stroke_color` and `seed`. Such lines flash over their own `duration`
--- in AnimatedStreamLines, as manimgl's do.
function M.StreamLines(func, opts)
  opts = opts or {}
  local random = lcg(opts.random_seed or opts.seed or 1)
  local cfg = opts.start_points_generator_config or {}
  -- The 2019 code also takes the grid keys directly.
  for _, k in ipairs({ 'x_min', 'x_max', 'y_min', 'y_max', 'delta_x', 'delta_y', 'n_repeats', 'noise_factor' }) do
    if opts[k] ~= nil and cfg[k] == nil then cfg[k] = opts[k] end
  end
  local gl = opts.arc_len or opts.x_range or opts.y_range or opts.step_multiple
  if gl and not opts.start_points_generator_config then
    local xr, yr = opts.x_range or { -8, 8, 1 }, opts.y_range or { -4, 4, 1 }
    local mult = opts.step_multiple or 0.5
    cfg = { x_min = xr[1], x_max = xr[2], y_min = yr[1], y_max = yr[2], delta_x = (xr[3] or 1) * mult,
      delta_y = (yr[3] or 1) * mult, noise_factor = opts.noise_factor or (yr[3] or 1) / 2 }
  end
  local starts = opts.start_points_generator and opts.start_points_generator(cfg) or grid_start_points(cfg, random)
  local virtual_time = opts.virtual_time or 3
  local dt = opts.dt or 0.05
  local arc_len = gl and (opts.arc_len or 3)
  local steps = arc_len and (opts.max_time_steps or 200) or max(1, floor(virtual_time / dt + 0.5))
  local anchors = max(2, opts.n_samples_per_line or opts.n_anchors_per_line or (arc_len and 10) or 30)
  -- manimgl's lines end by length: keep every step, thin out at the end.
  local stride = arc_len and 1 or math.ceil(steps / (anchors - 1))
  local cutoff = (opts.cutoff_norm or 15) ^ 2
  local by_magnitude = opts.color_lines_by_magnitude ~= false and opts.color_by_magnitude ~= false
  local colors = opts.colors or M.DEFAULT_SCALAR_FIELD_COLORS
  local mr = opts.magnitude_range or {}
  local lo, hi = opts.min_magnitude or mr[1] or 0.5, opts.max_magnitude or mr[2] or 1.5
  -- Magnitude colours, quantised to a shared palette.
  local LEVELS = 48
  local palette = {}
  for k = 0, LEVELS do palette[k + 1] = rgb(M.color_by_magnitude(lo + (hi - lo) * k / LEVELS, lo, hi, colors)) end
  local function level(mag)
    if hi <= lo then return 1 end
    return floor(max(0, min(1, (mag - lo) / (hi - lo))) * LEVELS + 0.5) + 1
  end
  local width = opts.stroke_width or 1
  local plain = rgb(opts.color or opts.stroke_color or M.BLUE_D)
  local lines = M.VGroup()
  lines.func = func
  lines.virtual_time = virtual_time
  lines.flash_by_duration = arc_len and true or nil
  for _, start in ipairs(starts) do
    local p = I.tovec(start)
    local x, y, z = p[1], p[2], p[3] or 0
    local pts, mags = { x, y, z }, {}
    local total, count_ = 0, 0
    local done, length = 0, 0
    for k = 1, steps do
      local v = func(vec(x, y, z))
      local vx, vy, vz = v[1] or 0, v[2] or 0, v[3] or 0
      local mag = sqrt(vx * vx + vy * vy + vz * vz)
      if (k - 1) % stride == 0 then mags[#mags + 1] = mag end
      total, count_ = total + mag, count_ + 1
      x, y, z = x + vx * dt, y + vy * dt, z + vz * dt
      done = k
      if k % stride == 0 or k == steps then
        pts[#pts + 1], pts[#pts + 2], pts[#pts + 3] = x, y, z
        if #mags < #pts / 3 then mags[#mags + 1] = mag end
      end
      if x * x + y * y + z * z > cutoff or x ~= x then break end
      length = length + mag * dt
      if arc_len and length > arc_len then break end
    end
    if done % stride ~= 0 and done ~= steps then
      pts[#pts + 1], pts[#pts + 2], pts[#pts + 3] = x, y, z
    end
    if arc_len and #pts / 3 > anchors then
      -- n_samples_per_line points evenly spread over the steps taken.
      local all, all_mags, count = pts, mags, #pts / 3
      pts, mags = {}, {}
      for k = 0, anchors - 1 do
        local i = floor(k * (count - 1) / (anchors - 1) + 0.5)
        pts[#pts + 1], pts[#pts + 2], pts[#pts + 3] = all[3 * i + 1], all[3 * i + 2], all[3 * i + 3]
        mags[#mags + 1] = all_mags[min(i + 1, #all_mags)]
      end
    end
    local n = #pts / 3
    local moved = abs(pts[3 * n - 2] - pts[1]) + abs(pts[3 * n - 1] - pts[2]) + abs(pts[3 * n] - pts[3])
    if n >= 2 and moved > 1e-6 then
      local line = M.VMobject({}, { stroke_width = width, color = plain, stroke_opacity = opts.stroke_opacity })
      line.points = pts
      line.duration = done * dt
      if by_magnitude then
        local list = {}
        for k = 1, n do list[k] = palette[level(mags[min(k, #mags)] or 0)] end
        line.sample_colors = list
        line.stroke_color = palette[level(total / max(1, count_))]
      end
      lines:add(line)
    end
  end
  return lines
end

-- The stretch of a polyline (flat points, n of them) from fraction a to b
-- of its samples, interpolated at the ends.
local function slice(points, n, a, b)
  local out = {}
  local function put(s)
    local k = min(floor(s), n - 2)
    local f = s - k
    local i = 3 * k
    out[#out + 1] = points[i + 1] + (points[i + 4] - points[i + 1]) * f
    out[#out + 1] = points[i + 2] + (points[i + 5] - points[i + 2]) * f
    out[#out + 1] = points[i + 3] + (points[i + 6] - points[i + 3]) * f
  end
  local s0, s1 = a * (n - 1), b * (n - 1)
  put(s0)
  for k = floor(s0) + 1, math.ceil(s1) - 1 do
    local i = 3 * k
    out[#out + 1], out[#out + 2], out[#out + 3] = points[i + 1], points[i + 2], points[i + 3]
  end
  put(s1)
  return out
end

local AnimatedStreamLines = I.class('AnimatedStreamLines')

--- Flashes passing along every line of `stream_lines` again and again
--- while the scene runs (manim's AnimatedStreamLines): each line starts
--- after a random delay of up to `lag_range` (4) seconds, then a window
--- `time_width` (0.3) of it runs from start to end every `run_time` (4)
--- seconds (manimgl-style lines: each over its own `duration`).
--- `line_anim_class = 'ShowPassingFlashWithThinningStrokeWidth'`
--- (or `thinning = true`) tapers each flash from its head (`n_segments`, 2).
--- `warm_up` seconds (manim's `update(3)` before adding) skips the start-up.
--- The clock starts when the scene adds it (or at `start_time`).
--- `opacity` is a ValueTracker: `fade_in`/`fade_out` animate it (manim's
--- VFadeIn/VFadeOut of the animation's mobject).
function M.AnimatedStreamLines(stream_lines, opts)
  opts = opts or {}
  local cfg = opts.line_anim_config or {}
  local random = lcg(opts.random_seed or 7)
  local mob = new_mobject('dynamic', {})
  setmetatable(mob, AnimatedStreamLines)
  mob.stream_lines = stream_lines
  mob.lag_range = opts.lag_range or 4
  mob.run_time = cfg.run_time or opts.run_time or 4
  mob.by_duration = stream_lines.flash_by_duration and not (cfg.run_time or opts.run_time)
  mob.time_width = cfg.time_width or opts.time_width or 0.3
  local thinning = opts.thinning or opts.line_anim_class == 'ShowPassingFlashWithThinningStrokeWidth'
  mob.n_segments = thinning and (cfg.n_segments or opts.n_segments or 2) or 1
  if thinning and not (cfg.time_width or opts.time_width) then mob.time_width = 0.3 end
  mob.warm_up = opts.warm_up or 0
  mob.start_time = opts.start_time
  mob.opacity = M.ValueTracker(opts.opacity or 1)
  mob.delays = {}
  for i = 1, #stream_lines.submobjects do mob.delays[i] = mob.lag_range * random() end
  mob.builder = function() return mob:_build() end
  return mob
end

function AnimatedStreamLines:on_scene_add(scene)
  if self.start_time == nil then self.start_time = scene.time end
end

function AnimatedStreamLines:_build()
  local t = M.frame_time()
  local out = M.VGroup()
  if not t then return out end
  local opacity = self.opacity:get_value()
  if opacity <= 0 then return out end
  local elapsed = t - (self.start_time or 0) + self.warm_up
  local width, segs = self.time_width, self.n_segments
  for i, line in ipairs(self.stream_lines.submobjects) do
    local local_t = elapsed - self.delays[i]
    if local_t > 0 then
      local period = self.by_duration and max(line.duration or 1, 0.1) or self.run_time
      local alpha = (local_t % period) / period
      local pts = line.points
      local n = #pts / 3
      for k = 1, segs do
        -- Thinning: the widest window is the faintest, the head the thickest.
        local tw = width * (segs - k + 1) / segs
        local upper = alpha * (1 + tw)
        local a, b = max(0, upper - tw), min(1, upper)
        if b - a > 1e-6 then
          local piece = new_mobject('path', {
            points = slice(pts, n, a, b), closed = false,
            stroke_color = line.sample_colors and line.sample_colors[floor(b * (n - 1) + 0.5) + 1] or line.stroke_color,
            stroke_width = line.stroke_width * k / segs, stroke_opacity = (line.stroke_opacity or 1) * opacity,
            fill_opacity = 0,
          })
          out:add(piece)
        end
      end
    end
  end
  return out
end

--- Fades the flashing in over `run_time` (1).
function AnimatedStreamLines:fade_in(opts)
  self.opacity:set_value(0)
  return M.ChangeValue(self.opacity, 1, opts)
end

--- Fades the flashing out over `run_time` (1).
function AnimatedStreamLines:fade_out(opts)
  return M.ChangeValue(self.opacity, 0, opts)
end

local AlwaysRotate = I.class('AlwaysRotate')

--- `mob` turning at `rate` radians per second (manim's always_rotate)
--- about `about_point` (its centre) from when the scene adds it (or
--- `start_time`): a mobject drawn as a rotated copy of `mob` at each time.
--- Add the returned mobject instead of `mob`.
function M.always_rotate(mob, opts)
  opts = opts or {}
  local r = new_mobject('dynamic', {})
  setmetatable(r, AlwaysRotate)
  r.rotating = mob
  r.rate = opts.rate or (20 * math.pi / 180)
  r.about_point = opts.about_point
  r.start_time = opts.start_time
  r.builder = function()
    local t = M.frame_time() or r.start_time or 0
    local copy = mob:copy()
    copy:rotate(r.rate * (t - (r.start_time or 0)), { about_point = r.about_point or mob:get_center() })
    return copy
  end
  return r
end

function AlwaysRotate:on_scene_add(scene)
  if self.start_time == nil then self.start_time = scene.time end
end
