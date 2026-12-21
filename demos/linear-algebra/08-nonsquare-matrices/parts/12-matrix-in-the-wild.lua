-- MatrixInTheWild: a 3x2 matrix met in the wild maps 2D to 3D; a 2x3 one
-- has three basis vectors landing on two coordinates each. The thought
-- bubble is a green screen in the video (a 3D clip played inside); here it
-- names the map instead.
--
-- Adapted from 3Blue1Brown's "Nonsquare matrices as transformations between
-- dimensions" (_2016/eola/footnote2.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('A 3x2 matrix in the wild', { source = 137 })
  scene:clear()
  C.flat(scene)
  local randy = m.Randolph({ color = m.PINK })
  randy:look(m.LEFT)
  randy:to_corner(m.DL)
  local matrix = m.Matrix({ { 3, 1 }, { 4, 1 }, { 5, 9 } })
  matrix:next_to(randy, m.RIGHT, m.LARGE_BUFF, m.DOWN)
  -- The green screen showed the output plane in 3D: a tilted teal sheet
  -- with bright grid lines and the moved i-hat and j-hat.
  local function P(x, y) return m.vec(1.0 * x - 0.45 * y, 0.35 * x + 0.55 * y, 0) end
  local inside = m.VGroup(m.Polygon(P(-2, -2), P(2, -2), P(2, 2), P(-2, 2),
    { stroke_width = 0, fill_color = 0x5A8288, fill_opacity = 0.85 }))
  for k = -2, 2 do
    inside:add(m.Line(P(k, -2), P(k, 2), { color = m.BLUE_B, stroke_width = 2 }))
    inside:add(m.Line(P(-2, k), P(2, k), { color = m.BLUE_B, stroke_width = 2 }))
  end
  inside:add(m.Arrow(P(0, 0), P(1, 0), { buff = 0, color = m.X_COLOR, stroke_width = 4 }))
  inside:add(m.Arrow(P(0, 0), P(0, 1), { buff = 0, color = m.Y_COLOR, stroke_width = 4 }))
  inside:set_height(1.1)
  inside:scale(1.5)
  -- The stand-in's bubble opens up and to the left, so the group sits
  -- lower left instead of manim's upper left.
  local bubble = randy:get_bubble(inside, { kind = 'thought' })
  m.VGroup(randy, bubble, matrix):to_edge(m.LEFT, m.MED_SMALL_BUFF)

  scene:add(randy)
  scene:play(m.Write(matrix))
  scene:play(randy:animate():look(m.RIGHT), { run_time = 0.5 })
  scene:play(m.ApplyMethod(randy, function(r) r:change_mode('sassy') end))
  scene:play(m.Blink(randy))
  scene:play(m.Create(bubble), m.ApplyMethod(randy, function(r) r:change_mode('pondering') end))
  scene:wait()
  for _ = 1, 3 do
    scene:play(m.Blink(randy))
    scene:wait(2)
  end

  scene:section('A 2x3 matrix', { source = 157 })
  local new_matrix = m.Matrix({ { 3, 1, 4 }, { 1, 5, 9 } })
  new_matrix:move_to(matrix, m.UL)
  -- The labels beside it must fit in the frame: the stand-in's bubble put
  -- the group further right than manim's, so it moves left as it changes.
  local probe = m.TexText('2 coordinates for', '\\\\ each landing spots')
  local overflow = new_matrix:get_right()[1] + 0.6 + probe:get_width() - (m.FRAME_X_RADIUS - 0.3)
  local shift = m.LEFT * math.max(0, overflow)
  new_matrix:shift(shift)
  scene:play(m.Transform(matrix, new_matrix), m.FadeOut(bubble), randy:animate():shift(shift))
  scene:remove(matrix)
  matrix = new_matrix
  scene:add(matrix)
  scene:play(randy:animate():look(m.DR), { run_time = 0.5 })
  scene:play(m.ApplyMethod(randy, function(r) r:change_mode('confused') end))
  scene:wait()
  scene:play(m.Blink(randy))
  scene:wait()

  scene:section('Three basis vectors', { source = 163 })
  local top_brace = m.Brace(matrix, m.UP)
  local top_words = m.TexText('3', ' basis', ' vectors')
  top_words[1]:set_color(m.GREEN)
  top_words[2]:set_color(m.RED)
  top_words[3]:set_color(m.BLUE)
  top_words:next_to(top_brace, m.UP, m.SMALL_BUFF)
  local side_brace = m.Brace(matrix, m.RIGHT)
  local side_words = m.TexText('2 coordinates for', '\\\\ each landing spots', { color = m.YELLOW })
  side_words:next_to(side_brace, m.RIGHT, m.SMALL_BUFF)
  local colored = matrix:copy():set_column_colors(m.X_COLOR, m.Y_COLOR, m.Z_COLOR)
  scene:play(m.GrowFromCenter(top_brace), m.Write(top_words), m.Transform(matrix, colored))
  scene:play(m.ApplyMethod(randy, function(r) r:change_mode('happy') end))

  scene:section('Two coordinates for each landing spot', { source = 170 })
  scene:play(m.GrowFromCenter(side_brace), m.Write(side_words, { run_time = 2 }))
  scene:play(m.Blink(randy))
  scene:wait()
end
