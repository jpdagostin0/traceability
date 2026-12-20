-- ShowDelTermsAsTinyNudges (_2019/diffyq/part2/heat_equation.py): on the
-- surface, a small step in t (then in x) and the change in T it causes,
-- labelled with partial symbols, shrink towards zero beside the tangent line.
--
-- Adapted from 3Blue1Brown's "But what is a partial differential
-- equation? | DE2" (github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local T = require 'parts.contrast'

local DEG = C.DEG

--- get_line_group: the nudge, the change of T and the secant (stretched to
--- `length`) from f(s) to f(s + ds); `corner` picks the nudge's axis.
local function line_group(f, s_tracker, ds_tracker, corner, length)
  return m.always_redraw(function()
    local s, ds = s_tracker:get_value(), ds_tracker:get_value()
    local p0, p2 = f(s), f(s + ds)
    local p1 = m.vec(p0[1], p0[2], p0[3])
    p1[corner] = p2[corner]
    local d = m.normalize(p2 - p0) * (length / 2)
    local mid = (p0 + p2) / 2
    return m.VGroup(m.Line(p0, p1, { color = m.WHITE, stroke_width = 3 }), m.Line(p1, p2, { color = m.RED, stroke_width = 3 }),
      m.Line(mid - d, mid + d, { color = m.WHITE, stroke_width = 2 }))
  end)
end

local function nudge(scene, st, f, start, ds0, corner, var, color, label_offsets)
  local s_tracker, ds_tracker = m.ValueTracker(start), m.ValueTracker(ds0)
  local group = line_group(f, s_tracker, ds_tracker, corner, 4)
  local p0, p2 = f(start), f(start + ds0)
  local p1 = m.vec(p0[1], p0[2], p0[3])
  p1[corner] = p2[corner]
  local del_var = m.Tex('\\partial ' .. var, { color = color, font_size = 40 }):move_to((p0 + p1) / 2 + label_offsets[1])
  local del_T = m.Tex('\\partial T', { font_size = 40 }):move_to((p1 + p2) / 2 + label_offsets[2])
  local nudge_line = m.Line(p0, p1, { color = m.WHITE, stroke_width = 3 })
  local change_line = m.Line(p1, p2, { color = m.RED, stroke_width = 3 })
  scene:play(m.FadeIn(del_var), m.Create(nudge_line))
  scene:play(m.FadeIn(del_T), m.Create(change_line))
  local tangent = m.Line((p0 + p2) / 2 - m.normalize(p2 - p0) * 2, (p0 + p2) / 2 + m.normalize(p2 - p0) * 2,
    { stroke_width = 2 })
  scene:play(m.Create(tangent))
  scene:play(m.Indicate(del_T))
  scene:play(m.Indicate(del_var))
  scene:remove(nudge_line, change_line, tangent)
  scene:add(group)
  scene:play(m.ChangeValue(ds_tracker, 0.01, { run_time = 5 }),
    m.FadeOut(m.VGroup(del_var, del_T), { run_time = 2 }))
  scene:play(m.FadeOut(group))
end

return function(scene)
  C.start(scene, 'Partial symbols as tiny nudges', 382, true)
  scene:force_skipping()
  local st = T.catchup_contrast(scene, true)
  T.emphasize_dimensions_of_input_space(st)
  T.reset_time_to_zero(st)
  T.show_changes_with_x(st)
  T.show_changes_with_t(st, 0)
  scene:revert_to_original_skipping_status()
  scene:stop_ambient_camera_rotation()
  local h = st.h

  -- show_del_t: along the temperature of the point x = 0.75 through time.
  local x0 = 0.75
  scene:move_camera({ phi = 80 * DEG, theta = -10 * DEG, zoom = 0.55, focus = st.focus + m.LEFT * 2, run_time = 2 })
  nudge(scene, st, function(t) return h:P(x0, h:T(x0, t), t) end, 1, 1, 2, 't', m.YELLOW,
    { m.IN * 0.35, m.RIGHT * 0.1 + m.UP * 0.4 })

  -- show_del_x: along the graph at time 0.
  scene:move_camera({ phi = 80 * DEG, theta = -90 * DEG, zoom = 0.7, focus = st.focus, run_time = 2 })
  nudge(scene, st, function(x) return h:P(x, h:T(x, 0), 0) end, 3, 0.5, 1, 'x', m.GREEN,
    { m.IN * 0.35, m.RIGHT * 0.45 })
end
