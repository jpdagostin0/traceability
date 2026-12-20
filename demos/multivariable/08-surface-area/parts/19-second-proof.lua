-- SecondProof: the sphere cut into rings, the northern rings' shadows
-- filling a disc of radius R, matched with every other ring; the angle
-- theta, the ring thickness R d-theta, and the guided exercises the video
-- lays over it (ChallengeMode, RangeFrom0To180, Question1-5, ExtraHint),
-- with a cut to YouCouldIntegrate.
--
-- Adapted from 3Blue1Brown's "But why is a sphere's surface area four times
-- its shadow?" (_2018/sphere_area.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local DEG = m.DEGREES
local PI = math.pi
local sin, cos = math.sin, math.cos

-- (16, 20) faces: the video's (30, 30) with its copies is several thousand.
local RESOLUTION = { 16, 20 }

local S = {}

local function sub(group, from, to, step)
  local g = m.VGroup()
  for i = from, to or #group.submobjects, step or 1 do g:add(group.submobjects[i]) end
  return g
end

function S.set_ring_colors(rings, colors)
  colors = colors or { m.BLUE_E, m.BLUE_D }
  for i, ring in ipairs(rings.submobjects) do
    local color = colors[(i - 1) % #colors + 1]
    ring:set_fill(color, 1)
    ring:set_stroke(color, 0, 1)
  end
  return rings
end

function S.get_shadow(mob)
  local result = mob:copy()
  result:apply_function(function(p) return m.vec(p[1], p[2], 0) end)
  return result
end

function S.get_hemisphere(group, vect)
  local out = m.VGroup()
  for _, ring in ipairs(group.submobjects) do
    local half = m.VGroup()
    for _, piece in ipairs(ring.submobjects) do
      local c = piece:get_center()
      if c[1] * vect[1] + c[2] * vect[2] + c[3] * vect[3] > 0 then half:add(piece) end
    end
    out:add(half)
  end
  return out
end

function S.get_theta_group(theta)
  local arc = m.Arc({ start_angle = 90 * DEG, angle = -theta, radius = 0.5 })
  arc:rotate(90 * DEG, { axis = m.RIGHT, about_point = m.ORIGIN })
  arc:set_stroke(m.YELLOW, 2)
  local theta_mob = m.Tex('\\theta')
  local vect = m.vec(sin(theta / 2), 0, cos(theta / 2))
  theta_mob:move_to(0.75 * vect)
  local radial_line = m.Line(m.ORIGIN, C.R * m.vec(sin(theta), 0, cos(theta)))
  radial_line:set_stroke(m.WHITE, 2)
  return m.VGroup(arc, radial_line, theta_mob)
end

function S.get_ring_from_theta(rings, theta)
  local n = #rings.submobjects
  return rings.submobjects[math.min(math.floor(theta / PI * n), n - 1) + 1]
end

--- One of the exercise cards the video lays over the picture.
local function question(scene, ...)
  local words = m.TexText(...)
  if words:get_width() > 12.5 then words:set_width(12.5) end
  words:to_edge(m.UP, 0.3)
  C.overlay(words)
  scene:play(m.FadeInFromDown(words))
  return words
end

function S.setup_shapes(scene, st)
  local sphere = C.get_sphere({ resolution = RESOLUTION })
  scene:add(sphere)
  st.sphere = sphere
  local rings = m.VGroup()
  for _ = 1, RESOLUTION[1] do rings:add(m.VGroup()) end
  for _, piece in ipairs(sphere.submobjects) do rings[piece.u_index + 1]:add(piece:copy()) end
  S.set_ring_colors(rings)
  st.rings = rings
  st.axes = C.get_axes()
  scene:add(st.axes)
  scene:set_camera_orientation({ phi = C.DEFAULT_CAMERA.phi, theta = C.DEFAULT_CAMERA.theta, zoom = 1, focus = m.ORIGIN })
  scene:begin_ambient_camera_rotation()
end

function S.divide_into_rings(scene, st)
  local rings = st.rings
  scene:play(m.FadeIn(rings), m.FadeOut(st.sphere))
  scene:play(rings:animate({ rate_func = m.there_and_back_with_pause, run_time = 3 }):space_out_submobjects(1.5))
  scene:wait(2)
  rings:save_state()
end

function S.show_shadows(scene, st)
  local rings = st.rings
  local half = #rings.submobjects / 2
  local north_rings = sub(rings, 1, half)
  local ghost_rings = rings:copy()
  ghost_rings:set_fill(nil, 0)
  ghost_rings:set_stroke(m.WHITE, 0.5, 0.2)

  for i = 1, math.floor(half / 2) do
    local j = half - i + 1
    north_rings.submobjects[i], north_rings.submobjects[j] = north_rings.submobjects[j], north_rings.submobjects[i]
  end
  local shadows = S.get_shadow(north_rings)
  for _, leaf in ipairs(shadows:family_leaves()) do leaf.stroke_width = 0 end
  for _, shadow in ipairs(shadows.submobjects) do shadow:save_state() end
  shadows:become(north_rings)

  scene:add(ghost_rings)
  scene:add(shadows)
  scene:play(m.FadeOut(rings))
  scene:play(m.LaggedStartMap(m.Restore, shadows, { run_time = 2 }))
  scene:wait()
  scene:move_camera({ phi = 40 * DEG })
  scene:wait(3)

  -- Show circle
  local radial_line = m.Line(m.ORIGIN, C.R * m.RIGHT)
  radial_line:set_stroke(m.RED)
  local R_label = m.Tex('R')
  R_label:next_to(radial_line, m.DOWN)
  scene:play(m.FadeInFromDown(R_label), m.Create(radial_line))
  scene:play(m.Rotate(radial_line, 2 * PI, { about_point = m.ORIGIN, rate_func = m.smooth, run_time = 3 }))
  scene:wait()
  st.shadows, st.ghost_rings, st.radial_line, st.R_label = shadows, ghost_rings, radial_line, R_label
end

function S.correspond_to_every_other_ring(scene, st)
  local rings, shadows = st.rings, st.shadows
  local list = shadows.submobjects
  for i = 1, math.floor(#list / 2) do list[i], list[#list - i + 1] = list[#list - i + 1], list[i] end
  rings:restore()
  S.set_ring_colors(rings)
  local every_other_ring = sub(rings, 2, nil, 2)
  scene:move_camera({ phi = 70 * DEG, theta = -135 * DEG, run_time = 2,
    added_anims = { m.FadeOut(st.R_label), m.FadeOut(st.radial_line) } })
  local shadows_copy = shadows:copy()
  shadows:fade(1)
  scene:play(m.ReplacementTransform(shadows_copy, every_other_ring), m.FadeOut(st.ghost_rings), { run_time = 2 })
  scene:wait(2)
  -- ChallengeMode, laid over the picture.
  local words = m.TexText('Challenge mode: Predict the proof')
  words:scale(1.5)
  words:to_edge(m.UP)
  C.overlay(words)
  scene:play(m.Write(words))
  scene:wait(3)
  scene:play(m.FadeOut(words))
  st.every_other_ring = every_other_ring
end

function S.cut_cross_section(scene, st)
  local rings = st.rings
  local back_half = S.get_hemisphere(rings, m.UP)
  local front_half = S.get_hemisphere(rings, m.DOWN)
  local front_half_ghost = front_half:copy()
  front_half_ghost:set_fill(nil, 0.2)
  front_half_ghost:set_stroke(nil, nil, 0)
  local circle = m.Circle({ radius = C.R })
  circle:set_stroke(m.PINK, 2)
  circle:rotate(90 * DEG, { axis = m.RIGHT, about_point = m.ORIGIN })

  local every_other_ring_copy = st.every_other_ring:copy()
  scene:remove(st.every_other_ring)
  scene:add(every_other_ring_copy)
  rings:set_fill(nil, 0.8)
  scene:play(
    m.FadeIn(back_half), m.FadeIn(front_half_ghost), m.FadeIn(circle),
    m.FadeOut(every_other_ring_copy)
  )
  scene:wait()
  st.back_half, st.front_half, st.front_half_ghost, st.slice_circle = back_half, front_half, front_half_ghost, circle
end

function S.show_theta(scene, st)
  local theta_tracker = m.ValueTracker(0)
  local opacity_tracker = m.ValueTracker(0)
  local function get_theta() return theta_tracker:get_value() end
  local theta_group = m.always_redraw(function()
    local g = S.get_theta_group(get_theta())
    g[3]:set_opacity(opacity_tracker:get_value())
    return g
  end)
  local lit_ring = m.always_redraw(function()
    return S.get_ring_from_theta(st.rings, get_theta()):copy():set_color(m.YELLOW)
  end)
  -- RangeFrom0To180: the angle's value, laid over the picture.
  local readout = m.always_redraw(function()
    local deg = math.floor(get_theta() / DEG + 0.5)
    local t = m.Tex('\\theta = ' .. deg .. '^\\circ'):scale(1.2)
    t:to_corner(m.UR)
    t:set_opacity(opacity_tracker:get_value())
    t:fix_in_frame()
    return t
  end)

  scene:stop_ambient_camera_rotation()
  scene:move_camera({ theta = -60 * DEG })
  scene:add(theta_group, lit_ring, readout)
  local n_rings = #st.rings.submobjects
  local lit_ring_index = math.floor((30 / 180) * n_rings)
  local angle = PI * lit_ring_index / n_rings
  for _, alpha in ipairs({ angle, 0, PI, angle }) do
    scene:play(m.ChangeValue(theta_tracker, alpha), m.ChangeValue(opacity_tracker, 1), { run_time = 2 })
    scene:wait()
  end
  scene:remove(readout)

  -- Label d-theta
  local d_theta = PI / n_rings
  local theta = angle
  local alt_theta_group = S.get_theta_group(theta + d_theta)
  local alt_R_line = alt_theta_group[2]
  local brace = m.Brace(m.Line(m.ORIGIN, C.R * d_theta * m.RIGHT), m.UP)
  brace:rotate(90 * DEG, { axis = m.RIGHT, about_point = m.ORIGIN })
  brace:shift(m.vec(0, 0, C.R) - brace:get_critical_point(m.IN))
  brace:rotate(theta + d_theta / 2, { axis = m.UP, about_point = m.ORIGIN })
  local brace_label = m.Tex('R\\,d\\theta')
  local mid = theta + d_theta / 2
  brace_label:move_to((C.R + 0.45) * m.vec(sin(mid), 0, cos(mid)) + 0.3 * m.vec(cos(mid), 0, -sin(mid)))
  local radial_line, R_label = st.radial_line, st.R_label
  R_label:next_to(radial_line, m.IN, m.SMALL_BUFF)

  scene:play(m.TransformFromCopy(S.get_theta_group(theta)[2], alt_R_line), m.GrowFromCenter(brace))
  scene:wait()
  scene:move_camera({ phi = 90 * DEG, theta = -90 * DEG })
  scene:wait()
  scene:play(m.FadeIn(brace_label, { shift = 0.3 * m.IN }))
  scene:play(m.Create(radial_line), m.FadeIn(R_label))
  scene:wait()
  scene:move_camera({ phi = 70 * DEG, theta = -70 * DEG })
  scene:wait(3)
  st.theta_tracker, st.lit_ring, st.theta_group, st.brace, st.brace_label = theta_tracker, lit_ring, theta_group, brace, brace_label
  st.d_theta, st.alt_R_line, st.opacity_tracker, st.theta = d_theta, alt_R_line, opacity_tracker, theta
end

function S.ask_about_ring_circumference(scene, st)
  local q = question(scene, 'Question #1: What is the circumference of \\\\ one of these rings (in terms of $R$ and $\\theta$)?')
  local theta = st.theta
  local circle = m.Circle({ radius = C.R * sin(theta) })
  circle:shift(C.R * cos(theta) * m.OUT)
  circle:set_stroke(m.RED, 5)
  local to_fade = m.VGroup(st.R_label, st.radial_line, st.brace, st.brace_label)
  scene:move_camera({ phi = 0, theta = -90 * DEG, added_anims = { m.FadeOut(to_fade) } })
  scene:play(m.Create(circle))
  scene:wait()
  local prompt = m.TexText("Multiply this circumference by $R\\,d\\theta$ to \\\\ get an approximation of the ring's area.")
  if prompt:get_width() > 12.5 then prompt:set_width(12.5) end
  prompt:to_edge(m.UP, 0.3)
  C.overlay(prompt)
  scene:move_camera({ phi = 70 * DEG, theta = -70 * DEG, added_anims = {
    m.FadeIn(to_fade), m.FadeOut(circle), m.FadeOut(q, { shift = 0.5 * m.UP }), m.FadeInFromDown(prompt),
  } })
  scene:wait(22)
  scene:play(m.FadeOut(prompt))
end

--- YouCouldIntegrate: a student suggests integrating; the teacher prefers
--- to be more Archimedean.
function S.you_could_integrate(scene)
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  staging:student_says('Integrate?', { index = 3 })
  scene:play(staging:get_teacher():animate():change_mode('hesitant'))
  scene:wait()
  staging:teacher_says("We'll be a bit \\\\ more Archimedean", { target_mode = 'speaking' })
  staging:play_student_changes({ 'confused', 'confused', 'confused' })
  scene:wait(2)
end

function S.ask_about_shadow_area(scene, st)
  local q = question(scene, 'Question #2: What is the area of the shadow of \\\\ one of these rings? (In terms of $R$, $\\theta$, and $d\\theta$).')
  local lit_ring_copy = S.get_ring_from_theta(st.rings, st.theta):copy():set_color(m.YELLOW)
  st.shadows:set_fill(m.BLUE_E, 0.5)
  local shadow = S.get_shadow(lit_ring_copy)
  local theta, d_theta = st.theta, st.d_theta
  local function get_dashed_line(angle)
    local p0 = C.R * m.vec(sin(angle), 0, cos(angle))
    local p1 = m.vec(p0[1], p0[2], 0)
    return m.DashedLine(p0, p1, { stroke_width = 1, color = m.WHITE })
  end
  local dashed_lines = m.VGroup(get_dashed_line(theta), get_dashed_line(theta + d_theta))
  scene:add(lit_ring_copy)
  scene:play(
    m.ReplacementTransform(lit_ring_copy, shadow),
    m.FadeOut(st.R_label), m.FadeOut(st.radial_line),
    m.Create(dashed_lines[1]), m.Create(dashed_lines[2]),
    { run_time = 2 }
  )
  scene:wait(14)
  scene:play(m.FadeOut(q))
  st.dashed_lines, st.lit_shadow = dashed_lines, shadow
end

function S.ask_about_2_to_1_correspondance(scene, st)
  local q = question(scene, 'Question #3: (Shadow area) = $\\frac{1}{2}$ (Area of one of the rings)', ' \\\\ Which one?')
  local theta_tracker = m.ValueTracker(0)
  local new_lit_ring = m.always_redraw(function()
    return S.get_ring_from_theta(st.rings, theta_tracker:get_value()):copy():set_color(m.PINK)
  end)
  scene:add(new_lit_ring)
  for _, angle in ipairs({ PI, 0, PI }) do
    scene:play(m.ChangeValue(theta_tracker, angle, { run_time = 3 }))
  end
  scene:remove(new_lit_ring)
  scene:play(m.FadeOut(q))
  -- ExtraHint, laid over the picture.
  local hint = m.VGroup(m.TexText('Extra hint'):scale(1.5), m.Tex('\\sin(2\\theta) = 2\\sin(\\theta)\\cos(\\theta)'))
  hint:arrange(m.DOWN)
  hint:to_edge(m.UP, 0.3)
  C.overlay(hint)
  scene:play(m.FadeIn(hint))
  scene:wait(8)
  scene:play(m.FadeOut(hint))
end

function S.show_all_shadow_rings(scene, st)
  local q = question(scene, 'Question #4: Explain how the shadows relate to \\\\ every other ring on the sphere.')
  local lit_ring_copy = S.get_ring_from_theta(st.rings, st.theta):copy():set_color(m.YELLOW)
  local theta_group_copy = S.get_theta_group(st.theta)
  scene:remove(st.lit_ring, st.theta_group)
  scene:add(lit_ring_copy, theta_group_copy)
  local to_fade = m.VGroup(theta_group_copy, st.alt_R_line, st.brace, st.brace_label, lit_ring_copy,
    st.lit_shadow, st.slice_circle, st.dashed_lines, st.front_half_ghost)
  local shadows = st.shadows
  S.set_ring_colors(shadows, { m.GREY_BROWN, m.GREY_D })
  for _, s in ipairs(shadows.submobjects) do s:save_state() end
  shadows:become(sub(st.rings.saved_state, 1, #shadows.submobjects))
  shadows:set_fill(nil, 1)

  scene:play(m.FadeOut(to_fade), m.LaggedStartMap(m.FadeIn, shadows, { run_time = 2 }))
  scene:move_camera({ phi = 60 * DEG, theta = -130 * DEG, run_time = 3,
    added_anims = { m.LaggedStartMap(m.Restore, shadows, { run_time = 3 }) } })
  st.R_label:next_to(st.radial_line, m.DOWN)
  scene:play(m.Create(st.radial_line), m.FadeIn(st.R_label))
  scene:begin_ambient_camera_rotation()
  scene:wait()
  local rings_copy = st.rings.saved_state:copy()
  S.set_ring_colors(rings_copy)
  scene:play(m.FadeOut(st.R_label), m.FadeOut(st.radial_line), m.FadeIn(rings_copy))
  scene:remove(st.back_half)
  st.rings = rings_copy
  scene:wait(12)
  scene:play(m.FadeOut(q))
end

function S.ask_about_global_correspondance(scene, st)
  local q = question(scene, 'Question #5: Why does this imply that the \\\\ shadow is $\\frac{1}{4}$ the surface area?')
  scene:play(m.FadeOut(sub(st.rings, 1, nil, 2)))
  scene:wait(8)
  scene:play(m.FadeOut(q))
  scene:wait(4)
  scene:stop_ambient_camera_rotation()
end

function S.run(scene)
  scene:section('Rings and their shadows', { source = 726 })
  scene:clear()
  local st = {}
  S.setup_shapes(scene, st)
  S.divide_into_rings(scene, st)
  scene:section('Shadows of the northern rings', { source = 734 })
  S.show_shadows(scene, st)
  scene:section('Every other ring', { source = 745 })
  S.correspond_to_every_other_ring(scene, st)
  scene:section('The angle theta', { source = 760 })
  S.cut_cross_section(scene, st)
  S.show_theta(scene, st)
  scene:section('Question 1', { source = 788 })
  S.ask_about_ring_circumference(scene, st)
  scene:section('Integrate?', { source = 818 })
  C.cutaway(scene, S.you_could_integrate)
  scene:section('Question 2', { source = 828 })
  S.ask_about_shadow_area(scene, st)
  scene:section('Question 3', { source = 849 })
  S.ask_about_2_to_1_correspondance(scene, st)
  scene:section('Question 4', { source = 874 })
  S.show_all_shadow_rings(scene, st)
  scene:section('Question 5', { source = 896 })
  S.ask_about_global_correspondance(scene, st)
end

return S
