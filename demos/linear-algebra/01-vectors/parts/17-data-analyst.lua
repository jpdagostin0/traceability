-- DataAnalyst: twenty pairs of numbers become twenty arrows, and their tips
-- trace a pattern (an ellipse) a table hides.
--
-- Adapted from 3Blue1Brown's "Vectors" (_2016/eola/chapter1.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Lists of numbers, seen', { source = 530 })
  scene:clear()
  local plane = m.NumberPlane({ x_range = { -10, 10, 1 }, y_range = { -8, 8, 1 } })
  local function ellipse_point(x)
    return (m.UP + m.RIGHT) * (2 * math.cos(x)) + (m.UP + m.LEFT) * math.sin(x)
  end
  local ellipse = m.ParametricCurve(ellipse_point, { color = m.PINK, t_range = { 0, 2 * math.pi } })
  local ellipse_points = {}
  for i = 0, 19 do ellipse_points[#ellipse_points + 1] = ellipse_point(2 * math.pi * i / 20) end

  -- manim's 4 x 5 Matrix of the lists, filling the frame's width.
  local string_vects = m.VGroup()
  for _, ep in ipairs(ellipse_points) do
    string_vects:add(m.Matrix({ string.format('%.02f', ep[1]), string.format('%.02f', ep[2]) }))
  end
  string_vects:arrange_in_grid({ rows = 4, cols = 5, h_buff = 0.6, v_buff = 0.3 })
  string_vects:set_width(m.FRAME_WIDTH - 0.3)
  if string_vects:get_height() > m.FRAME_HEIGHT - 0.3 then string_vects:set_height(m.FRAME_HEIGHT - 0.3) end
  string_vects:center()

  local vects = m.VGroup()
  for _, ep in ipairs(ellipse_points) do vects:add(m.Vector(ep, { color = m.YELLOW })) end

  scene:play(m.Write(string_vects))
  scene:wait(2)
  scene:play(m.FadeIn(plane), m.Transform(string_vects, vects))
  scene:remove(string_vects)
  scene:add(vects)
  scene:wait()
  scene:play(plane:animate():fade(0.7), vects:animate():set_color(m.GREY_D), m.ShowCreation(ellipse))
  scene:wait(3)
end
