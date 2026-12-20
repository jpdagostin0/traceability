-- ImaginaryConstant (2019), split around the cutaway to MultiplicationByI:
-- e^{it} on the number line, whose velocity must be its position turned
-- 90 degrees; then the complex plane, the field of velocities and the
-- circle traced at unit speed, with e^{i pi} = -1 and e^{i tau} = 1. The
-- 2025 video adds DefineI and UnitArcLengthsOnCircle over it.
--
-- Adapted from 3Blue1Brown's videos (_2019/diffyq/part5/staging.py and
-- _2025/laplace/prequel_equations.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local L = require 'parts.exp_line'

local I = {}

--- add_initial_objects and show_vector_manipulation.
function I.first(scene)
  scene:section('e^{it}', { source = 236 })
  C.fresh(scene)
  local s = L.new({ const = { 0, 1 }, const_str = 'i', unit_size = 2.5, x_min = -5,
    zero = m.vec(-m.FRAME_X_RADIUS + 0.5 + 2.5 * 3, -2.5, 0) })
  L.vectors(s)
  L.vector_labels(s)
  s.number_line = L.number_line(s)
  I.s = s
  local deriv, ic = L.deriv_and_ic('i')
  m.VGroup(deriv, ic):shift(m.DOWN * 0.5)
  ic:shift(m.RIGHT)
  local rects, labels = L.term_boxes(deriv, 'Rotate $90^\\circ$')
  scene:add(s.number_line, s.position_vect, s.position_label)

  local randy = m.Randolph():next_to(deriv, m.DOWN, m.LARGE_BUFF)
  randy:look_at(deriv[6])
  scene:play(m.FadeIn(deriv[6], { shift = m.UP }), m.FadeIn(randy))
  randy:change_mode('confused')
  -- DefineI (overlay): i is the square root of -1.
  local define_i = m.Tex(C.c(m.YELLOW, 'i') .. ' = \\sqrt{-1}', { font_size = 90 }):to_corner(m.UR, 0.5)
  scene:play(m.Write(define_i))
  scene:play(m.Create(rects[3]), m.FadeIn(labels[3], { shift = m.UP }))
  local tip_label = L.tip_label(s, false)
  s.tip_label = tip_label
  scene:play(m.VFadeIn(tip_label), m.FadeIn(ic), randy:animate():look_at(s.cn2p(1)))
  scene:play(m.Blink(randy))
  scene:play(m.FadeOut(randy), m.FadeOut(define_i))

  -- Velocity
  scene:play(m.LaggedStartMap(m.FadeIn, m.VGroup(deriv[1], deriv[2], deriv[3], rects[1], labels[1])))
  scene:play(m.FadeIn(deriv[4]), m.FadeIn(deriv[5]))
  rects[2]:stretch(1.2, 2, { about_edge = m.DOWN })
  labels[2]:next_to(rects[2], m.UP):shift(m.RIGHT * 0.5)

  -- show_vector_manipulation
  local p_copy = m.Arrow(s.cn2p(0), s.cn2p(1), { buff = 0, color = C.POSITION_COLOR, stroke_width = 5, tip_length = 0.25 })
  local target = p_copy:copy():center():shift(m.DOWN * 1.5)
  local start = target:get_start()
  local rot_p = target:copy():rotate(C.PI / 2, { about_point = start }):set_color(C.VELOCITY_COLOR)
  local arc = m.Arc({ start_angle = 0, angle = C.PI / 2, radius = 0.5, arc_center = start }):add_tip({ tip_length = 0.1 })
  local angle_label = m.Tex('90^\\circ'):scale(0.5):next_to(arc:point_from_proportion(0.5), m.UR, m.SMALL_BUFF)
  local times_i = m.Tex('\\times', C.c(C.CONST_COLOR, 'i')):next_to(target, m.UP, 0)
  scene:play(m.Transform(p_copy, target), m.FadeIn(times_i))
  scene:play(m.FadeIn(rects[2]), m.FadeIn(labels[2], { shift = m.UP }))
  scene:play(m.Create(arc), m.FadeIn(angle_label),
    times_i:animate({ path_arc = C.PI / 2 }):next_to(rot_p, m.RIGHT, 0),
    m.TransformFromCopy(p_copy, rot_p, { path_arc = -C.PI / 2 }))
  scene:wait()
  scene:play(m.VFadeIn(s.velocity_vect), m.VFadeIn(s.velocity_label))
  scene:play(m.FadeOut(m.VGroup(p_copy, arc, angle_label, times_i, rot_p)))
  I.deriv, I.ic, I.rects, I.labels = deriv, ic, rects, labels
  I.mobjects = {}
  for _, mob in ipairs(scene.mobjects) do I.mobjects[#I.mobjects + 1] = mob end
end

--- transition_to_complex_plane, show_vector_field and show_circle.
function I.second(scene)
  scene:section('The complex plane', { source = 292 })
  C.fresh(scene)
  local s = I.s
  scene:add(unpack(I.mobjects))
  local corner = m.VGroup(I.deriv, I.rects[1], I.rects[2], I.rects[3], I.labels[1], I.labels[2], I.labels[3])
  local plane = m.ComplexPlane({ x_range = { -3, 3 }, y_range = { -2, 2 }, width = 15, height = 10,
    background_line_style = { stroke_color = m.BLUE_D, stroke_width = 2 } })
  plane:add_coordinate_labels(nil, nil, { font_size = 24 })
  plane:shift(m.DOWN + m.RIGHT * 0.25)
  local corner_target = corner:copy():to_corner(m.UL)
  local ic_target = I.ic:copy():next_to(corner_target, m.DOWN, 0.75, m.LEFT)
  local backing = m.BackgroundRectangle(m.VGroup(corner_target, ic_target), { fill_opacity = 0.85, buff = 0.15 })
  local zero = plane:n2p(0, 0)
  scene:play(corner:animate():move_to(corner_target:get_center()), I.ic:animate():move_to(ic_target:get_center()),
    m.ChangeValue(s.zx, zero[1]), m.ChangeValue(s.zy, zero[2]))
  local title = m.TexText('Complex plane', { font_size = 72 }):to_corner(m.UR)
  title:add_background_rectangle({ fill_opacity = 0.85 })
  scene:add(plane, backing, corner, I.ic)
  scene:play(m.FadeIn(plane, { lag_ratio = 0.01 }), m.FadeIn(backing), m.FadeIn(title, { shift = m.UP }))
  scene:play(m.VFadeOut(s.number_line))
  scene:play(m.FadeOut(title))
  scene:wait()

  -- show_vector_field: a dozen positions on the circle and their velocities.
  local faders = m.VGroup(s.position_vect, s.position_label, s.velocity_vect, s.velocity_label, s.tip_label)
  local vects, attached, v_vects = m.VGroup(), m.VGroup(), m.VGroup()
  for k = 0, 11 do
    local x, y = C.polar(1, C.TAU * k / 12)
    local v = m.Arrow(zero, plane:n2p(x, y), { buff = 0, color = C.POSITION_COLOR, stroke_width = 5, tip_length = 0.25 })
    v:set_opacity(0.75)
    vects:add(v)
    local a = v:copy():shift(plane:n2p(x, y) - zero):set_color(C.VELOCITY_COLOR)
    attached:add(a)
    v_vects:add(a:copy():rotate(C.PI / 2, { about_point = plane:n2p(x, y) }))
  end
  scene:play(m.LaggedStartMap(m.GrowArrow, vects), m.VFadeOut(faders))
  scene:wait()
  scene:play(m.TransformFromCopy(vects, attached, { path_arc = 20 * C.DEG }))
  scene:play(m.ReplacementTransform(attached, v_vects, { path_arc = C.PI / 2 }))
  scene:wait()

  local field_opts = { x_range = { -7, 7, 0.5 }, y_range = { -4.5, 3.5, 0.5 }, max_magnitude = 8 }
  local function field(f, length_func)
    local o = {}
    for k, v in pairs(field_opts) do o[k] = v end
    o.length_func = length_func
    return m.VectorField(f, o)
  end
  local identity = function(x) return x end
  local vf0 = field(function(p) return p - zero end, identity)
  local vf1 = field(function(p) local d = p - zero return m.vec(-d[2], d[1], 0) end, identity)
  local vf2 = field(function(p) local d = p - zero return m.vec(-d[2], d[1], 0) end)
  for _, vf in ipairs({ vf0, vf1, vf2 }) do vf:set_opacity(0.5) end
  scene:play(m.FadeIn(vf0, { lag_ratio = 0.01, run_time = 3 }), m.FadeOut(vects), m.FadeOut(v_vects),
    m.FadeOut(m.VGroup(backing, corner, I.ic)))
  scene:play(m.Transform(vf0, vf1, { path_arc = C.PI / 2 }))
  scene:play(m.Transform(vf0, vf2, { run_time = 2 }))
  scene:play(m.FadeIn(m.VGroup(backing, corner, I.ic)))
  s.tip_label = L.tip_label(s, false)
  scene:play(m.VFadeIn(m.VGroup(s.position_vect, s.velocity_vect, s.tip_label)))

  -- show_circle
  scene:section('Rotation around a circle', { source = 315 })
  local ic_rect = m.SurroundingRectangle(I.ic, { color = m.BLUE })
  scene:play(m.Create(ic_rect))
  scene:play(m.FadeOut(ic_rect))
  local output_label = L.tip_label(s, true)
  scene:play(m.VFadeOut(s.tip_label), m.VFadeIn(output_label))
  local unit = plane.x_axis:get_unit_size()
  local circle = m.Circle({ radius = unit, color = m.TEAL }):move_to(zero)
  scene:play(m.Create(circle, { run_time = C.TAU, rate_func = m.linear }),
    m.ChangeValue(s.t, C.TAU, { run_time = C.TAU, rate_func = m.linear }))
  scene:wait()
  scene:play(m.ChangeValue(s.t, 0), circle:animate():set_stroke(m.TEAL, 1))

  -- UnitArcLengthsOnCircle (overlay): one radian of arc per unit of time.
  local sector_arc = m.Arc({ start_angle = 0, angle = 1, radius = unit, arc_center = zero, color = m.GREEN, stroke_width = 8 })
  local wedge = m.VMobject({ zero, unpack(sector_arc:get_all_points()) }, { closed = true, stroke_width = 0,
    fill_color = m.GREEN, fill_opacity = 0.25 })
  local sector = m.VGroup(wedge, sector_arc)
  scene:play(m.FadeIn(sector))
  for _ = 1, 3 do
    scene:wait(1)
    scene:play(sector:animate():rotate(1, { about_point = zero }), m.ChangeValue(s.t, s.t.value + 1))
  end
  scene:play(m.FadeOut(sector), m.ChangeValue(s.t, 0))

  scene:section('e^{i pi} = -1', { source = 335 })
  local function result(lhs, rhs)
    local r = m.Tex('e^{' .. C.c(C.CONST_COLOR, 'i') .. C.c(m.GREY_B, lhs) .. '} = ' .. C.c(C.POSITION_COLOR, rhs))
    r:scale(2)
    r:add_background_rectangle({ fill_opacity = 0.75 })
    return r
  end
  local epii, eti = result('\\pi', '-1'), result('\\tau', '1')
  epii:to_corner(m.UR)
  eti:next_to(epii, m.DOWN, m.MED_LARGE_BUFF)
  local half = m.Arc({ start_angle = 0, angle = C.PI, radius = unit, arc_center = zero, color = m.TEAL })
  scene:play(m.Create(half, { run_time = C.PI, rate_func = m.linear }),
    m.ChangeValue(s.t, C.PI, { run_time = C.PI, rate_func = m.linear }))
  scene:wait()
  scene:play(m.FadeIn(epii, { scale = 0.5, run_time = 2 }))
  scene:wait()
  local other = m.Arc({ start_angle = C.PI, angle = C.PI, radius = unit, arc_center = zero, color = m.TEAL })
  scene:play(m.Create(other, { run_time = C.PI, rate_func = m.linear }),
    m.ChangeValue(s.t, C.TAU, { run_time = C.PI, rate_func = m.linear }))
  scene:play(m.FadeIn(eti, { scale = 0.5, run_time = 2 }))
  scene:wait()
end

return I
