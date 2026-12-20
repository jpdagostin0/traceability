-- ShowGradient: the gradient as an operator, nabla f(x, y) = the vector of
-- the partial derivatives df/dx and df/dy, each lit up in turn.
--
-- Ported from _2017/gradient.py (ShowGradient) of github.com/3b1b/videos;
-- the opening lines (f and the word "operator") follow the captions.
-- Adapted from 3Blue1Brown's multivariable calculus lessons for Khan
-- Academy ("Gradient and graphs"). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('The gradient operator', { source = 27 })
  scene:clear()
  C.flat_camera(scene)

  local func = m.Tex('f(', 'x', ',', 'y', ')', '=', 'x^', '2', '+', 'y^', '2', { font_size = 48 })
  func[2]:set_color(C.X_COLOR)
  func[7]:set_color(C.X_COLOR)
  func[4]:set_color(C.Y_COLOR)
  func[10]:set_color(C.Y_COLOR)
  func:to_edge(m.UP, 0.6)
  local operator = m.Text('operator: function $\\to$ function', { font_size = 34, color = m.GREY_A })
  operator:next_to(func, m.DOWN, m.MED_LARGE_BUFF)
  scene:play(m.FadeIn(func))
  scene:play(m.Write(operator))
  scene:wait(2)

  local lhs = m.Tex('\\nabla f(', 'x', ',', 'y', ')=')
  lhs[2]:set_color(C.X_COLOR)
  lhs[4]:set_color(C.Y_COLOR)
  local vector = m.Matrix({ { 'x' }, { 'y' } }, {
    v_buff = 1,
    element_to_mobject = function(v) return m.Tex('\\partial f / \\partial', v) end,
  })
  local gradient = m.VGroup(lhs, vector)
  gradient:arrange(m.RIGHT, m.SMALL_BUFF)
  gradient:scale(1.5)
  gradient:shift(m.DOWN * 0.6)

  local partials = vector:get_entries()
  local background_rects = m.VGroup()
  local colors = { C.X_COLOR, C.Y_COLOR }
  for k = 1, 2 do
    local partial = partials[k]
    partial[2]:set_color(colors[k])
    partial.rect = m.SurroundingRectangle(partial, { buff = m.MED_SMALL_BUFF })
    partial.rect:set_stroke(nil, 0)
    partial.rect:set_fill(colors[k], 0.5)
    background_rects:add(partial.rect:copy())
  end
  background_rects:set_fill(nil, 0.1)
  partials:set_fill(nil, 0)

  -- 0:33, the upside-down triangle; 0:37, a vector-valued function of x, y.
  scene:play(
    m.LaggedStartMap(m.FadeIn, gradient),
    m.LaggedStartMap(m.FadeIn, background_rects, { rate_func = m.squish_rate_func(m.smooth, 0.5, 1) }),
    { run_time = 2 }
  )
  scene:wait()

  -- 0:43, its two components are the partial derivatives.
  scene:section('Components: the partial derivatives', { source = 43 })
  for k = 1, 2 do
    local partial = partials[k]
    scene:play(m.DrawBorderThenFill(partial.rect))
    scene:wait()
    scene:play(m.FadeOut(partial.rect))
  end
  scene:wait()
  for k = 1, 2 do
    local partial = partials[k]
    partial:set_fill(nil, 1)
    scene:play(m.Write(partial))
    scene:wait()
  end
  scene:play(m.FadeOut(operator))
end
