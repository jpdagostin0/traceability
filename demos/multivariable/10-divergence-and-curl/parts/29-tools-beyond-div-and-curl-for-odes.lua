-- ToolsBeyondDivAndCurlForODEs: div and curl on one side, analysing the
-- Jacobian on the other, both drawing on flow-based intuitions. A
-- PiCreatureScene with a stand-in pi creature.
--
-- Adapted from 3Blue1Brown's "Divergence and curl" (_2018/div_curl.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Tools beyond div and curl', { source = 601 })
  scene:clear()
  local morty = m.Mortimer({ color = m.GREY_BROWN })
  morty:to_edge(m.DOWN)
  scene:add(morty)
  local div_curl = m.TexText('div \\\\', 'curl')
  div_curl[1]:set_color(m.BLUE)
  div_curl[2]:set_color(m.YELLOW)
  div_curl:next_to(morty:get_corner(m.UL), m.UP, m.MED_LARGE_BUFF)
  local jacobian = m.TexText('Analyze the \\\\ Jacobian')
  jacobian:set_color(m.GREEN)
  jacobian:next_to(morty:get_corner(m.UR), m.UP, m.MED_LARGE_BUFF)
  local flow_intuitions = m.TexText('Flow-based intuitions')
  flow_intuitions:next_to(m.VGroup(div_curl, jacobian), m.UP, 1.5)
  local arrow1 = m.Arrow(div_curl:get_top(), flow_intuitions:get_bottom())
  local arrow2 = m.Arrow(flow_intuitions:get_bottom(), jacobian:get_top())

  scene:play(m.FadeInFromDown(div_curl), morty:animate():change_mode('raise_left_hand'))
  scene:wait()
  scene:play(m.FadeInFromDown(jacobian), morty:animate():change_mode('raise_right_hand'))
  scene:wait()
  local start = flow_intuitions:copy():fade(1):move_to(div_curl)
  scene:play(m.ReplacementTransform(start, flow_intuitions), m.GrowArrow(arrow1),
    morty:animate():change_mode('pondering'))
  scene:wait(0.5)
  scene:play(m.GrowArrow(arrow2))
  scene:wait()
end
