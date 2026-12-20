-- MoreShakesperianRomeoJuliet: from the rotation field to x' = y, y' = x,
-- where the lovers feed off each other: from the upper right half they
-- both run off to infinity, from the other half to the opposite extreme.
--
-- Adapted from 3Blue1Brown's "How (and why) to raise e to the power of a
-- matrix | DE6" (_2021/matrix_exp.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local L = require 'parts.lovers'

local cosh, sinh = math.cosh, math.sinh

return function(scene)
  scene:section('A more Shakespearean pair', { source = 1425 })
  scene:clear()
  -- Add plane/vector field
  local plane = m.NumberPlane({ x_range = { -5, 5 }, y_range = { -5, 5 }, faded_line_ratio = 0, height = 5, width = 5 })
  plane:to_corner(m.DL)
  scene:add(plane)
  local unit = plane.x_axis:get_unit_size()
  local origin = plane:c2p(0, 0)
  local function field_of(func)
    return m.VectorField(function(p)
      local x, y = (p[1] - origin[1]) / unit, (p[2] - origin[2]) / unit
      local dx, dy = func(x, y)
      return m.vec(dx * unit, dy * unit, 0)
    end, { x_min = origin[1] - 5 * unit, x_max = origin[1] + 5 * unit, y_min = origin[2] - 5 * unit,
      y_max = origin[2] + 5 * unit, delta_x = unit, delta_y = unit, max_magnitude = 8 * unit,
      length_func = function(n) return 0.9 * m.sigmoid(n) end, vector_config = { stroke_width = 2 } })
  end
  local rot_field = field_of(function(x, y) return -y, x end)
  local hyp_field = field_of(function(x, y) return y, x end)

  -- Put differential equation above it
  local eq1 = C.get_2d_equation({ { '0', '-1' }, { '+1', '0' } })
  local eq2 = C.get_2d_equation({ { '0', '+1' }, { '+1', '0' } })
  eq1:to_corner(m.UL)
  eq2:to_corner(m.UL)
  local m1, m2 = eq1[4], eq2[4]
  scene:add(eq1)
  scene:play(m.FadeIn(rot_field))
  scene:wait()

  -- Add Romeo and Juliet: the state point drives their love.
  local lovers = L.get_romeo_and_juliet()
  local romeo, juliet = lovers[1], lovers[2]
  lovers:set_height(2)
  lovers:arrange(m.LEFT, 0.5)
  lovers:to_corner(m.DR, 1.5)
  local px, py = m.ValueTracker(5), m.ValueTracker(5)
  juliet.get_love = function() return px:get_value() end
  romeo.get_love = function() return py:get_value() end
  local scales = m.VGroup(L.get_love_scale(romeo, m.RIGHT, 'y', m.BLUE_D), L.get_love_scale(juliet, m.LEFT, 'x', m.BLUE_B))
  local names = L.get_name_labels(lovers)
  local ps_point = m.always_redraw(function()
    return m.Dot(plane:c2p(px:get_value(), py:get_value()), { color = m.BLUE_B })
  end)
  scene:add(romeo, juliet, L.heart_eyes(romeo), L.heart_eyes(juliet), names)
  for _, sc in ipairs(scales.submobjects) do scene:add(sc.number_line, sc.dot, sc.label) end
  scene:add(ps_point)
  scene:wait()

  -- Transition to alternate field
  scene:section('Each feeds the other', { source = 1431 })
  scene:play(m.FadeOut(rot_field), m.FadeIn(hyp_field), m.FadeOut(m1, { shift = m.UP }), m.FadeIn(m2, { shift = m.UP }),
    m.FadeOut(m.VGroup(eq1[1], eq1[2], eq1[3], eq1[5])), m.FadeIn(m.VGroup(eq2[1], eq2[2], eq2[3], eq2[5])))
  scene:wait()
  local last_rect
  for _, row in ipairs(m2:get_rows().submobjects) do
    local rect = m.SurroundingRectangle(row)
    if last_rect then scene:play(m.FadeIn(rect), m.FadeOut(last_rect)) else scene:play(m.FadeIn(rect)) end
    scene:wait()
    last_rect = rect
  end
  scene:play(m.FadeOut(last_rect))
  scene:section('The field is M times v', { source = 1439 })
  scene:play(m.ShowIncreasingSubsets(hyp_field, { run_time = 6 }))

  -- Show flow: (x, y)(t) = (cosh t x0 + sinh t y0, sinh t x0 + cosh t y0).
  local function flow_line(x0, y0)
    local pts = {}
    for i = 0, 80 do
      local t = 4 * i / 80
      local p = plane:c2p(cosh(t) * x0 + sinh(t) * y0, sinh(t) * x0 + cosh(t) * y0)
      if math.abs(p[1] - origin[1]) > 5.5 * unit or math.abs(p[2] - origin[2]) > 5.5 * unit then break end
      pts[#pts + 1] = { p[1], p[2], 0 }
    end
    return m.VMobject(pts, { color = m.WHITE, stroke_width = 3 })
  end
  local function move_along(x0, y0, run_time)
    local line = flow_line(x0, y0)
    local t_end = 0
    for i = 0, 80 do
      local t = 4 * i / 80
      local x, y = cosh(t) * x0 + sinh(t) * y0, sinh(t) * x0 + cosh(t) * y0
      if math.abs(x) > 5.5 or math.abs(y) > 5.5 then break end
      t_end = t
    end
    px:set_value(x0)
    py:set_value(y0)
    scene:play(m.UpdateFromAlphaFunc(m.VGroup(px, py), function(c, a)
      local t = t_end * a
      c[1]:set_value(cosh(t) * x0 + sinh(t) * y0)
      c[2]:set_value(sinh(t) * x0 + cosh(t) * y0)
    end), m.ShowCreation(line), { run_time = run_time or 8, rate_func = m.linear })
    return line
  end
  local low, high = m.VGroup(), m.VGroup()
  for _, v in ipairs(hyp_field.submobjects) do
    local s = v:get_start()
    local sum = (s[1] - origin[1]) / unit + (s[2] - origin[2]) / unit
    if sum < -1e-6 then low:add(v) elseif sum > 1e-6 then high:add(v) end
  end
  scene:section('Off to infinity together', { source = 1454 })
  low:set_opacity(0.1)
  scene:wait()
  local line1 = move_along(4, -3)
  scene:wait()
  scene:section('The other half', { source = 1470 })
  scene:remove(line1)
  low:set_opacity(1)
  high:set_opacity(0.1)
  move_along(-4, 3, 7)
  scene:wait()
end
