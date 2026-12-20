-- ShowProjection: the sphere covered in little rectangles, each pushed
-- straight out onto the cylinder; one rectangle up close, its width
-- stretched and its height squished. The video cuts to
-- SlantedShadowSquishing (a tilting square and its shadow) in the middle.
--
-- Adapted from 3Blue1Brown's "But why is a sphere's surface area four times
-- its shadow?" (_2018/sphere_area.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local DEG = m.DEGREES
local P = {}

--- setup_shapes (SphereCylinderScene's ghosts, axes and turning camera).
function P.setup_shapes(scene, opts)
  opts = opts or {}
  local st = { radius = opts.radius or C.R }
  st.sphere = C.get_sphere({ radius = st.radius })
  st.cylinder = C.get_cylinder({ radius = st.radius })
  st.ghost_sphere = C.get_ghost_surface(st.sphere)
  st.ghost_sphere:scale(0.99)
  st.ghost_cylinder = C.get_ghost_surface(st.cylinder)
  st.ghost_cylinder:set_stroke(nil, 0)
  st.axes = C.get_axes()
  scene:add(st.axes)
  scene:set_camera_orientation({ phi = C.DEFAULT_CAMERA.phi, theta = C.DEFAULT_CAMERA.theta, zoom = 1, focus = m.ORIGIN })
  scene:begin_ambient_camera_rotation()
  return st
end

function P.get_projection_lines(st, piece)
  local result = m.VGroup()
  for _, corner in ipairs(piece:get_anchors()) do
    local start = m.vec(0, 0, corner[3])
    local r = math.sqrt(corner[1] ^ 2 + corner[2] ^ 2)
    local k = (st.radius + 0.03) / r
    local finish = m.vec(corner[1] * k, corner[2] * k, corner[3])
    result:add(m.VGroup(
      m.Line(start, corner, { color = m.YELLOW, stroke_width = 0.5 }),
      m.Line(corner, finish, { color = m.YELLOW, stroke_width = 0.5 })
    ))
  end
  return result
end

--- The piece whose resting centre lies farthest along `vect`, its
--- projection lines and its projection onto the cylinder.
function P.get_example_group(st, vect)
  local best, best_dot
  for _, piece in ipairs(st.pieces.submobjects) do
    local c = (piece.saved_state or piece):get_center()
    local d = c[1] * vect[1] + c[2] * vect[2] + c[3] * vect[3]
    if not best_dot or d > best_dot then best, best_dot = piece, d end
  end
  local rect = (best.saved_state or best):copy()
  local rect_proj_lines = P.get_projection_lines(st, rect)
  rect:set_fill(m.YELLOW, 1)
  local original_rect = rect:copy()
  C.project_mobject(rect, st.radius)
  local c = rect:get_center()
  rect:shift(0.001 * m.vec(c[1], c[2], 0))
  return m.VGroup(original_rect, rect_proj_lines, rect)
end

local function dist(a, b) return math.sqrt((a[1] - b[1]) ^ 2 + (a[2] - b[2]) ^ 2 + (a[3] - b[3]) ^ 2) end

function P.get_equation(rect)
  local a = rect:get_anchors()
  local length, height = dist(a[2], a[1]), dist(a[3], a[2])
  local lhs = m.Rectangle({ width = length, height = height })
  local rhs = m.Rectangle({ width = height, height = length })
  local eq_rects = m.VGroup(lhs, rhs)
  eq_rects:set_stroke(nil, 0)
  eq_rects:set_fill(m.YELLOW, 1)
  lhs:scale(2)
  rhs:scale(2)
  local equals = m.Tex('=')
  local equation = m.VGroup(lhs, equals, rhs)
  equation:arrange(m.RIGHT)
  equation:to_corner(m.UR)
  local w_brace = m.Brace(lhs, m.DOWN, { buff = m.SMALL_BUFF })
  local h_brace = m.Brace(lhs, m.LEFT, { buff = m.SMALL_BUFF })
  local width_label = m.TexText('Width'):scale(0.75)
  local height_label = m.TexText('Height'):scale(0.75)
  width_label:next_to(w_brace, m.DOWN, m.SMALL_BUFF)
  height_label:next_to(h_brace, m.LEFT, m.SMALL_BUFF)
  equation.braces = m.VGroup(w_brace, h_brace)
  equation.labels = m.VGroup(width_label, height_label)
  equation.lhs, equation.equals, equation.rhs = lhs, equals, rhs
  equation:add(equation.braces, equation.labels)
  equation:fix_in_frame()
  return equation
end

--- Where the camera shows world point `p` now, in frame coordinates (the
--- 2018 camera's rotations, without perspective).
function P.screen_point(scene, p)
  local cam = scene:camera_at(scene.time)
  local f = cam.focus
  local x, y, z = p[1] - f[1], p[2] - f[2], p[3] - f[3]
  local a = -cam.theta - math.pi / 2
  x, y = x * math.cos(a) - y * math.sin(a), x * math.sin(a) + y * math.cos(a)
  local b = -cam.phi
  y, z = y * math.cos(b) - z * math.sin(b), y * math.sin(b) + z * math.cos(b)
  local zoom = scene.frame_height / cam.height
  return m.vec(x * zoom, y * zoom, 0)
end

function P.move_fixed_in_frame_mob_to_unfixed_mob(scene, m1, m2)
  m1:move_to(P.screen_point(scene, m2:get_center()))
  m1:scale(0.1)
  m1:shift(m.SMALL_BUFF * m.UR)
  return m1
end

function P.show_many_tiny_rectangles(scene, st)
  local pieces = st.sphere:copy()
  C.shuffle(pieces.submobjects, C.random(7))
  for _, piece in ipairs(pieces.submobjects) do piece:save_state() end
  pieces:space_out_submobjects(2)
  pieces:fade(1)
  scene:add(st.ghost_sphere)
  scene:play(m.LaggedStartMap(m.Restore, pieces, { run_time = 3 }))
  scene:wait()
  st.pieces = pieces
end

function P.project_all_rectangles(scene, st)
  local pieces = st.pieces
  for _, piece in ipairs(pieces.submobjects) do
    piece:save_state()
    piece:generate_target()
    C.project_mobject(piece.target, st.radius)
    piece.target:set_fill(nil, 0.5)
  end
  st.example_group = P.get_example_group(st, { 1, -1, 2 })
  local proj_lines = st.example_group[2]
  local anims = {}
  for _, l in ipairs(proj_lines.submobjects) do anims[#anims + 1] = m.Create(l) end
  scene:play(unpack(anims))
  scene:play(m.LaggedStartMap(m.MoveToTarget, st.pieces, { run_time = 3 }))
  scene:wait()
end

function P.focus_on_one(scene, st)
  local original_rect, rect = st.example_group[1], st.example_group[3]
  local equation = P.get_equation(rect)
  local lhs, equals, rhs = equation.lhs, equation.equals, equation.rhs
  lhs:save_state()
  rhs:save_state()
  scene:play(m.FadeIn(st.ghost_cylinder), m.FadeOut(st.pieces), m.FadeIn(original_rect))
  scene:play(m.TransformFromCopy(original_rect, rect))
  scene:wait()
  P.move_fixed_in_frame_mob_to_unfixed_mob(scene, lhs, original_rect)
  P.move_fixed_in_frame_mob_to_unfixed_mob(scene, rhs, rect)
  scene:add_fixed_in_frame_mobjects(lhs, rhs)
  equals:set_opacity(0)
  scene:add_fixed_in_frame_mobjects(equals)
  equals:set_opacity(1)
  scene:play(m.Restore(lhs), m.Restore(rhs), m.FadeInFromDown(equals))
  scene:wait(5)
  st.equation = equation
end

function P.label_sides(scene, st)
  local sphere, equation = st.sphere, st.equation
  local w_brace, h_brace = equation.braces[1], equation.braces[2]
  local width_label, height_label = equation.labels[1], equation.labels[2]
  local us, vs = sphere:get_u_values_and_v_values()
  local r = st.radius
  local function curve(f, n)
    local pts = {}
    for i = 0, n do pts[#pts + 1] = f(i / n) end
    local c = m.VMobject(pts, { stroke_width = 2 })
    c.dash_length = 0.08
    return c
  end
  local lat_lines, lon_lines = m.VGroup(), m.VGroup()
  for _, u in ipairs(us) do
    lat_lines:add(curve(function(t)
      local v = 2 * math.pi * t
      return { r * math.cos(v) * math.sin(u), r * math.sin(v) * math.sin(u), r * math.cos(u) }
    end, 48))
  end
  for _, v in ipairs(vs) do
    lon_lines:add(curve(function(t)
      local u = math.pi * t
      return { r * math.cos(v) * math.sin(u), r * math.sin(v) * math.sin(u), r * math.cos(u) }
    end, 24))
  end
  lat_lines:set_color(m.RED)
  lon_lines:set_color(m.PINK)

  local anims = {}
  for _, l in ipairs(lat_lines.submobjects) do anims[#anims + 1] = C.show_creation_then_destruction(l) end
  anims[#anims + 1] = { run_time = 2 }
  scene:play(unpack(anims))
  scene:add_fixed_in_frame_mobjects(w_brace, width_label)
  scene:play(m.GrowFromCenter(w_brace), m.Write(width_label))
  scene:wait()
  anims = {}
  for _, l in ipairs(lon_lines.submobjects) do anims[#anims + 1] = C.show_creation_then_destruction(l) end
  anims[#anims + 1] = { run_time = 2 }
  scene:play(unpack(anims))
  scene:add_fixed_in_frame_mobjects(h_brace, height_label)
  scene:play(m.GrowFromCenter(h_brace), m.Write(height_label))
  scene:wait(2)
end

function P.show_length_stretch_of_rect(scene, example_group)
  local s_rect, proj_lines, c_rect = example_group[1], example_group[2], example_group[3]
  local rects = m.VGroup(s_rect, c_rect)
  local a, b = s_rect:get_anchors(), c_rect:get_anchors()
  local line1 = m.Line(a[2], a[3]):set_stroke(m.YELLOW, 5)
  local line2 = m.Line(b[2], b[3]):set_stroke(m.YELLOW, 5)
  local proj_lines_to_fade = m.VGroup(proj_lines[1], proj_lines[4])
  scene:play(m.FadeIn(line1), m.FadeOut(rects), m.FadeOut(proj_lines_to_fade))
  local shown
  for _ = 1, 3 do
    local target = line2:copy()
    if shown then
      scene:play(m.TransformFromCopy(line1, target), m.FadeOut(shown))
    else
      scene:play(m.TransformFromCopy(line1, target))
    end
    shown = target
  end
  scene:play(m.FadeOut(m.VGroup(line1, shown)), m.FadeIn(rects), m.FadeIn(proj_lines_to_fade))
  scene:add(example_group)
end

function P.show_length_scaled_up(scene, st)
  local example_group, equation = st.example_group, st.equation
  equation:save_state()
  local new_example_groups = {}
  for _, z in ipairs({ 6, 0.25 }) do new_example_groups[#new_example_groups + 1] = P.get_example_group(st, { 1, -1, z }) end
  local lines = example_group[2]
  scene:stop_ambient_camera_rotation()
  scene:move_camera({ phi = 65 * DEG, theta = -80 * DEG, added_anims = {
    st.ghost_sphere:animate():set_stroke(nil, nil, 0.1),
    lines:animate():set_stroke(nil, 3),
  } })
  for _, eg in ipairs(new_example_groups) do eg[2]:set_stroke(nil, 3) end
  P.show_length_stretch_of_rect(scene, example_group)
  local all = { example_group, new_example_groups[1], new_example_groups[2] }
  for i = 1, 2 do
    local eg1, eg2 = all[i], all[i + 1]
    if eg1 == new_example_groups[1] then
      scene:move_camera({ phi = 70 * DEG, theta = -110 * DEG })
    end
    scene:remove(eg1)
    scene:play(m.ReplacementTransform(eg1:copy(), eg2), m.Transform(equation, P.get_equation(eg2[3])))
    if eg1 == example_group then
      scene:move_camera({ phi = 0, theta = -90 * DEG })
    end
    P.show_length_stretch_of_rect(scene, eg2)
  end
  scene:play(m.ReplacementTransform(all[3], example_group), m.Restore(equation))
  st.new_example_groups = new_example_groups
end

--- SlantedShadowSquishing: a square tilting above the plane, its shadow
--- squished more or less depending on the tilt.
function P.slanted_shadow_squishing(scene)
  scene:set_camera_orientation({ phi = 70 * DEG, theta = -150 * DEG, zoom = 1, focus = m.vec(0, 0, 1) })
  scene:begin_ambient_camera_rotation(0.01)
  local square = m.Square()
  square:set_shade_in_3d(true)
  square:set_height(2)
  square:set_stroke(m.WHITE, 0.5)
  square:set_fill(m.BLUE_C, 1)
  square:shift(2.5 * m.OUT)
  local plane = m.Square({ side_length = 8 })
  plane:set_fill(m.GREY_E, 0.6)
  plane:set_stroke(m.GREY_B, 1)
  local shadow = m.always_redraw(function()
    local s = square:copy():apply_function(function(p) return m.vec(p[1], p[2], 0.01) end)
    s:set_fill(m.BLACK, 0.8)
    s:set_stroke(nil, 0)
    s:set_shade_in_3d(false)
    return s
  end)
  scene:add(plane, square, shadow)
  for _ = 1, 4 do
    scene:play(m.Rotate(square, 40 * DEG, { axis = m.RIGHT, run_time = 2 }))
  end
  scene:wait()
  scene:stop_ambient_camera_rotation()
end

function P.show_shadow(scene, example_group)
  for _ = 1, 3 do scene:play(m.TransformFromCopy(example_group[1], example_group[3]:copy())) end
end

function P.show_height_scaled_down(scene, st)
  local example_group, equation = st.example_group, st.equation
  local r1, lines, r2 = example_group[1], example_group[2], example_group[3]
  local to_fade = m.VGroup()
  for _, group in ipairs({ st.ghost_sphere, st.ghost_cylinder }) do
    for _, mob in ipairs(group.submobjects) do
      local c = mob:get_center()
      if c[1] + c[2] < 0 then to_fade:add(mob) end
    end
  end
  to_fade:save_state()
  local new_example_groups = {}
  for _, z in ipairs({ 6, 0.25 }) do
    local eg = P.get_example_group(st, { 1, -1, z })
    eg:set_stroke(nil, 1)
    m.VGroup(eg[1], eg[3]):set_stroke(m.YELLOW, 2)
    new_example_groups[#new_example_groups + 1] = eg
  end
  local all = { example_group, new_example_groups[1], new_example_groups[2] }

  scene:play(to_fade:animate():shift(m.IN):fade(1))
  scene:move_camera({ phi = 85 * DEG, theta = -135 * DEG, added_anims = {
    lines:animate():set_stroke(nil, 1),
    r1:animate():set_stroke(m.YELLOW, 2, 1),
    r2:animate():set_stroke(m.YELLOW, 2, 1),
  } })
  P.show_shadow(scene, example_group)
  for i = 1, 2 do
    local eg1, eg2 = all[i], all[i + 1]
    scene:remove(eg1)
    scene:play(m.ReplacementTransform(eg1:copy(), eg2), m.Transform(equation, P.get_equation(eg2[3])))
    P.show_shadow(scene, eg2)
  end
  scene:move_camera({ phi = 70 * DEG, theta = -115 * DEG, added_anims = {
    m.ReplacementTransform(all[3], example_group), m.Restore(equation),
  } })
  scene:begin_ambient_camera_rotation()
  scene:play(m.Restore(to_fade))
  scene:wait(5)
end

function P.run(scene)
  scene:section('Tiny rectangles projected', { source = 149 })
  scene:clear()
  local st = P.setup_shapes(scene)
  P.show_many_tiny_rectangles(scene, st)
  P.project_all_rectangles(scene, st)
  scene:wait(20)
  scene:section('One rectangle', { source = 178 })
  P.focus_on_one(scene, st)
  scene:section('Width and height', { source = 181 })
  P.label_sides(scene, st)
  scene:section('Width scaled up', { source = 192 })
  P.show_length_scaled_up(scene, st)
  scene:wait(10)
  scene:section('Shadows squish', { source = 225 })
  C.cutaway(scene, P.slanted_shadow_squishing)
  scene:section('Height scaled down', { source = 234 })
  P.show_height_scaled_down(scene, st)
  scene:wait(20)
  scene:stop_ambient_camera_rotation()
end

return P
