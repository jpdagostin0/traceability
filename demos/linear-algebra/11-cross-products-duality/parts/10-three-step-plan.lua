-- ThreeStepPlan: define a 3d-to-1d linear transformation in terms of v
-- and w, find its dual vector, show that it is v x w; the transformation
-- links the determinant computation and the geometry.
--
-- Adapted from 3Blue1Brown's "Cross products in the light of linear
-- transformations" (_2016/eola/chapter8p2.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('The plan', { source = 186 })
  scene:clear()
  local title = m.TexText('The plan')
  title:set_color(m.YELLOW):to_edge(m.UP)
  local h_line = m.Line(m.LEFT * m.FRAME_X_RADIUS, m.RIGHT * m.FRAME_X_RADIUS)
  h_line:next_to(title, m.DOWN)
  local v_text = '$' .. C.vect_tex('v') .. '$'
  local w_text = '$' .. C.vect_tex('w') .. '$'
  local cross_text = '$' .. C.vect_tex('v') .. '\\times' .. C.vect_tex('w') .. '$'
  local opts = { arg_separator = ' ' }
  local steps = {
    m.TexText('1. Define a 3d-to-1d', 'linear', 'transformation', 'in terms of', v_text, 'and', w_text, opts),
    m.TexText('2. Find its', 'dual vector', opts),
    m.TexText('3. Show that this dual is', cross_text, opts),
  }
  local linear, transformation = steps[1][2], steps[1][3]
  steps[1][5]:set_color(C.V_COLOR)
  steps[1][7]:set_color(C.W_COLOR)
  steps[2][2]:set_color_by_gradient(m.BLUE, m.YELLOW)
  steps[3][2]:set_color(C.P_COLOR)
  local group = m.VGroup(steps[1], steps[2], steps[3])
  for _, s in ipairs(steps) do s:arrange(m.RIGHT, 0.15) end
  group:arrange(m.DOWN, m.LARGE_BUFF)
  for _, s in ipairs(steps) do s:set_x(group:get_left()[1] + s:get_width() / 2) end
  if group:get_width() > 13 then group:set_width(13) end
  group:next_to(h_line, m.DOWN, m.MED_SMALL_BUFF)

  scene:add(title)
  scene:play(m.Create(h_line))
  local times = { 193, 203, 208 }
  for n, step in ipairs(steps) do
    scene:section('Step ' .. n, { source = times[n] })
    scene:play(m.Write(step, { run_time = 2 }))
    scene:wait()
  end

  scene:section('Computation and geometry', { source = 213 })
  local linear_transformation = m.TexText('Linear', 'transformation', opts)
  linear_transformation:next_to(h_line, m.DOWN, m.MED_SMALL_BUFF)
  local det = C.get_det()
  local rect = C.screen_rect(3.5)
  local left_right_arrow = m.Tex('\\Leftrightarrow')
  left_right_arrow:shift(m.DOWN)
  det:next_to(left_right_arrow, m.LEFT)
  rect:next_to(left_right_arrow, m.RIGHT)
  steps[1]:remove(linear, transformation)
  scene:play(
    m.Transform(m.VGroup(linear, transformation), linear_transformation),
    m.FadeOut(steps[1]), m.FadeOut(steps[2]), m.FadeOut(steps[3])
  )
  scene:wait()
  scene:play(m.Write(left_right_arrow))
  scene:play(m.Write(det))
  scene:play(m.Create(rect))
  -- The rectangle held the 3D render of the parallelepiped.
  local box = m.VGroup(
    m.Polygon(m.vec(-1, -0.8, 0), m.vec(0.6, -1, 0), m.vec(1.2, 0.1, 0), m.vec(-0.4, 0.3, 0),
      { color = m.BLUE, fill_color = m.BLUE, fill_opacity = 0.4, stroke_width = 2 }),
    m.Polygon(m.vec(-1, -0.8, 0), m.vec(-0.4, 0.3, 0), m.vec(-0.1, 1.3, 0), m.vec(-0.7, 0.2, 0),
      { color = m.YELLOW_E, fill_color = m.YELLOW_E, fill_opacity = 0.25, stroke_width = 2 }),
    m.Polygon(m.vec(-0.7, 0.2, 0), m.vec(0.9, 0, 0), m.vec(1.5, 1.1, 0), m.vec(-0.1, 1.3, 0),
      { color = m.YELLOW_E, fill_color = m.YELLOW_E, fill_opacity = 0.25, stroke_width = 2 })
  )
  box:scale(0.9):move_to(rect)
  scene:play(m.FadeIn(box))
  scene:wait(3)
end
