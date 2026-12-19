-- SlopeAlongY (built from the captions; no manim source): the slope of the
-- x = -1 slice is a bit more than one, as computed; partial derivatives
-- beyond graphs (vector-valued outputs, a hundred inputs); and the same
-- rise over run for a tiny step in y. The many-inputs card follows
-- ShowSimpleMultivariableFunction (_2017/gradient.py of
-- github.com/3b1b/videos).
--
-- Adapted from 3Blue1Brown's "Partial derivatives and graphs" (Grant
-- Sanderson for Khan Academy's multivariable calculus). CC BY-NC-SA 4.0,
-- see demos/LICENSE.
local m = require 'manim'
local G = require 'parts.graph'

return function(scene)
  scene:section('A slope a bit more than one', { source = 325 })
  local card = G.hud('{\\partial f \\over \\partial y}(-1, 1) \\approx 1.54', { display = true, font_size = 34 })
  G.card_place(card)
  card:add_background_rectangle()
  scene:play(m.FadeOut(G.py_work), m.ReplacementTransform(m.VGroup(G.py_question, G.py_result), card),
    { run_time = 1.5 })
  -- Look along the x axis: y runs to the right.
  scene:move_camera({
    phi = 86 * G.DEG, theta = 0, zoom = 1.0, focus = G.p(G.X0, 0.4, 1.6), run_time = 3,
    added_anims = { G.surf:animate():set_opacity(0.25), G.mesh:animate():set_opacity(0.15),
      G.x_plane:animate():set_opacity(0.12), m.FadeOut(G.x_plane_label) },
  })
  scene:play(m.Indicate(G.y_tangent, { color = m.YELLOW, run_time = 1.5 }))
  -- The video speaks faster than the voice here: hold a little longer.
  scene:wait(4)

  scene:section('The slope of a slice', { source = 332 })
  local idea = m.TexText('Partial derivative = slope of a slice', { font_size = 32 })
  idea:to_edge(m.DOWN, 0.4)
  idea:add_background_rectangle()
  idea:fix_in_frame()
  scene:play(m.Write(idea, { run_time = 2 }))
  scene:wait(4)
  local io = m.TexText('Two inputs, one output', { font_size = 30, color = m.YELLOW })
  io:next_to(idea, m.UP, 0.2)
  io:add_background_rectangle()
  io:fix_in_frame()
  scene:play(m.FadeIn(io, { shift = m.UP * 0.3 }))
  scene:wait(2)

  -- Functions without a graph to look at.
  scene:section('When there is no graph', { source = 343 })
  local vector_valued = m.VGroup(
    m.Tex('\\vec{f}(x, y) =', { font_size = 40 }),
    m.Matrix({ { 'x^2 y' }, { '\\sin(y)' }, { 'xy' } }, { element_alignment_corner = m.ORIGIN, v_buff = 0.7 })
  )
  vector_valued:arrange(m.RIGHT, 0.2)
  vector_valued:to_edge(m.DOWN, 0.5)
  vector_valued:add_background_rectangle()
  vector_valued:fix_in_frame()
  local vv_label = m.TexText('Vector-valued output', { font_size = 30, color = m.YELLOW })
  vv_label:next_to(vector_valued, m.UP, 0.2)
  vv_label:add_background_rectangle()
  vv_label:fix_in_frame()
  scene:play(m.FadeOut(idea), m.FadeOut(io))
  scene:play(m.FadeIn(vector_valued), m.Write(vv_label), { run_time = 1.5 })
  scene:wait(2)

  local many = m.Tex('f(', 'x_1,', 'x_2,', 'x_3,', '\\dots,', 'x_{100}', ')', { font_size = 44 })
  many:to_edge(m.DOWN, 0.6)
  many:add_background_rectangle()
  many:fix_in_frame()
  local brace = m.Brace(many, m.UP)
  brace:fix_in_frame()
  local brace_text = m.TexText('100 inputs', { font_size = 30, color = m.YELLOW })
  brace_text:next_to(brace, m.UP, 0.1)
  brace_text:add_background_rectangle()
  brace_text:fix_in_frame()
  scene:play(m.FadeOut(vector_valued), m.FadeOut(vv_label))
  scene:play(m.FadeIn(many, { shift = m.UP * 0.3 }))
  scene:play(m.GrowFromCenter(brace), m.Write(brace_text))
  scene:wait(3)
  scene:play(m.FadeOut(many), m.FadeOut(brace), m.FadeOut(brace_text))

  -- The general idea, back on the graph: a tiny step in y.
  scene:section('A tiny step in y', { source = 360 })
  scene:play(m.Indicate(G.dot, { scale_factor = 1.8, run_time = 1.5 }))
  scene:wait(4)
  local h = m.ValueTracker(0.9)
  local nudge = G.nudge(false, 0.9)
  scene:play(m.ShowCreation(nudge[1]), m.Write(nudge[4]))
  scene:wait(3)
  scene:play(m.ShowCreation(nudge[2]), m.Write(nudge[5]))
  scene:play(m.ShowCreation(nudge[3]))
  scene:wait(1)
  local live = m.always_redraw(function() return G.nudge(false, h:get_value()) end)
  scene:remove(nudge)
  scene:add(live)
  scene:play(m.ChangeValue(h, 0.25, { run_time = 4 }))
  scene:play(m.Indicate(G.y_tangent, { color = m.YELLOW, run_time = 1.5 }))
  G.y_nudge = live
  G.py_card = card
end
