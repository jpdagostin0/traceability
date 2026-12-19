-- Why should a vector of partial derivatives point in the direction of
-- steepest ascent? Not obvious yet: it takes the directional derivative,
-- the next video.
--
-- No source class: built from the captions in the manim style of the
-- video's other scenes (ShowGradient's vector of partials).
-- Adapted from 3Blue1Brown's multivariable calculus lessons for Khan
-- Academy ("Gradient and graphs"). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Why the partials?', { source = 341 })
  scene:clear()
  C.flat_camera(scene)

  local lhs = m.Tex('\\nabla f', '=')
  local vector = m.Matrix({ { 'x' }, { 'y' } }, {
    v_buff = 1,
    element_to_mobject = function(v) return m.Tex('\\partial f / \\partial', v) end,
  })
  vector:get_entries()[1][2]:set_color(C.X_COLOR)
  vector:get_entries()[2][2]:set_color(C.Y_COLOR)
  local gradient = m.VGroup(lhs, vector)
  gradient:arrange(m.RIGHT, m.SMALL_BUFF)
  gradient:scale(1.2)
  local steepest = m.VGroup(
    m.TexText('Direction of', { font_size = 44, color = m.YELLOW }),
    m.TexText('steepest ascent', { font_size = 44, color = m.YELLOW })
  )
  steepest:arrange(m.DOWN, m.SMALL_BUFF)
  local arrow = m.Arrow(m.LEFT, m.RIGHT, { color = m.WHITE })
  local q = m.Tex('?', { font_size = 72, color = m.YELLOW })
  local row = m.VGroup(gradient, arrow, steepest)
  row:arrange(m.DOWN, m.MED_LARGE_BUFF)
  arrow:rotate(-math.pi / 2)
  row:move_to(m.UP * 0.4)
  q:next_to(arrow, m.RIGHT)

  scene:play(m.FadeIn(gradient))
  scene:wait(1)
  scene:play(m.FadeIn(steepest, { shift = m.UP * 0.3 }))
  scene:play(m.GrowArrow(arrow), m.Write(q))
  scene:wait(8)

  -- 5:52, "ultimately it will", but it is not obvious at first.
  scene:section('Not obvious at first', { source = 352 })
  scene:play(m.Indicate(q, { scale_factor = 1.5 }))
  scene:wait(10)

  -- 6:04, it takes the directional derivative.
  scene:section('Next: the directional derivative', { source = 364 })
  local next_up = m.TexText('Next: the directional derivative', { font_size = 40 })
  next_up:to_edge(m.DOWN, 0.8)
  scene:play(m.Write(next_up), { run_time = 1.5 })
  scene:wait(3)
end
