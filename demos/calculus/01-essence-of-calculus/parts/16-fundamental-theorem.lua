-- FundamentalTheorem: dA / dx = x squared, the fundamental theorem of
-- calculus. The video shows the class's arrow and equation beside the area
-- under x squared from AreaUnderParabola / PlayingTowardsDADX (composited in
-- editing: the class itself shifts its arrow right for it), with the right
-- end x sliding and then nudged by dx to show the sliver dA; that picture is
-- rebuilt here at half size on the left.
--
-- Adapted from 3Blue1Brown's "The essence of calculus" (_2017/eoc/chapter1.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local P = require 'parts.parabola'

return function(scene)
  scene:section('The fundamental theorem', { source = 920 })
  scene:clear()
  -- The area picture as PlayingTowardsDADX starts, without playing it,
  -- shrunk to half size on the left as the video composites it.
  local p = P.new({ graph_origin = m.DOWN * 2.5 + m.LEFT * 6 })
  scene:force_skipping()
  P.setup_axes(scene, p)
  P.show_graph(scene, p)
  P.show_area(scene, p)
  P.ask_about_area(scene, p)
  P.show_variable_endpoint(scene, p)
  P.name_integral(scene, p)
  scene:revert_to_original_skipping_status()
  local K = 0.5
  -- Every leaf once (a mobject can sit in several of the scene's groups).
  local seen = {}
  for _, mob in ipairs(scene.mobjects) do
    for _, leaf in ipairs(mob:family_leaves()) do
      if not seen[leaf] then
        seen[leaf] = true
        leaf:scale(K, { about_point = m.ORIGIN }):shift(m.LEFT * 3.4 + m.UP * 0.1)
      end
    end
  end

  local words = m.TexText('Fundamental theorem of calculus'):to_edge(m.UP)
  local arrow = m.DoubleArrow(m.LEFT, m.RIGHT):set_color(m.YELLOW):shift(m.RIGHT * 2)
  local deriv = m.Tex('{dA', '\\over \\,', 'dx}', '=', 'x^2')
  deriv:set_color_by_tex('dA', m.GREEN)
  deriv:next_to(arrow, m.RIGHT)
  scene:play(m.Create(arrow))
  scene:wait()
  scene:play(m.Write(deriv))
  scene:wait()
  scene:play(m.Write(words))
  scene:wait()

  -- The left picture: x slides, then a nudge dx adds the sliver dA, about
  -- x squared tall.
  P.move_right_point_to(scene, p, 2, { run_time = 2 })
  P.move_right_point_to(scene, p, p.default_right_x, { run_time = 2 })
  P.nudge_x(scene, p)
  local l = P.sliver(p, p.deriv_dx)
  -- The sliver's labels at the picture's scale.
  l.dx_label:scale(K):next_to(l.dx_brace, m.DOWN, K * m.SMALL_BUFF)
  l.dA_label:scale(K):next_to(l.dA_rect, m.RIGHT, K * m.MED_LARGE_BUFF, m.UP)
  l.dA_arrow = m.Arrow(l.dA_label:get_bottom() + m.DOWN * K * m.MED_SMALL_BUFF, l.dA_rect:get_center(),
    { buff = 0, color = m.WHITE, tip_length = 0.12 })
  l.label_copy:next_to(l.side_brace, m.LEFT, K * m.SMALL_BUFF)
  scene:play(m.FadeOut(p.right_point_slider), m.FadeIn(m.VGroup(l.dx_brace, l.dx_label)))
  scene:play(m.FadeIn(l.dA_rect), m.GrowFromCenter(l.side_brace), m.FadeIn(l.label_copy))
  scene:play(m.Write(l.dA_label), m.Create(l.dA_arrow))
  scene:wait()
end
