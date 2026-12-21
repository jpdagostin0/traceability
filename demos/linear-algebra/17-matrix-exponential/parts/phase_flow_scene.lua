-- ExponentialPhaseFlow and ExponentialEvaluationWithTime: a plane with the
-- field v -> s M v (s the slow factor 0.25), stream lines flashing along
-- it, a unit square carried by the flow with its two basis vectors, and
-- e^{M t} evaluated at the current time in a corner.
--
-- Adapted from 3Blue1Brown's "How (and why) to raise e to the power of a
-- matrix | DE6" (_2021/matrix_exp.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local F = {}

--- Plays `run_time` seconds of the flow of `matrix` on `scene` (cleared
--- first). `opts.magnitude_range` ({ 0.5, 5 }) colours the field,
--- `opts.slow_factor` (0.25), `opts.time_offset` (0) starts the flow that
--- many seconds in. `opts.inset`: the video's preview layout (editing) — the
--- flow in a framed screen (`opts.x_range`/`opts.y_range` set the plane) on GREY_E with e^{Mt} above it; the camera is
--- left zoomed out (`F.reset_camera` undoes it).
function F.play(scene, matrix, run_time, opts)
  opts = opts or {}
  local slow = opts.slow_factor or 0.25
  local mr = opts.magnitude_range or { 0.5, 5 }
  scene:clear()
  local plane = m.NumberPlane({ x_range = opts.x_range or { -4, 4 }, y_range = opts.y_range or { -2, 2 },
    height = 8, width = 16 })
  plane:add_coordinate_labels()
  local unit = plane.x_axis:get_unit_size()
  local function func(p)
    local x, y = p[1] / unit, p[2] / unit
    return m.vec(slow * (matrix[1][1] * x + matrix[1][2] * y) * unit, slow * (matrix[2][1] * x + matrix[2][2] * y) * unit, 0)
  end
  local field = m.VectorField(func, { x_min = -8, x_max = 8, y_min = -4, y_max = 4, delta_x = 1, delta_y = 1,
    min_magnitude = slow * mr[1] * unit, max_magnitude = slow * mr[2] * unit, opacity = 0.75,
    vector_config = { stroke_width = 2 } })
  local lines = m.StreamLines(func, { x_range = { -8, 8, 1 }, y_range = { -4, 4, 1 }, step_multiple = 0.5,
    color_by_magnitude = false, stroke_color = m.GREY_A, stroke_width = 2, stroke_opacity = 0.75, arc_len = 5,
    n_samples_per_line = 10, seed = 3 })
  local t0 = scene.time - (opts.time_offset or 0)
  local animated = m.AnimatedStreamLines(lines, { time_width = 0.3, start_time = t0 })
  local function E()
    local s = slow * (m.frame_time(t0) - t0)
    return C.mat_exp({ { matrix[1][1] * s, matrix[1][2] * s }, { matrix[2][1] * s, matrix[2][2] * s } }, 40)
  end
  local box = m.always_redraw(function()
    local e = E()
    local corners = {}
    for _, c in ipairs({ { -1, -1 }, { 1, -1 }, { 1, 1 }, { -1, 1 } }) do
      corners[#corners + 1] = plane:c2p(e[1][1] * c[1] + e[1][2] * c[2], e[2][1] * c[1] + e[2][2] * c[2])
    end
    local sq = m.Polygon(corners[1], corners[2], corners[3], corners[4], { color = m.GREY_A, stroke_width = 1,
      fill_color = m.BLUE_E, fill_opacity = 0.8 })
    local o = plane:c2p(0, 0)
    return m.VGroup(sq, m.Arrow(o, plane:c2p(e[1][1], e[2][1]), { buff = 0, color = m.GREEN }),
      m.Arrow(o, plane:c2p(e[1][2], e[2][2]), { buff = 0, color = m.RED }))
  end)
  -- ExponentialEvaluationWithTime, in the corner.
  local exponential = C.get_matrix_exponential(matrix, { scalar_tex = false })
  exponential[2]:set_color(m.TEAL)
  local brackets = m.Matrix({ { '-0.00', '-0.00' }, { '-0.00', '-0.00' } }, { h_buff = 2.0 })
  local label = m.VGroup(exponential, m.Tex('\\cdot'), m.Tex('0.00'), m.Tex('='), brackets)
  label:arrange(m.RIGHT)
  label:set_height(1.1)
  label:to_corner(m.UL, 0.2)
  local backing = m.BackgroundRectangle(label, { buff = 0.15, fill_opacity = 0.85 })
  local hud
  if opts.inset then
    -- Measured on the video: a 16:9 screen 5.6 tall, centred 0.75 below the
    -- middle, the evaluation above it.
    local h, cy = 5.6, -0.75
    local w = h * 16 / 9
    local z = h / 8
    scene:set_camera_orientation({ phi = 0, theta = -90 * m.DEGREES, zoom = z, focus = { 0, -cy / z, 0 } })
    hud = m.VGroup()
    local big = 40
    local function grey(x0, y0, x1, y1)
      local r = m.Rectangle({ width = x1 - x0, height = y1 - y0, stroke_width = 0, fill_color = m.GREY_E, fill_opacity = 1 })
      r:move_to(m.vec((x0 + x1) / 2, (y0 + y1) / 2, 0))
      hud:add(r)
    end
    grey(-big, cy + h / 2, big, big)
    grey(-big, -big, big, cy - h / 2)
    grey(-big, cy - h / 2, -w / 2, cy + h / 2)
    grey(w / 2, cy - h / 2, big, cy + h / 2)
    local outline = m.Rectangle({ width = w, height = h, color = m.WHITE, stroke_width = 2 })
    outline:move_to(m.vec(0, cy, 0))
    hud:add(outline)
    exponential[2]:set_color(m.WHITE)
    label:set_width(8)
    label:move_to(m.vec(0, cy + h / 2 + 0.85, 0))
    hud:add(exponential, label[2], label[4], brackets:get_brackets())
    hud:fix_in_frame()
  end
  local values = m.always_redraw(function()
    local e = E()
    local g = m.VGroup()
    local t = slow * (m.frame_time(t0) - t0)
    g:add(m.DecimalNumber(t, { num_decimal_places = 2, color = m.YELLOW }):match_height(label[3]):move_to(label[3]))
    local flat = { e[1][1], e[1][2], e[2][1], e[2][2] }
    for i, v in ipairs(flat) do
      g:add(m.DecimalNumber(v, { num_decimal_places = 2 }):match_height(brackets:get_entries()[i]):move_to(brackets:get_entries()[i]))
    end
    if hud then g:fix_in_frame() end
    return g
  end)
  if hud then
    scene:add(plane, field, animated, box, hud, values)
  else
    scene:add(plane, field, animated, box, backing, exponential, label[2], label[4], brackets:get_brackets(), values)
  end
  scene:wait(run_time)
end

--- Back to the plain camera after an inset flow.
function F.reset_camera(scene)
  scene:set_camera_orientation({ phi = 0, theta = -90 * m.DEGREES, zoom = 1, focus = { 0, 0, 0 } })
end

return F
