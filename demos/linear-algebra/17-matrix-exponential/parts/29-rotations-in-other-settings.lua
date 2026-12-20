-- General90DegreeRotationExponents (the same idea for the rotation
-- matrix, i, quaternions and Pauli matrices) and RotationIn3dPlane: a
-- 90 degree rotation in a tilted plane of 3D space, exponentiated, spins
-- the plane. The 3D view is drawn as a fixed oblique projection (this
-- chapter's scene is 2D).
--
-- Adapted from 3Blue1Brown's "How (and why) to raise e to the power of a
-- matrix | DE6" (_2021/matrix_exp.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local cos, sin = math.cos, math.sin

-- Rotation of p about the unit axis u by angle a (Rodrigues).
local function rotate(p, u, a)
  local c, s = cos(a), sin(a)
  local d = p[1] * u[1] + p[2] * u[2] + p[3] * u[3]
  local cx = { u[2] * p[3] - u[3] * p[2], u[3] * p[1] - u[1] * p[3], u[1] * p[2] - u[2] * p[1] }
  return { p[1] * c + cx[1] * s + u[1] * d * (1 - c), p[2] * c + cx[2] * s + u[2] * d * (1 - c),
    p[3] * c + cx[3] * s + u[3] * d * (1 - c) }
end

return function(scene)
  scene:section('Exponentials of 90 degree rotations', { source = 1234 })
  scene:clear()
  local mat = C.get_matrix_exponential({ { '0', '-1' }, { '1', '0' } })
  mat[2]:set_color(m.TEAL)
  mat:scale(0.5)
  local eit = m.Tex('e^', '{it}')
  eit[2]:set_color(m.RED)
  local quat = m.VGroup(m.Tex('e^{(ai + bj + ck)t}'), m.Tex('(a^2 + b^2 + c^2 = 1)', { font_size = 24 }))
  quat:arrange(m.DOWN, m.SMALL_BUFF, m.LEFT)
  local pauli = m.Tex('e^{i \\sigma_x t}, \\quad', 'e^{i \\sigma_y t}, \\quad', 'e^{i \\sigma_z t}')
  pauli[1]:set_color(m.RED)
  pauli[2]:set_color(m.GREEN)
  pauli[3]:set_color(m.BLUE)
  local exps = m.VGroup(mat, eit, quat, pauli)
  exps:arrange(m.DOWN, 1.2, { aligned_edge = m.LEFT })
  local labels = m.VGroup(m.TexText('$90^\\circ$ rotation matrix'), m.TexText('Imaginary numbers'),
    m.TexText('Quaternions'), m.TexText('Pauli matrices'))
  for i, label in ipairs(labels.submobjects) do
    label:scale(0.75)
    label:next_to(exps[i], m.LEFT, m.LARGE_BUFF, m.DOWN)
    label:align_to(labels[1], m.LEFT)
  end
  m.VGroup(exps, labels):to_edge(m.LEFT)
  for i = 1, 4 do
    scene:play(m.FadeIn(exps[i]), m.FadeIn(labels[i]))
  end
  scene:wait(5)

  -- RotationIn3dPlane
  scene:section('Rotation in a plane of 3D space', { source = 1248 })
  scene:clear()
  -- The view: theta -40 degrees, phi 70 degrees, frame twice the height.
  local theta, phi, zoom = -40 * m.DEGREES, 70 * m.DEGREES, 0.5
  local function project(p)
    local x = p[1] * cos(-theta - math.pi / 2) - p[2] * sin(-theta - math.pi / 2)
    local y = p[1] * sin(-theta - math.pi / 2) + p[2] * cos(-theta - math.pi / 2)
    local z = p[3]
    local yy = y * cos(phi) + z * sin(phi)
    return m.vec(x * zoom, yy * zoom, 0)
  end
  -- The tilted plane: 30 degrees about x, then 20 degrees about y.
  local function tilt(p)
    p = rotate(p, { 1, 0, 0 }, 30 * m.DEGREES)
    return rotate(p, { 0, 1, 0 }, 20 * m.DEGREES)
  end
  local axes = m.VGroup()
  for _, d in ipairs({ { 1, 0, 0 }, { 0, 1, 0 }, { 0, 0, 1 } }) do
    local len = d[3] == 1 and 4 or 7
    axes:add(m.Line(project({ -len * d[1], -len * d[2], -len * d[3] }), project({ len * d[1], len * d[2], len * d[3] }),
      { stroke_width = 2 }))
  end
  local corners = {}
  for _, c in ipairs({ { -7, -7 }, { 7, -7 }, { 7, 7 }, { -7, 7 } }) do
    local q = project(tilt({ c[1], c[2], 0 }))
    corners[#corners + 1] = q
  end
  local plane = m.Polygon(corners[1], corners[2], corners[3], corners[4], { fill_color = m.GREY_C, fill_opacity = 0.5,
    stroke_width = 0 })
  local radius = 3
  local angle = m.ValueTracker(0)
  local v_angle = m.ValueTracker(0)
  local function in_plane(r, a) return project(tilt({ r * cos(a), r * sin(a), 0 })) end
  local p_vect = m.always_redraw(function()
    return m.Arrow(project({ 0, 0, 0 }), in_plane(radius, angle:get_value()), { buff = 0, color = m.BLUE })
  end)
  local v_shift = m.ValueTracker(0)
  local v_vect = m.always_redraw(function()
    local a = angle:get_value()
    local va = v_angle:get_value()
    local base = in_plane(radius * v_shift:get_value(), a)
    local tip = base + (in_plane(radius, a + va) - project({ 0, 0, 0 }))
    local color = m.interpolate_color(m.BLUE, m.RED, va / (math.pi / 2))
    return m.Arrow(base, tip, { buff = 0, color = color })
  end)
  local grid = m.always_redraw(function()
    local g = m.VGroup()
    local a = angle:get_value()
    for k = -5, 5 do
      g:add(m.Line(project(tilt({ k * cos(a) - (-5) * sin(a), k * sin(a) + (-5) * cos(a), 0 })),
        project(tilt({ k * cos(a) - 5 * sin(a), k * sin(a) + 5 * cos(a), 0 })), { color = m.BLUE_D, stroke_width = 1 }))
      g:add(m.Line(project(tilt({ -5 * cos(a) - k * sin(a), -5 * sin(a) + k * cos(a), 0 })),
        project(tilt({ 5 * cos(a) - k * sin(a), 5 * sin(a) + k * cos(a), 0 })), { color = m.BLUE_D, stroke_width = 1 }))
    end
    return g
  end)
  local circle_pts = {}
  for i = 0, 64 do
    local q = in_plane(radius, 2 * math.pi * i / 64)
    circle_pts[#circle_pts + 1] = { q[1], q[2], 0 }
  end
  local circle = m.VMobject(circle_pts, { stroke_width = 2 })
  local randy = m.Randolph({ height = 1.2 })
  randy:move_to(in_plane(1.5, math.pi / 4))
  scene:add(axes)
  scene:play(m.FadeIn(plane), m.FadeIn(randy))
  scene:add(p_vect)
  scene:play(m.GrowArrow(m.Arrow(project({ 0, 0, 0 }), in_plane(radius, 0), { buff = 0, color = m.BLUE })))
  scene:wait(2)
  scene:add(v_vect)
  scene:play(m.ChangeValue(v_angle, math.pi / 2, { run_time = 2 }),
    m.Rotate(randy, math.pi / 2, { about_point = project({ 0, 0, 0 }), run_time = 2 }))
  scene:wait(3)
  scene:play(m.ChangeValue(v_shift, 1), m.FadeOut(randy))
  scene:add(grid)
  scene:play(m.FadeIn(circle), m.ChangeValue(angle, 2 * math.pi, { run_time = 10, rate_func = m.linear }))
end
