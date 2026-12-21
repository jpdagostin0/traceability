-- Many input-output pairs plotted as points; drawing every one of them
-- gives the surface, a three-dimensional parabola. The inputs live on the
-- xy-plane and each output is the height of the graph above its input.
-- Built from the captions (no scene code for this Khan Academy video), in
-- the manim style of parts/graph.lua.
--
-- Adapted from 3Blue1Brown's "Introduction to 3d graphs" (Grant Sanderson for Khan Academy,
-- multivariable calculus). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local G = require 'parts.graph'

local hud = G.hud

return function(scene, ctx)
  local axes, f = ctx.axes, G.f

  scene:section('Many input-output pairs', { source = 220 })
  local samples = { { -1, 1 }, { 2, 0 }, { 0, -2 }, { -1.5, -1 }, { 1.5, -1.5 }, { -2, 0.5 }, { 0.5, 1 }, { 1, -0.5 } }
  local all_lines, dots = m.VGroup(), m.VGroup()
  for _, xy in ipairs(samples) do
    local lines, dot = G.plotted_point(axes, xy[1], xy[2], f(xy[1], xy[2]), { stroke_width = 2 })
    all_lines:add(lines)
    dots:add(dot)
  end
  scene:play(m.LaggedStart(unpack((function()
    local list = {}
    for k = 1, #samples do
      list[k] = m.AnimationGroup(m.Create(all_lines[k]), m.GrowFromCenter(dots[k]), { lag_ratio = 0.6 })
    end
    list[#list + 1] = { lag_ratio = 0.4, run_time = 6 }
    return list
  end)())))
  scene:begin_ambient_camera_rotation(-0.015)
  scene:wait(4)

  scene:section('All the infinitely many pairs', { source = 241 })
  local point = ctx.point
  scene:play(m.FadeOut(all_lines), m.FadeOut(point.lines), m.FadeOut(point.label))
  local many = m.VGroup()
  local step = 0.4
  for x = -2.4, 2.4 + 1e-9, step do
    for y = -2.4, 2.4 + 1e-9, step do
      if x * x + y * y <= G.R * G.R then
        many:add(m.Dot(axes:c2p(x, y, f(x, y)), { color = m.YELLOW, radius = 0.04 }))
      end
    end
  end
  scene:play(m.LaggedStartMap(m.GrowFromCenter, many, { run_time = 3 }))
  scene:wait(1)

  scene:section('A surface', { source = 248 })
  local graph = ctx.graph
  scene:play(m.FadeIn(graph[1], { run_time = 2 }), m.Create(graph[2], { lag_ratio = 0.02, run_time = 2 }),
    m.FadeOut(many, { run_time = 2 }), m.FadeOut(dots, { run_time = 2 }))
  local name = hud(m.Text('a “3D parabola”', { font_size = 48, color = m.BLUE_B }))
  name:to_corner(m.DL)
  scene:wait(1)
  scene:play(m.Write(name))
  scene:wait(5)

  scene:section('Inputs on the xy-plane', { source = 262 })
  scene:stop_ambient_camera_rotation()
  scene:move_camera({ theta = G.VIEW.theta, run_time = 1.5, added_anims = { m.FadeOut(name) } })
  local plane = m.Surface(function(u, v) return axes:c2p(u, v, 0) end, {
    u_range = { -3, 3 }, v_range = { -3, 3 }, resolution = { 1, 1 }, color = m.GREY_B, opacity = 0.5,
  })
  local input_dot = m.Dot(axes:c2p(1, 2, 0), { color = m.GREEN })
  local input_label = m.Tex('(1, 2)', { font_size = 48, color = m.GREEN })
  input_label:move_to(axes:c2p(1.4, 2.6, -0.6))
  local plane_label = hud(m.Text('inputs: the $xy$-plane', { font_size = 46, color = m.GREEN }))
  plane_label:to_corner(m.DL)
  scene:play(m.FadeIn(plane), m.Write(plane_label))
  scene:play(m.GrowFromCenter(input_dot), m.Write(input_label))
  scene:wait(3)

  scene:section('Output as height', { source = 271 })
  -- The video's height line is red (outputs are red throughout).
  local height = m.Line(axes:c2p(1, 2, 0), axes:c2p(1, 2, 5), { color = m.RED, stroke_width = 5 })
  local output_dot = m.Dot(axes:c2p(1, 2, 5), { color = m.YELLOW })
  local height_label = hud(m.Text('output: the height', { font_size = 46, color = m.YELLOW }))
  height_label:next_to(plane_label, m.UP, m.MED_SMALL_BUFF):align_to(plane_label, m.LEFT)
  scene:play(m.Create(height, { run_time = 1.5 }), m.Write(height_label))
  scene:play(m.TransformFromCopy(input_dot, output_dot))
  scene:begin_ambient_camera_rotation(-0.03)
  scene:wait(6)
  scene:stop_ambient_camera_rotation()

  ctx.height = { plane = plane, input_dot = input_dot, input_label = input_label, line = height,
    output_dot = output_dot, labels = m.VGroup(plane_label, height_label) }
end
