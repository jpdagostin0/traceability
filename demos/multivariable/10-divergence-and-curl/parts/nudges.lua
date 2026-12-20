-- DivergenceTinyNudgesView, the class the video cuts into three parts
-- (34, 36, 38) around ShowDotProduct and ShowCrossProduct: the state and
-- steps they share. Text is scaled by the zoom (`SF`), as in the original's
-- zoomed camera frame.
--
-- Adapted from 3Blue1Brown's "Divergence and curl" (_2018/div_curl.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

local N = {}

N.SF = 0.25
N.POINT = m.vec(0, 0, 0)

function N.func(p)
  local x, y = p[1], p[2]
  local u, v = math.sin(x + 0.1), math.cos(2 * y)
  local k = 1 / (math.sqrt(math.sqrt(u * u + v * v)) + 1)
  return m.vec(u * k, v * k, 0)
end

--- The vector of the field at `p` at its true length (vector_config with a
--- 0.1 tip, after zoom_in).
function N.true_vector(p, color)
  local v = N.func(p)
  return m.Arrow(p, p + v, { buff = 0, color = color or m.color_by_magnitude(math.sqrt(v[1] ^ 2 + v[2] ^ 2), 0, 2),
    stroke_width = 3, tip_length = 0.1, max_tip_length_to_length_ratio = 0.35 })
end

--- The camera of the zoomed view.
function N.zoomed_camera(scene)
  scene:set_camera_orientation({ zoom = 1 / N.SF, focus = N.POINT })
end

--- get_operator_text: "div F(x0, y0) corresponds to average of".
function N.operator_text(operator)
  local text = m.TexText(operator .. '\\,', '$\\textbf{F}(x_0, y_0)\\,$', ' corresponds to average of')
  text[1]:set_color(m.YELLOW)
  text:scale(N.SF)
  text:add_background_rectangle()
  return text
end

--- The steps around the point (step vectors 0.5 long at 12 angles) and
--- what they cause: difference vectors from each step's end.
function N.step(angle)
  return m.vec(0.5 * math.cos(angle), 0.5 * math.sin(angle), 0)
end

function N.step_arrow(angle, opacity)
  local s = N.step(angle)
  return m.Arrow(N.POINT, N.POINT + s, { buff = 0, color = m.TEAL, stroke_width = 3, tip_length = 0.1,
    max_tip_length_to_length_ratio = 0.35, opacity = opacity })
end

function N.diff_arrow(angle, diff)
  local s = N.step(angle)
  local d = diff or (N.func(N.POINT + s) - N.func(N.POINT))
  local a = N.POINT + s
  return m.Arrow(a, a + d, { buff = 0, color = m.RED, stroke_width = 3, tip_length = 0.1,
    max_tip_length_to_length_ratio = 0.35 })
end

--- show_stream_lines: flashes along the flow of `func` near the point.
function N.show_stream_lines(scene, func)
  local p = N.POINT
  local lines = m.StreamLines(func, {
    start_points_generator_config = { x_min = p[1] - 2, x_max = p[1] + 2, y_min = p[2] - 1, y_max = p[2] + 1,
      delta_x = 0.1, delta_y = 0.1, noise_factor = 0.05 },
    virtual_time = 1, min_magnitude = 0, max_magnitude = 1,
  })
  -- A seeded shuffle, as the original's random.shuffle.
  local list, s = lines.submobjects, 5
  for i = #list, 2, -1 do
    s = (s * 16807) % 2147483647
    local j = s % i + 1
    list[i], list[j] = list[j], list[i]
  end
  scene:play(m.ShowPassingFlash(lines, { run_time = 4, lag_ratio = 0.002, time_width = 0.3 }))
end

--- Moves each difference vector to `target(angle)` (a vector from the
--- step's end) together.
function N.move_diffs(scene, state, target, run_time, extra)
  local anims = {}
  for k, diff in ipairs(state.all_diff_vectors.submobjects) do
    local angle = state.angles[k]
    diff.target = N.diff_arrow(angle, target(angle))
    anims[#anims + 1] = m.MoveToTarget(diff)
  end
  anims[#anims + 1] = { lag_ratio = 0.05, run_time = run_time }
  local group = m.LaggedStart(unpack(anims))
  if extra then scene:play(extra, group) else scene:play(group) end
end

return N
