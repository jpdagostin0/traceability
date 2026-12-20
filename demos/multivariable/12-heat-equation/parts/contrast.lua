-- ContrastXChangesToTChanges (_2019/diffyq/part2/heat_equation.py): the
-- input space is two-dimensional; a tangent line slides along the graph at
-- time 0 (a nudge dx changes T by dT), then along the curve of one point's
-- temperature through time, before the camera drifts around the surface.
--
-- Adapted from 3Blue1Brown's "But what is a partial differential
-- equation? | DE2" (github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local T = require 'parts.talk_through'

local DEG = C.DEG

--- get_tangent_line: a line of `length` centred on f(alpha), along f.
local function tangent(f, alpha, length, color)
  local a1, a2 = alpha, alpha + 0.001
  if alpha > 0.999 then a1, a2 = alpha - 0.001, alpha end
  local p1, p2 = f(a1), f(a2)
  local d = m.normalize(p2 - p1) * (length / 2)
  return m.Line(p1 - d, p1 + d, { color = color or m.WHITE, stroke_width = 3 })
end
T.tangent = tangent

function T.catchup_contrast(scene, nested)
  if not nested then scene:force_skipping() end
  local st = T.setup(scene)
  st.rod_word = m.VGroup()
  T.show_x_axis(st)
  T.show_surface(st)
  if not nested then scene:revert_to_original_skipping_status() end
  return st
end

function T.emphasize_dimensions_of_input_space(st)
  local h, scene = st.h, st.scene
  local words = m.TexText('2d input\\\\space', { font_size = 96 })
  words:move_to(h:P(5, 0, 5) + m.OUT * 0.1)
  local xe, te = m.ValueTracker(0), m.ValueTracker(0.01)
  local copy = m.always_redraw(function()
    return m.Surface(function(x, t) local p = h:P(x, 0, t) return { p[1], p[2], p[3] + 0.06 } end,
      { u_range = { 0, math.max(0.001, xe:get_value()) }, v_range = { 0, te:get_value() }, resolution = { 1, 1 },
        color = m.BLUE_E, opacity = 0.9 })
  end)
  scene:move_camera({ phi = 60 * DEG, theta = -90 * DEG, run_time = 1, added_anims = { m.Write(words) } })
  scene:add(copy)
  scene:play(m.ChangeValue(xe, 10))
  scene:play(m.ChangeValue(te, 10))
  scene:wait(2)
  scene:play(m.FadeOut(copy))
  st.input_plane_words = words
end

function T.reset_time_to_zero(st)
  st.scene:play(m.ChangeValue(st.place, 0))
end

function T.show_changes_with_x(st)
  local h, scene = st.h, st.scene
  local function f(s) local x = 10 * s return h:P(x, h:T(x, 0), 0) end
  local alpha = m.ValueTracker(0)
  local line = m.always_redraw(function() return tangent(f, alpha:get_value(), 2) end)
  scene:stop_ambient_camera_rotation()
  scene:move_camera({ phi = 80 * DEG, theta = -90 * DEG, run_time = 1,
    added_anims = { m.Create(line), m.FadeOut(st.input_plane_words) } })
  scene:play(m.ChangeValue(alpha, 0.425, { run_time = 5, rate_func = m.smooth }))

  local center = f(0.425)
  local dir = m.normalize(f(0.426) - center)
  local p0, p2 = center - dir * 0.4, center + dir * 0.4
  local p1 = m.vec(p2[1], p0[2], p0[3])
  local dx_line, dT_line = m.DashedLine(p0, p1, { stroke_width = 3 }), m.DashedLine(p1, p2, { stroke_width = 3 })
  local dx = m.Tex('dx', { font_size = 32 }):move_to((p0 + p1) / 2 + m.IN * 0.3)
  local dT = m.Tex('dT', { font_size = 32 }):move_to((p1 + p2) / 2 + m.RIGHT * 0.35)
  scene:play(m.Create(dx_line), m.FadeIn(dx, { shift = m.RIGHT * 0.3 }))
  scene:wait()
  scene:play(m.Create(dT_line), m.FadeIn(dT, { shift = m.OUT * 0.3 }))
  scene:wait()
  scene:play(m.FadeOut(m.VGroup(line, dx_line, dT_line, dx, dT)))
end

function T.show_changes_with_t(st, wait)
  local h, scene = st.h, st.scene
  local x0 = 0.75
  local function f(s) local t = 10 * s return h:P(x0, h:T(x0, t), t) end
  local pts = {}
  for k = 0, 40 do pts[#pts + 1] = f(k / 40) end
  local t_graph = m.VMobject(pts, { color = h:y_to_color(h:T(x0, 0)), stroke_width = 4 })
  local alpha = m.ValueTracker(0)
  local line = m.always_redraw(function() return tangent(f, alpha:get_value(), 2) end)
  local plane = m.Surface(function(t, z) local p = h:P(x0, z, t) return { p[1], p[2], p[3] } end,
    { u_range = { -1, 10 }, v_range = { -10, 100 }, resolution = { 1, 1 }, color = m.WHITE, opacity = 0.1 })
  scene:move_camera({ theta = -20 * DEG, zoom = 0.55, focus = st.focus + m.LEFT * 2, run_time = 1 })
  scene:play(m.Create(t_graph, { run_time = 1 }), m.FadeIn(plane, { run_time = 2 }), m.FadeIn(line),
    m.ChangeValue(alpha, 1, { run_time = 8 }))
  scene:begin_ambient_camera_rotation(-0.02)
  scene:play(m.FadeOut(line), m.FadeOut(plane))
  scene:wait(wait or 30)
  st.t_graph = t_graph
end

return T
