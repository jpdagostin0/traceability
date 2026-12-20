-- UnwrappedCircleLogic: a circle unrolled ring by ring into a triangle;
-- each ring of radius r becomes a segment 2 pi r long, so the ends make a
-- line, not a curve. The video cuts to EoCWrapper (the calculus series)
-- along the way, and ends on UnfoldCircles' four triangles filling the
-- unwrapped cylinder.
--
-- Adapted from 3Blue1Brown's "But why is a sphere's surface area four times
-- its shadow?" (_2018/sphere_area.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local U = require 'parts.unfold'
local F = require 'parts.04-unfold-circles'

local RADIUS = 1.25

local function eoc_wrapper(scene)
  local title = m.TexText('Essence of calculus')
  title:scale(1.5)
  title:to_edge(m.UP)
  local rect = m.ScreenRectangle({ height = 6 })
  rect:next_to(title, m.DOWN)
  scene:add(title)
  scene:play(m.Create(rect))
  scene:wait(5)
end

--- A word turned by `angle` that keeps its turn in the 3D view.
local function turned(word, angle)
  word:rotate(angle, { about_point = m.ORIGIN })
  for _, leaf in ipairs(word:family_leaves()) do leaf.billboard = false end
  return word
end

return function(scene)
  scene:section('Unwrap the circles', { source = 628 })
  scene:clear()
  C.flat_camera(scene)
  local radius = RADIUS
  local unwrap_factor_tracker = m.ValueTracker(0)
  local center_tracker = m.VectorizedPoint(4.5 * m.LEFT)
  local highlight_prop_tracker = m.ValueTracker(0.5)
  local function get_highlight_prop() return highlight_prop_tracker:get_value() end
  local function get_r() return radius * get_highlight_prop() end

  local function highlighted(unwrap, center)
    local result = U.get_unwrapped_circle(radius, unwrap, center)
    U.get_submob_from_prop(result, get_highlight_prop()):set_stroke(m.YELLOW, 2)
    return result
  end
  local unwrapped_circle = m.always_redraw(function()
    return highlighted(unwrap_factor_tracker:get_value(), center_tracker:get_center())
  end)
  local circle = U.get_unwrapped_circle(radius, 0, 4.5 * m.LEFT)
  local R_line = m.Line(circle:get_center(), circle:get_bottom())
  R_line:set_stroke(m.WHITE, 2)
  local R_label = m.Tex('R')
  R_label:next_to(R_line, m.LEFT)
  local circle_group = m.VGroup(circle, R_line, R_label)
  local tri_R_line = m.always_redraw(function()
    return m.Line(m.ORIGIN, radius * m.DOWN):shift(center_tracker:get_center())
  end)

  -- Unwrap
  scene:play(m.FadeInFromDown(circle_group))
  scene:add(circle_group, unwrapped_circle, tri_R_line, R_label)
  circle_group:set_stroke(nil, nil, 0.5)
  scene:play(m.ChangeValue(unwrap_factor_tracker, 1, { run_time = 2 }))
  scene:wait(4)

  scene:section('The calculus series', { source = 638 })
  C.cutaway(scene, eoc_wrapper)

  scene:section('Rings become slices', { source = 645 })
  local destination = circle:get_right() + (radius + m.MED_SMALL_BUFF) * m.RIGHT
  scene:play(center_tracker:animate():move_to(destination), circle_group:animate():set_stroke(nil, nil, 1))
  scene:wait()

  -- Change radius
  local circle_center = circle:get_center()
  local live_circle = m.always_redraw(function() return highlighted(0, circle_center) end)
  local r_line = m.always_redraw(function()
    return m.Line(m.ORIGIN, get_r() * m.DOWN, { stroke_width = 2, stroke_color = m.WHITE }):shift(circle_center)
  end)
  local r_label = m.always_redraw(function()
    return m.Tex('r'):next_to(circle_center + 0.5 * get_r() * m.DOWN, m.LEFT, m.SMALL_BUFF)
  end)
  local two_pi_r_label = m.always_redraw(function()
    local ring = U.get_ring(radius, U.ring_index(get_highlight_prop()), unwrap_factor_tracker:get_value(),
      center_tracker:get_center())
    return m.Tex('2\\pi r'):next_to(ring, m.DOWN, m.SMALL_BUFF)
  end)
  scene:remove(circle)
  scene:add(live_circle)
  scene:play(m.FadeOut(R_line), m.FadeOut(R_label), m.FadeIn(r_line), m.FadeIn(r_label), m.FadeInFromDown(two_pi_r_label))
  for _, prop in ipairs({ 0.2, 0.8, 0.5 }) do
    scene:play(m.ChangeValue(highlight_prop_tracker, prop, { run_time = 2 }))
  end
  scene:wait(8)

  -- Show line
  scene:section('A line, not a curve', { source = 663 })
  local tri = U.get_unwrapped_circle(radius, 1, destination)
  local ul, dr, dl = tri:get_corner(m.UL), tri:get_corner(m.DR), tri:get_corner(m.DL)
  local line = m.Line(ul, dr)
  line:set_color(m.PINK)
  local angle = line:get_angle()
  local line_word = m.TexText('Line')
  line_word:next_to(m.ORIGIN, m.UP, m.SMALL_BUFF)
  turned(line_word, angle)
  line_word:shift(line:get_center())
  local pts = {}
  for i = 0, 32 do
    local t = i / 32
    local a, b, c = (1 - t) ^ 2, 2 * (1 - t) * t, t * t
    pts[#pts + 1] = ul * a + dl * b + dr * c
  end
  local curve = m.VMobject(pts, { color = m.PINK })
  local not_line = m.TexText('Not line')
  turned(not_line, angle / 2)
  not_line:move_to(line_word)
  not_line:shift(0.3 * m.DOWN)

  scene:play(m.Create(line), m.Write(line_word))
  scene:wait()
  scene:play(m.ChangeValue(highlight_prop_tracker, 1))
  scene:wait()
  line:save_state()
  line_word:save_state()
  scene:play(m.Transform(line, curve), m.Transform(line_word, not_line))
  scene:wait()
  scene:play(m.Restore(line), m.Restore(line_word))
  scene:wait()

  -- UnfoldCircles' ending: the four triangles fill the unwrapped label.
  scene:section('Four triangles fill the rectangle', { source = 673 })
  scene:clear()
  C.flat_camera(scene)
  scene:force_skipping()
  local st = F.show_rectangle_with_formula(scene)
  st.revert_before_triangles = true
  F.add_four_circles(scene, st)
  scene:wait(2)
end
