-- NonLinearFailsDotTest: f(x, y) = x^2 - y^2 spaces the dots unevenly.
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local P = require 'parts.two-d-to-1d'

return function(scene)
  scene:section('A nonlinear function fails the test', { source = 312 })
  local lts = P.setup(scene)
  local line = lts.number_line
  local offset, vect = m.LEFT + m.DOWN, 2 * m.RIGHT + m.UP
  local dots = m.VGroup()
  for k = 0, 17 do
    dots:add(m.Dot(offset + vect * (-2 + 5 * k / 17), { radius = 0.075 }))
  end
  dots:set_color_by_gradient(m.YELLOW_B, m.YELLOW_C)
  local function func(p)
    p = m.tovec(p)
    return m.RIGHT * (p[1] * p[1] - p[2] * p[2])
  end
  local new_dots = m.VGroup()
  for _, dot in ipairs(dots.submobjects) do
    new_dots:add(m.Dot(func(dot:get_center()), { color = dot:get_color(), radius = 0.075 }))
  end
  local words = m.TexText('Line of dots', 'do not', 'remain evenly spaced', { arg_separator = ' ' })
  words:set_color_by_tex('do not', m.RED)
  words:next_to(line, m.UP, m.MED_SMALL_BUFF)
  local equation = m.Tex('f\\left(\\begin{bmatrix} x \\\\ y \\end{bmatrix}\\right) = x^2 - y^2')
  equation:add_background_rectangle()
  equation:to_corner(m.UL)
  lts:add_foreground_mobject(equation)

  scene:play(m.Write(dots))
  lts:apply_nonlinear_transformation(func, { added_anims = { m.Transform(dots, new_dots) } })
  scene:play(m.Write(words))
  scene:wait()
end
