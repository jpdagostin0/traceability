-- MathematicalWild: a linear transformation to the number line met in
-- the wild has a dual vector (stand-in pi creature).
--
-- Adapted from 3Blue1Brown's "Cross products in the light of linear
-- transformations" (_2016/eola/chapter8p2.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('In the mathematical wild', { source = 166 })
  scene:clear()
  local title = m.TexText('In the mathematical wild')
  title:to_edge(m.UP)
  scene:add(title)
  local randy = m.Randolph()
  randy:shift(m.DOWN)
  local content = m.TexText('Some linear \\\\ transformation \\\\ to the number line')
  content:set_color(m.BLUE)
  local bubble = m.ThoughtBubble(content)
  -- manim's ThoughtBubble(width = 5, height = 4) shrinks what it holds to fit.
  if bubble:get_width() > 5 then bubble:set_width(5) end
  bubble:next_to(randy:get_corner(m.UR), m.RIGHT)
  local vector = m.Vector({ 1, 2 }, { color = m.YELLOW }) -- 2016 Vector() was YELLOW
  vector:move_to(randy:get_corner(m.UL), m.DL)
  local dual_words = m.TexText('Dual vector')
  dual_words:set_color_by_gradient(m.BLUE, m.YELLOW)
  dual_words:next_to(vector, m.LEFT)

  scene:add(randy)
  scene:play(m.Blink(randy))
  scene:play(m.FadeIn(bubble))
  randy:change_mode('sassy')
  scene:play(m.Blink(randy))
  scene:wait()
  scene:play(m.ApplyMethod(randy, function(r) r:look(m.UL) end))
  randy:change_mode('raise_right_hand')
  scene:play(m.Create(vector))
  scene:section('Dual vector', { source = 175 })
  scene:play(m.Write(dual_words))
  scene:play(m.Blink(randy))
  scene:wait()
end
