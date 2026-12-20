-- Stream lines of a vector field (manim's StreamLines and
-- AnimatedStreamLines with ShowPassingFlashWithThinningStrokeWidth).
--
-- manim animates each line with a looping passing flash driven by dt
-- updaters; here the flashes are a function of scene time, drawn by one
-- redrawn mobject.

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local floor, sqrt, max, min = math.floor, math.sqrt, math.max, math.min
local vec = I.vec

--- Lines following `func` from a grid of starting points `delta_x` by
--- `delta_y` (0.5) apart over `x_min..x_max` (-8..8), `y_min..y_max`
--- (-4..4), each traced for `virtual_time` (3) in `n_anchors` (30) steps
--- and coloured by the field's magnitude at its start (`colors`,
--- `min_magnitude` 0, `max_magnitude` 2, as VectorField). Lines shorter
--- than `min_length` (0.2) are dropped. Steps are at most `max_step`
--- (0.25) long. Each line keeps `line_points`.
function M.StreamLines(func, opts)
  opts = opts or {}
  local x0, x1 = opts.x_min or -8, opts.x_max or 8
  local y0, y1 = opts.y_min or -4, opts.y_max or 4
  local dx, dy = opts.delta_x or 0.5, opts.delta_y or 0.5
  local T, n = opts.virtual_time or 3, opts.n_anchors or 30
  local colors = opts.colors or M.DEFAULT_SCALAR_FIELD_COLORS
  local lo, hi = opts.min_magnitude or 0, opts.max_magnitude or 2
  local group = M.VGroup()
  local nx, ny = floor((x1 - x0) / dx + 1e-6), floor((y1 - y0) / dy + 1e-6)
  for i = 0, nx do
    for j = 0, ny do
      -- manim jitters the starts by noise_factor (delta / 2); a fixed
      -- offset pattern keeps frames reproducible.
      local jx = ((i * 7 + j * 13) % 10 / 10 - 0.5) * dx / 2
      local jy = ((i * 11 + j * 3) % 10 / 10 - 0.5) * dy / 2
      local start = vec(x0 + i * dx + jx, y0 + j * dy + jy, 0)
      local path = M.flow_trajectory(func, start, T, n, { escape = 1e6, max_step = opts.max_step or 0.25 })
      local pts, length = {}, 0
      for k = 1, #path, 3 do
        local p = vec(path[k], path[k + 1], path[k + 2])
        if #pts > 0 then
          local d = p - pts[#pts]
          length = length + sqrt(d[1] * d[1] + d[2] * d[2] + d[3] * d[3])
        end
        pts[#pts + 1] = p
      end
      if length >= (opts.min_length or 0.2) then
        local v = func(start)
        local mag = sqrt((v[1] or 0) ^ 2 + (v[2] or 0) ^ 2 + (v[3] or 0) ^ 2)
        local line = M.VMobject(pts, { color = M.color_by_magnitude(mag, lo, hi, colors),
          stroke_width = opts.stroke_width or 1 })
        line.line_points = pts
        group:add(line)
      end
    end
  end
  return group
end

--- The lines flashing along themselves forever from scene time `t0`
--- (manim's AnimatedStreamLines with ShowPassingFlashWithThinningStrokeWidth):
--- each line shows a stretch `time_width` (0.3) of itself moving from start
--- to end over `run_time` (3) seconds, thinning towards its tail, at its
--- own phase. Returns a redrawn mobject.
function M.AnimatedStreamLines(lines, t0, opts)
  opts = opts or {}
  local run_time, width = opts.run_time or 3, opts.time_width or 0.3
  local stroke = opts.stroke_width or 2
  local n_segments = opts.n_segments or 3
  local list = lines.submobjects
  return M.always_redraw(function()
    local t = I.drawing and I.drawing.time or t0
    local g = M.VGroup()
    for i, line in ipairs(list) do
      local pts = line.line_points
      local np = #pts
      local phase = ((i * 0.618034) % 1)
      local a = ((t - t0) / run_time + phase) % 1 * (1 + width)
      local head, tail = min(1, a), max(0, a - width)
      if head > tail then
        local color = line.stroke_color
        -- Thinning: n_segments pieces, wider towards the head.
        for s = 1, n_segments do
          local s0 = tail + (head - tail) * (s - 1) / n_segments
          local s1 = tail + (head - tail) * s / n_segments
          local k0, k1 = floor(s0 * (np - 1)) + 1, floor(s1 * (np - 1)) + 1
          if k1 > k0 then
            local seg = {}
            for k = k0, k1 do seg[#seg + 1] = pts[k] end
            g:add(M.VMobject(seg, { color = color, stroke_width = stroke * s / n_segments }))
          end
        end
      end
    end
    return g
  end)
end
