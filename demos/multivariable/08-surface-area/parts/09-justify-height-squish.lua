-- JustifyHeightSquish: the cross-section in 2D. A little right triangle
-- whose hypotenuse is the rectangle's height and whose leg is its
-- projection; the tangent is perpendicular to the radius; tweaking the
-- angle shows the little and big triangles stay similar; the angles alpha,
-- beta and 90 degrees prove it, so the height is squished by R/d. The video
-- lays ProTipTangentRadii, ProTipTweakParameters and HeightSquishLabel over
-- it and cuts to WhyAreWeDoingThis.
--
-- Adapted from 3Blue1Brown's "But why is a sphere's surface area four times
-- its shadow?" (_2018/sphere_area.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local DEG = m.DEGREES
local PI = math.pi
local sin, cos = math.sin, math.cos

-- As measured from the previous scene.
local TOP_PHI, LOW_PHI = 0.5242654422649652, 0.655081802831207
local RADIUS = 2
local R_COLOR, D_COLOR = m.RED, m.WHITE
local LITTLE_TRIANGLE_COLOR, BIG_TRIANGLE_COLOR = m.BLUE, m.GREY_BROWN

local function get_circle_point(phi) return m.vec(RADIUS * sin(phi), RADIUS * cos(phi), 0) end

local function get_R_line(phi)
  return m.Line(m.ORIGIN, RADIUS * m.RIGHT):shift(RADIUS * cos(phi) * m.UP)
end

local function get_d_line(phi)
  local p = get_circle_point(phi)
  return m.Line(m.vec(0, p[2], 0), p)
end

local function get_double_triangle_group(phi, d_phi)
  local p0 = get_circle_point(phi)
  local p1 = get_circle_point(phi - d_phi)
  local p2 = m.vec(p0[1], p1[2], 0)
  local little = m.Polygon(p0, p1, p2, { stroke_width = 0, fill_color = LITTLE_TRIANGLE_COLOR, fill_opacity = 1 })
  local big = m.Polygon(p0, m.ORIGIN, m.vec(0, p0[2], 0), { stroke_width = 0, fill_color = BIG_TRIANGLE_COLOR, fill_opacity = 1 })
  local result = m.VGroup(little, big)
  for _, tri in ipairs(result.submobjects) do
    local a = tri:get_anchors()
    tri.hyp = m.Line(a[1], a[2]):set_stroke(m.WHITE, 1)
    tri.leg1 = m.Line(a[2], a[3]):set_stroke(m.WHITE, 1)
    tri.leg2 = m.Line(a[3], a[1]):set_stroke(m.WHITE, 1)
  end
  return result
end

--- The camera as manim's frame: `width` of the 14.22-unit frame at `center`.
local function frame_to(scene, scale, center, run_time)
  scene:move_camera({ phi = 0, theta = -90 * DEG, zoom = 1 / scale, focus = center, run_time = run_time or 1 })
end

local H = {}

function H.recreate_cross_section(scene, st)
  local axes = m.Axes({ x_range = { -3.5, 3.5, 1 }, y_range = { -2, 2, 1 }, x_length = 14, y_length = 8 })
  local circle = m.Circle({ radius = RADIUS, stroke_color = m.PINK, stroke_width = 2 })
  local R_line = get_R_line(90 * DEG)
  R_line:set_color(R_COLOR)
  local R_label = m.Tex('R')
  R_label:next_to(R_line, m.DOWN, m.SMALL_BUFF)
  local d_lines = m.VGroup(get_d_line(LOW_PHI), get_d_line(TOP_PHI))
  local d_line = d_lines[1]
  d_line:set_color(D_COLOR)
  local d_label = m.Tex('d')
  d_label:next_to(d_line, m.DOWN, m.SMALL_BUFF)
  local proj_lines = m.VGroup(get_R_line(TOP_PHI), get_R_line(LOW_PHI))
  proj_lines:set_stroke(m.YELLOW, 1)
  local s_rect_line = m.Line(d_lines[1]:get_end(), d_lines[2]:get_end(), { stroke_color = m.YELLOW, stroke_width = 2 })
  local c_rect_line = m.Line(proj_lines[1]:get_end(), proj_lines[2]:get_end(), { stroke_color = m.YELLOW, stroke_width = 2 })
  scene:add(axes, circle, R_line, d_line, R_label, d_label, proj_lines, s_rect_line, c_rect_line)
  st.axes, st.circle, st.R_line, st.d_line, st.R_label, st.d_label = axes, circle, R_line, d_line, R_label, d_label
  st.proj_lines, st.s_rect_line, st.c_rect_line = proj_lines, s_rect_line, c_rect_line
