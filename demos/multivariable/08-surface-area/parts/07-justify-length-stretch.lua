-- JustifyLengthStretch: half the sphere cut away, R and d named, and two
-- similar triangles giving the width's stretch factor R/d. The video
-- overlays ProTipNameThings and WidthScaleLabel and cuts to
-- TinierAndTinerRectangles in the middle.
--
-- Adapted from 3Blue1Brown's "But why is a sphere's surface area four times
-- its shadow?" (_2018/sphere_area.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local P = require 'parts.06-show-projection'

local DEG = m.DEGREES
local PI = math.pi
local R_COLOR, D_COLOR = m.RED, m.WHITE

local J = {}

function J.add_ghosts(scene, st)
  scene:add(st.ghost_sphere, st.ghost_cylinder)
end

function J.add_example_group(scene, st)
  st.pieces = st.sphere
  for _, piece in ipairs(st.pieces.submobjects) do piece:save_state() end
  st.example_group = P.get_example_group(st, { 1, 0.1, 1.5 })
  scene:add(st.example_group)
  scene:set_camera_orientation({ theta = -45 * DEG })
end

function J.cut_cross_section(scene, st)
  local to_fade = m.VGroup()
  for _, group in ipairs({ st.ghost_sphere, st.ghost_cylinder }) do
    for _, mob in ipairs(group.submobjects) do
      if mob:get_center()[2] < 0 then to_fade:add(mob) end
    end
  end
  st.lost_hemisphere = to_fade
  to_fade:save_state()
  local circle = m.Circle({ stroke_width = 2, stroke_color = m.PINK, radius = st.radius })
  circle:rotate(90 * DEG, { axis = m.RIGHT, about_point = m.ORIGIN })
  st.circle = circle
  st.example_group:set_stroke(m.YELLOW, 1)
  scene:stop_ambient_camera_rotation()
  local left = st.ghost_sphere:get_left()
  scene:play(
    m.UpdateFromAlphaFunc(to_fade, function(mob, a)
      mob:rotate(-PI * a, { axis = m.OUT, about_point = left })
      mob:fade(a)
    end, { run_time = 2 }),
    m.FadeIn(circle)
  )
end

function J.label_R(scene, st)
  local R_line = m.Line(m.ORIGIN, st.circle:get_right())
  R_line:set_color(R_COLOR)
  local R_label = m.Tex('R')
  R_label:next_to(R_line, m.IN)
  scene:play(m.Create(R_line), m.FadeIn(R_label, { shift = 0.5 * m.IN }))
  scene:wait()
  st.R_line, st.R_label = R_line, R_label
end

local function get_d_line(sphere_point)
  local d_line = m.Line(m.vec(0, 0, sphere_point[3]), sphere_point)
  d_line:set_color(D_COLOR)
  return d_line
end
J.get_d_line = get_d_line

function J.label_d(scene, st, iterations)
  local s_rect = st.example_group[1]
  local d_line = get_d_line(s_rect:get_corner(m.IN + m.RIGHT + m.DOWN))
  local alt_d_line = get_d_line(s_rect:get_corner(m.OUT + m.LEFT + m.DOWN))
  local d_label = m.Tex('d')
  d_label:next_to(d_line, m.IN)
  scene:play(m.Create(d_line), m.FadeIn(d_label, { shift = 0.5 * m.IN }))
  scene:wait()
  local lines = { d_line, alt_d_line }
  for x = 0, (iterations or 4) - 1 do
    local to_fade_out, to_fade_in = lines[x % 2 + 1], lines[(x + 1) % 2 + 1]
    scene:play(m.FadeIn(to_fade_in), m.FadeOut(to_fade_out), d_label:animate():next_to(to_fade_in, m.IN))
  end
  st.d_line, st.d_label = d_line, d_label
end

