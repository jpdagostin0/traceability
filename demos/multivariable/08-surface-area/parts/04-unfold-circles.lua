-- UnfoldCircles: the unwrapped label, 2 pi R times 2R = 4 pi R^2, and four
-- circles of radius R unrolled into triangles that tile it.
--
-- Adapted from 3Blue1Brown's "But why is a sphere's surface area four times
-- its shadow?" (_2018/sphere_area.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local U = require 'parts.unfold'

local TAU = 2 * math.pi
local RADIUS = 1.0

local F = {}

--- show_rectangle_with_formula; returns the state add_four_circles needs.
function F.show_rectangle_with_formula(scene)
  local R = RADIUS
  local rect = m.Rectangle({ width = TAU * R, height = 2 * R })
  rect:set_fill(m.BLUE_E, 1)
  rect:set_stroke(nil, 0)
  local p0, p1, p2 = rect:get_corner(m.DL), rect:get_corner(m.UL), rect:get_corner(m.UR)
  local h_line = m.Line(p0, p1):set_stroke(m.RED, 3)
  local w_line = m.Line(p1, p2):set_stroke(m.YELLOW, 3)
  local two_R = m.Tex('2', 'R')
  two_R:next_to(h_line, m.LEFT)
  local two_pi_R = m.Tex('2', '\\pi', 'R')
  two_pi_R:next_to(w_line, m.UP)

  local pre_area_label = m.Tex('2\\cdot', '2', '\\pi', 'R', '\\cdot R')
  local area_label = m.Tex('4', '\\pi', 'R^2')
  for _, label in ipairs({ area_label, pre_area_label }) do
    label:next_to(rect:get_center(), m.UP, m.SMALL_BUFF)
  end

  local st = { rect = rect, area_label = area_label }
  st.rect_group = m.VGroup(rect, h_line, w_line, two_R, two_pi_R, area_label)

  scene:add(rect, h_line, w_line, two_R, two_pi_R)
  scene:play(
    m.TransformFromCopy(two_R[1], pre_area_label[1]),
    m.TransformFromCopy(two_R[2], pre_area_label[5]),
    m.TransformFromCopy(two_pi_R, m.VGroup(pre_area_label[2], pre_area_label[3], pre_area_label[4]))
  )
  scene:wait()
  scene:play(
    m.ReplacementTransform(m.VGroup(pre_area_label[1], pre_area_label[2]), area_label[1]),
    m.ReplacementTransform(pre_area_label[3], area_label[2]),
    m.ReplacementTransform(m.VGroup(pre_area_label[4], pre_area_label[5]), area_label[3])
  )
  scene:wait()
  scene:play(st.rect_group:animate():to_corner(m.UL, m.MED_SMALL_BUFF))
  return st
end

function F.add_four_circles(scene, st)
  local rect_group = st.rect_group
  local radius = RADIUS

  local radii_lines = m.VGroup()
  for _ = 1, 4 do radii_lines:add(m.Line(radius * m.UP, m.ORIGIN):set_stroke(m.WHITE, 2)) end
  radii_lines:arrange_in_grid({ rows = 2, cols = 2, buff = 1.3 })
  m.VGroup(radii_lines[3], radii_lines[4]):shift(m.RIGHT)
  radii_lines:next_to(rect_group, m.DOWN, 1.3)
  local R_labels = m.VGroup()
  for _, line in ipairs(radii_lines.submobjects) do
    R_labels:add(m.Tex('R'):next_to(line, m.LEFT, m.SMALL_BUFF))
  end

  local unwrap_factor_tracker = m.ValueTracker(0)
  local function get_circle(line)
    return m.always_redraw(function()
      return U.get_unwrapped_circle(radius, unwrap_factor_tracker:get_value(), line:get_top())
    end)
  end
  local circles = m.VGroup()
  local circle_copies = m.VGroup()
  for _, line in ipairs(radii_lines.submobjects) do
    circles:add(get_circle(line))
    circle_copies:add(U.get_unwrapped_circle(radius, 0, line:get_top()))
  end

  scene:play(
    m.LaggedStartMap(m.Write, circle_copies, { lag_ratio = 0.7, run_time = 2 }),
    m.LaggedStartMap(m.Write, R_labels, { run_time = 2 }),
    m.LaggedStartMap(m.Create, radii_lines, { run_time = 2 })
  )
  scene:remove(circle_copies)
  scene:add(circles, radii_lines, R_labels)
  scene:wait()
  local left = m.VGroup(radii_lines[1], radii_lines[2], R_labels[1], R_labels[2])
  local left_target = left:copy():to_edge(m.LEFT, 1.0)
  scene:play(
    m.VGroup(radii_lines[3], radii_lines[4]):animate():shift(2.9 * m.RIGHT),
    m.VGroup(R_labels[3], R_labels[4]):animate():shift(2.9 * m.RIGHT),
    left:animate():shift(left_target:get_center() - left:get_center())
  )
  scene:play(m.ChangeValue(unwrap_factor_tracker, 1, { run_time = 2 }))
  scene:wait()

  -- Move triangles
  local triangles = m.VGroup()
  for _, line in ipairs(radii_lines.submobjects) do
    local triangle = U.get_unwrapped_circle(radius, 1, line:get_top())
    local border = m.Polygon(triangle:get_corner(m.DL), triangle:get_corner(m.UL), triangle:get_corner(m.DR))
    border:set_stroke(m.WHITE, 1)
    triangle:add(border)
    triangles:add(triangle)
  end
  local rect = st.rect
  for i, triangle in ipairs(triangles.submobjects) do
    triangle:generate_target()
    if i % 2 == 0 then triangle.target:rotate(math.pi) end
    triangle.target:move_to(rect, i <= 2 and m.UP or m.DOWN)
  end

  if st.revert_before_triangles then scene:revert_to_original_skipping_status() end
  scene:play(m.FadeIn(triangles))
  scene:remove(circles)
  scene:add(triangles:copy(), triangles, st.area_label)
  scene:play(m.MoveToTarget(triangles[1]))
  scene:wait()
  scene:play(m.LaggedStartMap(m.MoveToTarget, triangles, { lag_ratio = 0.3, run_time = 2 }))
  scene:wait()
  st.triangles = triangles
end

F.RADIUS = RADIUS

--- Plays the class (or replays it without taking time when `skip`).
function F.run(scene)
  scene:section('2 pi R times 2R', { source = 120 })
  scene:clear()
  C.flat_camera(scene)
  local st = F.show_rectangle_with_formula(scene)
  scene:section('Four circles unwrapped', { source = 124 })
  F.add_four_circles(scene, st)
  scene:wait(6)
  return st
end

return F
