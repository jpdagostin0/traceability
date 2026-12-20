-- TalkThrough1DHeatGraph (_2019/diffyq/part2/heat_equation.py) as steps that
-- the later scenes replay (ContrastXChangesToTChanges and
-- ShowDelTermsAsTinyNudges start with catchup_with_last_scene): the
-- temperature graph over a rod, the x axis, T(x) at a point, T(x, t) as time
-- passes, then the camera turns and time gets its own axis, with the
-- temperature as a surface over the (x, t) plane.
--
-- Adapted from 3Blue1Brown's "But what is a partial differential
-- equation? | DE2" (github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
--
-- manim draws all of it flat and then turns everything onto the 3D axes
-- under a camera that hides the turn; here it is built in place (x across,
-- temperature up, time going back) and seen from the front first.
local m = require 'manim'
local C = require 'parts.common'
local H = require 'parts.heat'

local T = {}
local DEG = C.DEG

T.FRONT = { phi = 90 * DEG, theta = -90 * DEG, zoom = 1, focus = m.ORIGIN }

function T.setup(scene)
  local h = H.new({
    kind = 'sines', alpha = 0.1, three_d = true, decay = 'formula',
    freq_amplitude_pairs = { { 1, 0.5 }, { 2, 1 }, { 3, 0.5 }, { 4, 0.3 }, { 5, 0.3 }, { 7, 0.2 } },
  })
  local st = { h = h, scene = scene }
  H.orient(h.axes_group)
  st.rod_opacity = m.ValueTracker(1)
  st.graph = h:live_graph()
  st.rod = m.always_redraw(function()
    return h:rod(0, 10, h.time:get_value(), { opacity = st.rod_opacity:get_value() })
  end)
  scene:stop_ambient_camera_rotation()
  scene:set_camera_orientation(T.FRONT)
  scene:add(h.axes_group, st.graph, st.rod)
  return st
end

