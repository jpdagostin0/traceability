-- TakePartialDerivatives: the partial derivatives of f(x, y) = x^2 + y^2.
-- d/dx treats y as a constant (2x + 0), d/dy treats x as one (0 + 2y).
--
-- Ported from _2017/gradient.py (TakePartialDerivatives) of
-- github.com/3b1b/videos, with this video's function x^2 + y^2 in place of
-- e^{-x^2 + cos 2y} (the boxes, "Treat as a constant" arrows and the
-- fade-down swap from d/dx to d/dy are the original's). Terms are separate
-- Tex mobjects so the boxes fit each one.
-- Adapted from 3Blue1Brown's multivariable calculus lessons for Khan
-- Academy ("Gradient and graphs"). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local function colored(color, ...)
  local t = m.Tex(...)
  t[1]:set_color(color)
  return t
end

--- d f / d <var> = <a> + <b>, terms as separate mobjects.
local function partial_row(var, color, a, b)
  local lhs = m.Tex('{\\partial f', '\\over', '\\partial', var .. '}', { display = true })
  lhs[4]:set_color(color)
  local row = m.VGroup(lhs, m.Tex('='), a, m.Tex('+'), b)
  row:arrange(m.RIGHT, m.MED_SMALL_BUFF)
  return row
end

return function(scene)
  scene:section('Taking the partial derivatives', { source = 58 })
  scene:clear()
  C.flat_camera(scene)

  local head = m.Tex('f(', 'x', ',', 'y', ')', '=')
  head[2]:set_color(C.X_COLOR)
  head[4]:set_color(C.Y_COLOR)
  local x_term = colored(C.X_COLOR, 'x^', '2')
  local y_term = colored(C.Y_COLOR, 'y^', '2')
  local func_tex = m.VGroup(head, x_term, m.Tex('+'), y_term)
  func_tex:arrange(m.RIGHT, m.MED_SMALL_BUFF)

  local partial_x = partial_row('x', C.X_COLOR, m.Tex('2', 'x'), m.Tex('0'))
  partial_x[3][2]:set_color(C.X_COLOR)
  local partial_y = partial_row('y', C.Y_COLOR, m.Tex('0'), m.Tex('2', 'y'))
  partial_y[5][2]:set_color(C.Y_COLOR)
  for _, mob in ipairs({ func_tex, partial_x, partial_y }) do mob:scale(1.5) end

  func_tex:move_to(m.UP * 2 + m.LEFT * 0.5)
  for _, partial in ipairs({ partial_x, partial_y }) do
    partial:next_to(func_tex, m.DOWN, m.LARGE_BUFF)
    partial:shift(m.RIGHT * (func_tex[2]:get_center()[1] - partial[3]:get_center()[1]))
  end

  local function marks(term)
    local rect = m.SurroundingRectangle(term, { buff = 0.5 * m.SMALL_BUFF })
    local arrow = m.Vector(m.DOWN * 0.5):next_to(rect, m.UP, m.SMALL_BUFF)
    return rect, arrow
  end
  local x_rect, x_arrow = marks(x_term)
  local y_rect, y_arrow = marks(y_term)
  local treat_as_constant = m.TexText('Treat as a constant')
  treat_as_constant:next_to(y_arrow, m.UP)

  -- Start to show partial_x
  scene:play(m.FadeInFromDown(func_tex))
  scene:wait()
  scene:section('d/dx: x is the variable', { source = 61 })
  scene:play(
    m.ReplacementTransform(head[1]:copy(), partial_x[1]),
    m.Write(partial_x[2])
  )
  scene:wait(2)

  -- "You look like a variable to me": x^2 becomes 2x.
  local var_rect = m.SurroundingRectangle(x_term, { buff = 0.5 * m.SMALL_BUFF, color = m.GREEN })
  scene:play(m.Create(var_rect))
  scene:wait(2)
  scene:play(m.ReplacementTransform(x_term:copy(), partial_x[3], { path_arc = -math.pi / 2 }))
  scene:wait(3)

  -- Label y as constant: its derivative is 0.
  scene:section('y is a constant: 0', { source = 75 })
  scene:play(m.FadeOut(var_rect), m.Create(y_rect))
  scene:play(m.GrowArrow(y_arrow), m.Write(treat_as_constant))
  scene:wait()
  scene:play(m.ReplacementTransform(y_term:copy(), partial_x[5], { path_arc = -math.pi / 2 }), m.FadeIn(partial_x[4]))
  scene:wait(2)

  -- Swap out partial_x for partial_y
  scene:section('d/dy: things reverse', { source = 82 })
  scene:play(
    m.FadeOutAndShift(partial_x, m.DOWN),
    m.FadeOut(y_rect), m.FadeOut(y_arrow), m.FadeOut(treat_as_constant)
  )
  scene:play(m.FadeInFromDown(m.VGroup(partial_y[1], partial_y[2])))
  scene:wait()

  treat_as_constant:next_to(x_arrow, m.UP, m.SMALL_BUFF)
  scene:play(m.Create(x_rect), m.GrowArrow(x_arrow), m.Write(treat_as_constant))
  scene:play(m.ReplacementTransform(x_term:copy(), partial_y[3], { path_arc = -math.pi / 2 }))
  scene:wait(2)

  -- "Ah, you look like a variable": y^2 becomes 2y.
  scene:section('y is the variable: 2y', { source = 90 })
  local y_var_rect = m.SurroundingRectangle(y_term, { buff = 0.5 * m.SMALL_BUFF, color = m.GREEN })
  scene:play(m.Create(y_var_rect))
  scene:play(m.ReplacementTransform(y_term:copy(), partial_y[5], { path_arc = -math.pi / 2 }), m.FadeIn(partial_y[4]))
  scene:wait()
  scene:play(m.FadeOut(m.VGroup(x_rect, x_arrow, treat_as_constant, y_var_rect)))
end