end

--- Every mobject on screen but `except`, as manim's stroke_width_changers.
local function on_screen_except(scene, except)
  local skip = {}
  for _, mob in ipairs(except) do skip[mob] = true end
  local out = {}
  for _, mob in ipairs(scene.mobjects) do if not skip[mob] then out[#out + 1] = mob end end
  return out
end

function H.show_little_triangle(scene, st)
  local phi = LOW_PHI
  local d_phi = math.abs(LOW_PHI - TOP_PHI)
  local tri_group = get_double_triangle_group(phi, d_phi)
  local lil_tri = tri_group[1]
  local scale_factor, sw_sf, d_sf = 0.1, 0.2, 0.3

  local hyp, leg = lil_tri.hyp, lil_tri.leg2
  leg:rotate(PI)
  m.VGroup(hyp, leg):set_stroke(m.YELLOW, 1)
  local hyp_word = m.TexText('Rectangle height $\\rightarrow$')
  local leg_word = m.TexText('$\\leftarrow$ Projection')
  local words = m.VGroup(hyp_word, leg_word)
  words:set_height(0.4 * lil_tri:get_height())
  hyp_word:next_to(hyp:get_center(), m.LEFT, 0.05)
  leg_word:next_to(leg, m.RIGHT, 0.02)

  local changers = on_screen_except(scene, { st.d_label })
  local anims = {}
  for _, mob in ipairs(changers) do
    mob:save_state()
    anims[#anims + 1] = C.scale_strokes(mob, sw_sf)
  end
  anims[#anims + 1] = st.d_label:animate():scale(d_sf, { about_edge = m.UP })
  scene:move_camera({ phi = 0, theta = -90 * DEG, zoom = 1 / scale_factor, focus = lil_tri:get_center(), added_anims = anims })
  scene:play(m.DrawBorderThenFill(lil_tri))
  scene:wait()
  scene:play(m.Create(hyp), m.Write(hyp_word, { run_time = 1 }))
  scene:wait()
  scene:play(m.TransformFromCopy(hyp, leg))
  scene:play(m.TransformFromCopy(hyp_word, leg_word, { path_arc = -PI / 2 }))
  scene:wait()
  anims = {}
  for _, mob in ipairs(changers) do anims[#anims + 1] = m.Restore(mob, { run_time = 3 }) end
  anims[#anims + 1] = st.d_label:animate({ run_time = 3 }):scale(1 / d_sf, { about_edge = m.UP })
  scene:move_camera({ phi = 0, theta = -90 * DEG, zoom = 1, focus = m.ORIGIN, run_time = 3, added_anims = anims })
  st.hyp_word, st.leg_word, st.tri_group = hyp_word, leg_word, tri_group
end

function H.show_tangent_to_radius(scene, st)
  local lil_tri, big_tri = st.tri_group[1], st.tri_group[2]
  local phi = LOW_PHI
  local circle_point = get_circle_point(phi)
  local tangent = lil_tri.hyp:copy()
  tangent:set_stroke(m.WHITE, 2)
  tangent:scale(5 / tangent:get_length())
  tangent:move_to(circle_point)
  local elbow = C.Elbow({ angle = -phi - PI / 2, width = 0.15 })
  elbow:shift(circle_point)
  elbow:set_stroke(m.WHITE, 1)
  st.tangent_elbow = elbow

  scene:play(m.GrowFromPoint(tangent, circle_point))
  -- ProTipTangentRadii, laid over the picture.
  -- The video keeps the tip up while the radius turns and the triangle fills.
  local tip = C.pro_tip(scene, 'Pro tip:', "A circle's tangent is perpendicular to its radius", 4)
  local R_label_target = st.R_label:copy():next_to(0.5 * circle_point, m.DR, 0)
  scene:play(
    m.Rotate(st.R_line, 90 * DEG - phi, { about_point = m.ORIGIN }),
    m.Transform(st.R_label, R_label_target),
    st.d_label:animate():shift(m.SMALL_BUFF * m.UL)
  )
  scene:play(m.Create(elbow))
  scene:wait()
  scene:add(big_tri, st.d_label, st.R_line, elbow)
  scene:play(m.DrawBorderThenFill(big_tri))
  scene:wait()
  scene:play(m.FadeOut(tip))
  st.tangent, st.elbow = tangent, elbow
end

function H.tweak_parameter(scene, st)
  local tri_group = st.tri_group
  local lil_tri = tri_group[1]
  local d_label, d_line, R_label, R_line = st.d_label, st.d_line, st.R_label, st.R_line
  local to_fade = m.VGroup(st.proj_lines, st.s_rect_line, st.c_rect_line, st.hyp_word, st.leg_word,
    lil_tri.hyp, lil_tri.leg2)
  local rad_tangent = m.VGroup(R_line, st.tangent, st.elbow)

  -- ProTipTweakParameters, laid over the picture.
  local tip = C.pro_tip(scene, 'Pro tip:', 'Tweak parameters $\\rightarrow$ make guesses', 3)
  local top = d_label:get_top() + m.SMALL_BUFF * m.DOWN
  scene:move_camera({ phi = 0, theta = -90 * DEG, zoom = 1 / 0.6, focus = m.vec(1, 1, 0), added_anims = {
    m.FadeOut(tip),
    R_label:animate():scale(0.6, { about_edge = m.UL }),
    d_label:animate():scale(0.6, { about_point = top }),
    m.FadeOut(to_fade),
  } })

  local curr_phi = LOW_PHI
  local d_phi = math.abs(TOP_PHI - LOW_PHI)
  for _, new_phi in ipairs({ 80 * DEG, 20 * DEG, 50 * DEG, LOW_PHI }) do
    local movers = m.VGroup(tri_group, rad_tangent, R_label, d_line, d_label)
    local from_phi = curr_phi
    local r_center, d_center = R_line:get_center(), d_line:get_center()
    scene:play(m.UpdateFromAlphaFunc(movers, function(group, a)
      local phi = from_phi + (new_phi - from_phi) * a
      group[1]:become(get_double_triangle_group(phi, d_phi))
      group[2]:rotate(-(phi - from_phi), { about_point = m.ORIGIN })
      group[3]:shift(group[2][1]:get_center() - r_center)
      local new_d = get_d_line(phi)
      group[4]:become(new_d)
      group[5]:shift(new_d:get_center() - d_center)
    end, { run_time = 2 }))
    scene:remove(movers)
    scene:add(tri_group, rad_tangent, R_label, d_line, d_label)
    scene:wait()
    curr_phi = new_phi
  end
  for _, tri in ipairs(tri_group.submobjects) do scene:play(m.Indicate(tri)) end
  scene:wait()
  scene:play(m.FadeIn(to_fade))
end

function H.label_angles(scene, st)
  local lil_tri, big_tri = st.tri_group[1], st.tri_group[2]
  local alpha = LOW_PHI
  local beta = 90 * DEG - alpha
  local circle_point = get_circle_point(alpha)
  local alpha_arc = m.Arc({ start_angle = 90 * DEG, angle = -alpha, radius = 0.2, stroke_width = 2 })
  local beta_arc = m.Arc({ start_angle = PI, angle = beta, radius = 0.2, stroke_width = 2 })
  beta_arc:shift(circle_point)
  local alpha_label = m.Tex('\\alpha'):scale(0.5)
  alpha_label:next_to(alpha_arc, m.UP, m.SMALL_BUFF)
  alpha_label:shift(0.05 * m.DR)
  local beta_label = m.Tex('\\beta'):scale(0.5)
  beta_label:next_to(beta_arc, m.LEFT, m.SMALL_BUFF)
  beta_label:shift(0.07 * m.DR)
  local elbow = C.Elbow({ width = 0.15, angle = -90 * DEG, stroke_width = 2 })
  elbow:shift(big_tri:get_corner(m.UL))

  -- The frame is 0.6 of the full one at (1, 1): its upper right corner.
  local frame_ur = m.vec(1, 1, 0) + 0.6 * m.vec(m.FRAME_WIDTH / 2, m.FRAME_HEIGHT / 2, 0)
  local equation = m.Tex('\\alpha', '+', '\\beta', '+', '90^\\circ', '=', '180^\\circ')
  equation:scale(0.6)
  equation:next_to(frame_ur, m.DL)

  local movers = m.VGroup(alpha_label:copy(), beta_label:copy(), elbow:copy())
  local indices = { 1, 3, 5 }
  for i, mover in ipairs(movers.submobjects) do mover.target = equation[indices[i]]:copy() end

  scene:play(m.FadeOut(st.d_label), m.FadeOut(st.R_label), m.Create(alpha_arc), m.Create(beta_arc))
  scene:wait()
  scene:play(m.FadeIn(alpha_label, { shift = 0.2 * m.UP }))
  scene:wait()
  scene:play(m.FadeIn(beta_label, { shift = 0.2 * m.LEFT }))
  scene:wait()
  scene:play(m.Create(elbow))
  scene:wait()
  scene:play(
    m.LaggedStartMap(m.MoveToTarget, movers, { lag_ratio = 0.3 }),
    m.LaggedStart(m.FadeInFromDown(equation[2]), m.FadeInFromDown(equation[4]), { lag_ratio = 0.3 })
  )
  scene:wait()
  scene:play(m.FadeIn(m.VGroup(equation[6], equation[7]), { shift = 0.2 * m.LEFT }))
  scene:remove(movers)
  scene:add(equation)
  scene:wait()

  -- Zoom in
  local tangent_elbow = st.tangent_elbow
  scene:remove(tangent_elbow)
  local changers = on_screen_except(scene, { beta_arc, beta_label, equation })
  local anims = {}
  for _, mob in ipairs(changers) do
    mob:save_state()
    anims[#anims + 1] = C.scale_strokes(mob, 0.3)
  end
  local about = circle_point + 0.1 * m.LEFT
  local focus = about + (m.vec(1, 1, 0) - about) * 0.15
  anims[#anims + 1] = equation:animate():scale(0.15, { about_point = about })
  anims[#anims + 1] = beta_label:animate():scale(0.3, { about_point = circle_point })
  anims[#anims + 1] = beta_arc:animate():set_stroke(nil, 0.3 * 2):scale(0.3, { about_point = circle_point })
  anims[#anims + 1] = tangent_elbow:animate():set_stroke(nil, 0.3):scale(0.3, { about_point = circle_point })
  scene:move_camera({ phi = 0, theta = -90 * DEG, zoom = 1 / (0.6 * 0.15), focus = focus, added_anims = anims })

  -- Show small triangle angles
  local words = m.VGroup(st.hyp_word, st.leg_word)
  local small = 0.3 * 0.2
  local alpha_arc1 = m.Arc({ start_angle = 90 * DEG + beta, angle = 0.95 * alpha, radius = small, stroke_width = 0.6 })
  alpha_arc1:shift(circle_point)
  local alpha_arc2 = m.Arc({ start_angle = 0, angle = -0.95 * alpha, radius = small, stroke_width = 0.6 })
  alpha_arc2:shift(lil_tri.hyp:get_end())
  local beta_arc1 = m.Arc({ start_angle = 90 * DEG, angle = beta, radius = small, stroke_width = 0.6 })
  beta_arc1:shift(circle_point)
  local bh = 0.3 * beta_label:get_height()
  local deg90 = m.Tex('90^\\circ')
  deg90:set_height(0.8 * bh)
  deg90:next_to(tangent_elbow:copy():scale(0.3, { about_point = circle_point }), m.DOWN, 0.025)
  local q_mark = m.Tex('?')
  q_mark:set_height(0.5 * bh)
  q_mark:next_to(alpha_arc1, m.LEFT, 0.025)
  q_mark:shift(0.01 * m.UP)
  local alpha_label1 = m.Tex('\\alpha')
  alpha_label1:set_height(0.7 * q_mark:get_height())
  alpha_label1:move_to(q_mark)
  local alpha_label2 = alpha_label1:copy()
  alpha_label2:next_to(alpha_arc2, m.RIGHT, 0.01)
  local beta_label1 = m.Tex('\\beta')
  beta_label1:set_height(0.7 * bh)
  beta_label1:next_to(beta_arc1, m.UP, 0.01)
  beta_label1:shift(0.01 * m.LEFT)

  scene:play(m.FadeOut(words))
  scene:play(m.FadeIn(deg90, { shift = 0.01 * m.UP }))
  scene:wait(0.25)
  scene:play(m.WiggleOutThenIn(beta_label))
  scene:wait(0.25)
  scene:play(m.Create(alpha_arc1), m.FadeIn(q_mark, { shift = 0.01 * m.RIGHT }))
  scene:wait()
  local flash = st.tangent:copy():scale(0.1):set_stroke(m.PINK, 0.5)
  scene:play(m.ShowCreationThenDestruction(flash, { run_time = 1 }))
  scene:wait()
  scene:play(m.ReplacementTransform(q_mark, alpha_label1))
  local around = m.SurroundingRectangle(equation, { buff = 0.015, stroke_width = 0.5, color = m.YELLOW })
  scene:play(m.Create(around))
  scene:play(m.FadeOut(around))
  scene:wait()
  scene:play(m.Create(alpha_arc2), m.FadeIn(alpha_label2))
  scene:play(m.Create(beta_arc1), m.FadeIn(beta_label1))
  scene:wait()
end

--- WhyAreWeDoingThis: a student is lost; the teacher points back.
function H.why_are_we_doing_this(scene)
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  staging:student_says('Hang on, what \\\\ are we doing?', { index = 3, target_mode = 'hesitant' })
  staging:play_student_changes({ 'maybe', 'pondering', 'hesitant' })
  scene:wait(3)
  staging:remove_bubbles()
  scene:play(staging:get_teacher():animate():change_mode('raise_right_hand'))
  staging:look_at(4 * m.UP + 3 * m.LEFT)
  scene:wait(2)
end

function H.run(scene)
  scene:section('The little triangle', { source = 360 })
  scene:clear()
  C.flat_camera(scene)
  local st = {}
  H.recreate_cross_section(scene, st)
  H.show_little_triangle(scene, st)
  scene:section('Tangent perpendicular to radius', { source = 377 })
  H.show_tangent_to_radius(scene, st)
  scene:wait(5)
  scene:section('Tweak the parameter', { source = 402 })
  H.tweak_parameter(scene, st)
  scene:section('Alpha and beta', { source = 426 })
  H.label_angles(scene, st)
  scene:wait(18)
  scene:section('Why are we doing this?', { source = 473 })
  C.cutaway(scene, H.why_are_we_doing_this)
  scene:section('Height squished by R over d', { source = 478 })
  -- HeightSquishLabel, laid over the picture.
  local label = m.Tex('\\text{Height squish factor} =', '{R \\over d}')
  -- Where the video lays it: upper right, over the whole circle again.
  label:move_to({ 3.7, 2.65, 0 })
  C.overlay(label)
  scene:move_camera({ phi = 0, theta = -90 * DEG, zoom = 1, focus = m.ORIGIN, run_time = 2 })
  scene:wait(6)
  scene:play(m.Write(label))
  scene:wait(18)
  scene:play(m.FadeOut(label))
end

return H