function T.emphasize_graph(st)
  local h, scene = st.h, st.scene
  local anims = {}
  for i = 0, 19 do
    local x = 10 * i / 19
    local q = m.Tex('?'):move_to(h:P(x, h:T(x, 0), 0) + m.OUT * 0.25)
    anims[#anims + 1] = m.Succession(m.GrowFromCenter(q), m.FadeOut(q, { shift = m.IN * 0.5 }))
  end
  anims[#anims + 1] = { lag_ratio = 0.05 }
  scene:play(m.LaggedStart(unpack(anims)))
  scene:wait()
end

function T.emphasize_rod(st)
  local h, scene = st.h, st.scene
  local word = m.TexText('Rod', { font_size = 96 })
  word:move_to(h:P(5, 0, 0) + m.OUT * 0.7)
  local alt = h:rod(0, 10, 0)
  scene:play(m.Indicate(alt, { run_time = 2 }), m.Write(word))
  scene:remove(alt)
  scene:wait()
  st.rod_word = word
end

function T.show_x_axis(st)
  local h, scene = st.h, st.scene
  local numbers = m.VGroup()
  for k = 1, 10 do numbers:add(m.Tex(tostring(k), { font_size = 30 }):move_to(h:P(k, 0, 0) + m.IN * 0.4)) end
  local x_label = m.Tex('x'):move_to(h:P(11, 0, 0) + m.OUT * 0.35)
  scene:play(m.ChangeValue(st.rod_opacity, 0.5), m.FadeIn(x_label, { shift = m.UL * 0.3 }),
    m.LaggedStartMap(m.FadeInFromDown, numbers))

  local x_tracker = m.ValueTracker(math.pi)
  local function xp() return h:P(x_tracker:get_value(), 0, 0) end
  local triangle = m.always_redraw(function()
    local p = xp() + m.OUT * 0.15
    return m.Polygon(p, p + m.vec(-0.1, 0, 0.18), p + m.vec(0.1, 0, 0.18),
      { color = m.GREY_B, fill_color = m.GREY_B, fill_opacity = 1, stroke_width = 0 })
  end)
  local x_label_value = m.always_redraw(function()
    return m.Tex(string.format('x = %.3f', x_tracker:get_value()), { font_size = 38 })
      :move_to(xp() + m.OUT * 0.65 + m.RIGHT * 0.5)
  end)
  local rod_piece = m.always_redraw(function()
    local x = x_tracker:get_value()
    return h:rod(x - 0.05, x + 0.05, 0, { resolution = 1, height = 0.24 })
  end)
  scene:play(m.FadeIn(triangle, { shift = m.IN * 0.3 }), m.FadeIn(x_label_value), m.FadeIn(rod_piece),
    m.FadeOut(st.rod_word))
  for _, value in ipairs({ math.exp(2), (math.sqrt(5) + 1) / 2 }) do
    scene:play(m.ChangeValue(x_tracker, value, { run_time = 2 }))
    scene:wait()
  end

  -- Show graph
  local function gp() local x = x_tracker:get_value() return h:P(x, h:T(x, h.time:get_value()), 0) end
  local v_line = m.always_redraw(function()
    local x = x_tracker:get_value()
    return m.DashedLine(xp(), gp(), { color = h:y_to_color(h:T(x, h.time:get_value())), stroke_width = 3 })
  end)
  local graph_dot = m.always_redraw(function()
    local x = x_tracker:get_value()
    return m.Dot(gp(), { color = h:y_to_color(h:T(x, h.time:get_value())), radius = 0.08 })
  end)
  st.t_args = m.ValueTracker(0)
  local t_label = m.always_redraw(function()
    local tex = st.t_args:get_value() < 0.5 and 'T(x)'
      or 'T(x, {\\textcolor{' .. C.hex(m.YELLOW) .. '}{t}})'
    return m.Tex(tex, { font_size = 40 }):move_to(gp() + m.vec(0.55, 0, 0.35))
  end)
  scene:play(m.FadeIn(t_label), m.Create(v_line), m.GrowFromCenter(graph_dot))
  scene:wait()
  scene:play(m.ChangeValue(x_tracker, 2 * math.pi, { run_time = 5 }))

  st.x_tracker = x_tracker
  st.x_numbers, st.x_axis_label = numbers, x_label
  st.graph_label_group = m.VGroup(v_line, rod_piece, triangle, x_label_value, graph_dot, t_label)
end

function T.show_changes_over_time(st)
  local h, scene = st.h, st.scene
  h:setup_clock(true, true)
  local time = 5
  scene:play(m.FadeIn(h.clock), m.FadeIn(h.time_label))
  h:run_clock(scene, time, { m.ChangeValue(st.t_args, 1, { run_time = time, rate_func = m.squish_rate_func(m.smooth, 0.5, 0.7) }) })
  scene:play(m.FadeOut(h.clock), m.FadeOut(h.time_label), m.ChangeValue(h.time, 0, { run_time = 1 }))
end

--- show_surface: the time axis, the input plane, slices of the graph at
--- every half second and the surface they lie on; the camera turns.
function T.show_surface(st)
  local h, scene = st.h, st.scene
  local t_max = 10
  local t_axis = m.VGroup(m.Line(h:P(0, 0, 0), h:P(0, 0, t_max + 0.5), { color = m.WHITE, stroke_width = 2 }))
  local t_numbers = m.VGroup()
  for k = 1, t_max do
    t_axis:add(m.Line(h:P(0, -1.5, k), h:P(0, 1.5, k), { stroke_width = 2 }))
    t_numbers:add(m.Tex(tostring(k), { font_size = 30 }):move_to(h:P(0, 6, k)))
  end
  local time_label = m.TexText('Time', { font_size = 54 }):move_to(h:P(0, 14, t_max + 0.8))
  t_axis:add(t_numbers, time_label)
  st.t_axis, st.t_numbers, st.time_label = t_axis, t_numbers, time_label

  local slices = m.VGroup()
  for k = 0, 2 * t_max do
    slices:add(h:graph(k / 2, { place_t = k / 2, stroke_width = 1, samples = 60 }))
  end
  local input_plane = m.Surface(function(x, t) local p = h:P(x, 0, t) return { p[1], p[2], p[3] } end,
    { u_range = { 0, 10 }, v_range = { 0, t_max }, resolution = { 20, 20 }, color = m.BLUE_B, opacity = 0.5 })
  local plane_mesh = m.SurfaceMesh(input_plane, { resolution = 21, stroke_color = m.WHITE, stroke_width = 0.5 })
  local surface = m.Surface(function(x, t) local p = h:P(x, h:T(x, t), t) return { p[1], p[2], p[3] } end,
    { u_range = { 0, 10 }, v_range = { 0, t_max }, resolution = { 40, 20 }, color = m.GREY_B, opacity = 0.1 })
  local surface_mesh = m.SurfaceMesh(surface, { resolution = 21, stroke_color = m.WHITE, stroke_width = 0.5,
    stroke_opacity = 0.5 })
  st.input_plane = m.VGroup(input_plane, plane_mesh)
  st.surface = m.VGroup(surface, surface_mesh)
  st.slices = slices

  local focus = h:P(5, 30, 4.5)
  st.focus = focus
  scene:move_camera({
    phi = 80 * DEG, theta = -85 * DEG, zoom = 0.7, focus = focus, run_time = 3,
    added_anims = { m.Write(st.input_plane), m.Write(t_axis), m.FadeOut(st.graph_label_group),
      m.ChangeValue(st.rod_opacity, 1) },
  })
  scene:begin_ambient_camera_rotation(0.02)
  local copies = {}
  for k = 1, slices:len() do copies[k] = m.TransformFromCopy(st.graph, slices[k]) end
  copies[#copies + 1] = { lag_ratio = 0.02 }
  scene:play(m.FadeIn(st.surface), m.LaggedStart(unpack(copies)))
  scene:wait(4)

  -- Show slices: the graph and the rod move back through time.
  st.place = m.ValueTracker(0)
  local moving = m.always_redraw(function()
    local t = st.place:get_value()
    local g = h:graph(t, { place_t = t })
    local plane = m.Surface(function(x, z) local p = h:P(x, z, t) return { p[1], p[2], p[3] } end,
      { u_range = { 0, 10 }, v_range = { 0, 100 }, resolution = { 1, 1 }, color = m.WHITE, opacity = 0.2 })
    return m.VGroup(plane, g, h:rod(0, 10, t, { place_t = t }))
  end)
  scene:remove(st.graph, st.rod)
  scene:add(moving)
  scene:play(m.ChangeValue(st.place, t_max, { run_time = 10, rate_func = m.linear }))
  scene:wait()
  st.moving = moving
end

return T
