-- CodingMathyAnimation: the class is empty in the source (the video shows
-- footage of animation code here); a titled card stands in for it.
--
-- Adapted from 3Blue1Brown's "Vectors" (_2016/eola/chapter1.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Coding mathy animations', { source = 552 })
  scene:clear()
  -- The video shows screen footage: code typed on the left, its animation
  -- in a yellow frame on the right. A still of both stands in.
  local code = m.VGroup()
  for i, line in ipairs({ 'plane = NumberPlane()', 'pi_creature = PiCreature(color = PINK)',
    'plane.prepare_for_nonlinear_transformation()', 'plane.add(pi_creature)', 'def homotopy(x, y, z, t):',
    '    norm = np.' }) do
    -- Math-mode \\_ between \\texttt runs (text mode has no underscore).
    local runs = {}
    for run in (line .. '_'):gmatch('([^_]*)_') do runs[#runs + 1] = '\\texttt{' .. run .. '}' end
    local text = m.Tex(table.concat(runs, '\\_'))
    text:scale(0.3)
    text:move_to(m.LEFT * 6.7 + m.UP * (2.1 - 0.22 * i), m.LEFT)
    code:add(text)
  end
  local screen = m.Rectangle({ width = 7.6, height = 4.3, color = m.YELLOW })
  screen:move_to(m.RIGHT * 2.8 + m.DOWN * 0.4)
  local plane = m.NumberPlane({ x_range = { -8, 8, 1 }, y_range = { -4, 4, 1 } })
  plane:scale(0.47):move_to(screen)
  local randy = m.Randolph({ color = m.PINK }):set_height(0.8)
  randy:move_to(screen:get_center() + m.RIGHT * 0.4 + m.UP * 0.35)
  local card = m.VGroup(plane, randy, screen, code)
  scene:play(m.FadeIn(card))
  scene:wait(13)
  scene:play(m.FadeOut(card))
end