--- TinierAndTinerRectangles: ever finer coverings of the sphere (10, 15
--- and 20 rings instead of 12 to 192: the finest would be 75 000 faces).
function J.tinier_and_tinier_rectangles(scene)
  local spheres = {}
  for _, n in ipairs({ 10, 15, 20 }) do
    spheres[#spheres + 1] = C.get_sphere({ resolution = { n, 2 * n }, stroke_width = 0 })
  end
  scene:set_camera_orientation({ phi = C.DEFAULT_CAMERA.phi, theta = C.DEFAULT_CAMERA.theta, zoom = 1, focus = m.ORIGIN })
  scene:add(C.get_axes())
  scene:begin_ambient_camera_rotation()
  scene:add(spheres[1])
  local rand = C.random(3)
  for i = 1, #spheres - 1 do
    local s1, s2 = spheres[i], spheres[i + 1]
    scene:wait()
    C.shuffle(s2.submobjects, rand)
    for _, piece in ipairs(s2.submobjects) do piece:save_state() end
    s2:space_out_submobjects(1.2)
    s2:fade(1)
    scene:play(m.LaggedStartMap(m.Restore, s2, { run_time = 2 }))
    scene:remove(s1)
  end
  scene:wait(5)
  scene:stop_ambient_camera_rotation()
end

function J.show_similar_triangles(scene, st)
  local d_line, d_label, R_line, R_label = st.d_line, st.d_label, st.R_line, st.R_label
  local s_rect, proj_lines = st.example_group[1], st.example_group[2]
  local a = s_rect:get_anchors()
  local p1, p2 = a[2], a[3]
  local p0 = m.vec(0, 0, p1[3])
  local triangle = m.Polygon(p0, p1, p2)
  triangle:set_stroke(nil, 0)
  triangle:set_fill(m.GREEN, 1)
  local base = m.Line(p1, p2)
  base:set_stroke(m.PINK, 3)
  local big_triangle = m.Polygon(p0, C.project_point(p1, st.radius), C.project_point(p2, st.radius))
  big_triangle:set_stroke(nil, 0)
  big_triangle:set_fill(m.RED, 1)

  -- The top views of the triangles, side by side in the frame.
  local function flat(t)
    local c = t:copy():apply_function(function(p) return m.vec(p[1], p[2], 0) end)
    c:rotate(-3 * DEG)
    return c
  end
  local equation = m.VGroup(flat(triangle), m.Tex('\\sim'), flat(big_triangle))
  equation:arrange(m.RIGHT, m.SMALL_BUFF)
  equation:to_corner(m.UL)
  local eq_d = m.Tex('d'):next_to(equation[1], m.DOWN, m.SMALL_BUFF)
  local eq_R = m.Tex('R'):next_to(equation[3], m.DOWN, m.SMALL_BUFF)
  for _, mob in ipairs({ triangle, big_triangle }) do
    mob:set_shade_in_3d(true)
    mob:set_fill(nil, 0.8)
  end

  local d_label_target = d_label:copy():next_to(d_line, m.DOWN, m.SMALL_BUFF)
  scene:move_camera({ phi = 40 * DEG, theta = -85 * DEG, run_time = 2, added_anims = {
    m.Transform(d_label, d_label_target),
    d_line:animate():set_stroke(nil, 1),
    m.FadeOut(proj_lines[1]), m.FadeOut(proj_lines[4]), m.FadeOut(R_label),
  } })
  scene:play(m.GrowFromPoint(triangle, p0))
  m.VGroup(equation, eq_d, eq_R):fix_in_frame()
  scene:play(
    m.FadeIn(equation[1], { shift = 7 * m.RIGHT + 2.5 * m.DOWN }),
    m.FadeIn(m.VGroup(equation[2], equation[3])),
    m.FadeInFromDown(eq_d),
    m.FadeInFromDown(eq_R)
  )
  scene:wait()
  for _ = 1, 2 do scene:play(m.ShowCreationThenDestruction(base:copy())) end
  scene:wait()
  local d_line_copy = d_line:copy():set_stroke(m.WHITE, 3)
  scene:play(m.Create(d_line_copy))
  scene:play(m.FadeOut(d_line_copy))
  scene:wait(2)
  R_label:next_to(R_line, m.DOWN, m.SMALL_BUFF)
  R_label:shift(0.25 * m.IN)
  scene:play(m.ReplacementTransform(triangle, big_triangle), m.FadeIn(R_label))
  scene:wait(3)

  -- WidthScaleLabel, laid over the picture.
  local width_label = m.Tex('\\text{Width scale factor} =', '{R \\over d}')
  -- Where the video lays WidthScaleLabel over the picture: upper right.
  width_label:move_to({ 3.7, 2.65, 0 })
  C.overlay(width_label)

  scene:move_camera({ phi = 70 * DEG, theta = -70 * DEG, added_anims = {
    big_triangle:animate():set_fill(nil, 0.25),
    d_label:animate():next_to(d_line, m.IN, 0.3),
  } })
  scene:begin_ambient_camera_rotation()
  local lost_hemisphere = st.lost_hemisphere
  lost_hemisphere:restore()
  local left = st.ghost_sphere:get_left()
  scene:play(
    m.UpdateFromAlphaFunc(lost_hemisphere, function(mob, a)
      mob:rotate(-PI * (1 - a), { axis = m.OUT, about_point = left })
      mob:fade(1 - a)
    end, { run_time = 2 }),
    m.FadeOut(st.circle),
    R_line:animate():set_color(R_COLOR)
  )
  scene:play(m.Write(width_label))
  scene:wait(6)
  scene:play(m.FadeOut(width_label))
  scene:wait(1)
  scene:stop_ambient_camera_rotation()
end

--- The class up to its last step (LimitViewToCrossSection replays it).
function J.setup(scene, iterations, tip)
  local st = P.setup_shapes(scene)
  J.add_ghosts(scene, st)
  J.add_example_group(scene, st)
  J.cut_cross_section(scene, st)
  if tip then
    -- ProTipNameThings, laid over the picture.
    local words = C.pro_tip(scene, '(Deceptively simple) problem solving tip:', 'Start with names', 0)
    scene:play(m.FadeOut(words))
  end
  J.label_R(scene, st)
  J.label_d(scene, st, iterations)
  return st
end

function J.run(scene)
  scene:section('Cut away half the sphere', { source = 274 })
  scene:clear()
  local st = J.setup(scene, 4, true)
  scene:section('Tinier and tinier rectangles', { source = 300 })
  C.cutaway(scene, J.tinier_and_tinier_rectangles)
  scene:section('Similar triangles', { source = 312 })
  J.show_similar_triangles(scene, st)
  scene:wait(9)
end

return J
