-- Stream lines of a vector field (manimlib's StreamLines and
-- AnimatedStreamLines, mobject/vector_field.py): short integral curves
-- started on a jittered grid, and flashes running along them for as long
-- as they are on screen.

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local floor, sqrt, max, min = math.floor, math.sqrt, math.max, math.min
local vec, tovec = I.vec, I.tovec

-- A small deterministic generator (frames must not depend on draw order).
local function lcg(seed)
  local s = seed % 2147483647
  if s <= 0 then s = s + 2147483646 end
  return function()
    s = (s * 16807) % 2147483647
    return (s - 1) / 2147483646
  end
end

--- Stream lines of `func(point)` (scene coordinates in and out): from every
--- point of a grid `step_multiple` (0.5) times `x_range`/`y_range` steps
--- apart ({ min, max, step }; -8..8 and -4..4 by 1), moved by up to
--- `noise_factor` (half a grid step; drawn from `seed`), the curve is
--- followed with Euler steps of `dt` (0.05) until it is `arc_len` (3) long,
--- `max_time_steps` (200) pass or it leaves `cutoff_norm` (15), then
--- smoothed through `n_samples_per_line` (10) of its points. Lines are
--- `stroke_color` (WHITE) or, with `color_by_magnitude` (true), coloured
--- by the field's mean speed along them over `magnitude_range` ({ 0, 2 })
--- with `colors` (DEFAULT_SCALAR_FIELD_COLORS). Each line keeps `duration`
--- (its flow time), which AnimatedStreamLines runs it over.
function M.StreamLines(func, opts)
  opts = opts or {}
  local xr, yr = opts.x_range or { -8, 8, 1 }, opts.y_range or { -4, 4, 1 }
  local mult = opts.step_multiple or 0.5
  local sx, sy = (xr[3] or 1) * mult, (yr[3] or 1) * mult
  local noise = opts.noise_factor or sx / 2
  local dt, arc_len = opts.dt or 0.05, opts.arc_len or 3
  local max_steps, cutoff = opts.max_time_steps or 200, opts.cutoff_norm or 15
  local n_samples = opts.n_samples_per_line or 10
  local by_mag = opts.color_by_magnitude ~= false
  local mr = opts.magnitude_range or { 0, 2 }
  local width, opacity = opts.stroke_width or 1, opts.stroke_opacity or 1
  local rand = lcg(opts.seed or 1)
  local lines = M.VGroup()
  local nx, ny = floor((xr[2] - xr[1]) / sx + 1e-6), floor((yr[2] - yr[1]) / sy + 1e-6)
  for i = 0, nx do
    for j = 0, ny do
      local x = xr[1] + i * sx + noise * (2 * rand() - 1)
      local y = yr[1] + j * sy + noise * (2 * rand() - 1)
      local pts = { { x, y, 0 } }
      local total, speed_sum, steps = 0, 0, 0
      for _ = 1, max_steps do
        local v = tovec(func(vec(x, y, 0)))
        local nx2, ny2 = x + dt * v[1], y + dt * v[2]
        if nx2 * nx2 + ny2 * ny2 > cutoff * cutoff or nx2 ~= nx2 then break end
        local d = sqrt((nx2 - x) ^ 2 + (ny2 - y) ^ 2)
        x, y = nx2, ny2
        pts[#pts + 1] = { x, y, 0 }
        total, speed_sum, steps = total + d, speed_sum + d / dt, steps + 1
        if total > arc_len then break end
      end
      if steps >= 2 then
        local step = max(1, floor(#pts / n_samples))
        local picked = {}
        for k = 1, #pts, step do picked[#picked + 1] = pts[k] end
        if picked[#picked] ~= pts[#pts] then picked[#picked + 1] = pts[#pts] end
        local color = opts.stroke_color or M.WHITE
        if by_mag then color = M.color_by_magnitude(speed_sum / steps, mr[1], mr[2], opts.colors) end
        local line = M.VMobject(picked, { stroke_color = color, stroke_width = width, stroke_opacity = opacity })
        if #picked >= 3 then line:make_smooth(4) end
        line.duration = steps * dt
        lines:add(line)
      end
    end
  end
  return lines
end

--- Flashes running along every line of `stream_lines` forever (manim's
--- AnimatedStreamLines with VShowPassingFlash): each line shows a window
--- `time_width` (0.3) of its length passing over its `duration`, starting
--- up to `lag_range` (4) seconds after `start_time` (0, scene seconds; pass
--- `scene.time` when adding it), then repeating. `opacity` (a number or a
--- ValueTracker) scales the strokes, for fading the whole set. Returns an
--- always-redrawn mobject.
function M.AnimatedStreamLines(stream_lines, opts)
  opts = opts or {}
  local width = opts.time_width or (opts.line_anim_config or {}).time_width or 0.3
  local lag = opts.lag_range or 4
  local t0 = opts.start_time or 0
  local rand = lcg(opts.seed or 7)
  local entries = {}
  for _, line in ipairs(stream_lines.submobjects) do
    entries[#entries + 1] = {
      points = line.points, delay = lag * rand(), period = max(line.duration or 1, 0.1),
      color = line.stroke_color, width = line.stroke_width, opacity = line.stroke_opacity or 1,
    }
  end
  local partial_path = I.partial_path
  local result = M.always_redraw(function()
    local group = M.VGroup()
    local t = (I.drawing and I.drawing.time or t0) - t0
    local o = opts.opacity
    if type(o) == 'table' then o = o:get_value() end
    o = o or 1
    if o <= 0 then return group end
    for _, e in ipairs(entries) do
      local tt = t - e.delay
      if tt >= 0 then
        local alpha = (tt % e.period) / e.period
        local upper = alpha * (1 + width)
        local a, b = max(0, upper - width), min(1, upper)
        if b - a > 1e-3 then
          local pts = partial_path(e.points, false, a, b)
          if #pts >= 6 then
            local leaf = M.VMobject({}, { stroke_width = e.width, stroke_opacity = e.opacity * o })
            leaf.points = pts
            leaf.stroke_color = e.color
            group:add(leaf)
          end
        end
      end
    end
    return group
  end)
  result.stream_lines = stream_lines
  return result
end

