-- ShowZeroDeterminantCase's helpers, shared with NonZeroDeterminantCase.
--
-- Adapted from 3Blue1Brown's "Cramer's rule, explained geometrically"
-- (_2018/cramer.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local Z = {}

--- add_equation: "A x = v" in the corner.
function Z.add_equation(scene, scale)
  local equation = m.Tex('A', '\\vec{\\textbf{x}}', '=', '\\vec{\\textbf{v}}')
  equation:scale(scale or 1.25)
  equation[2]:set_color(C.INPUT_COLOR)
  equation[4]:set_color(C.OUTPUT_COLOR)
  equation:add_background_rectangle()
  equation:to_corner(m.UL)
  scene:add_foreground_mobject(equation)
  return equation
end

--- show_det_equation: "det(A) = 0" (or the given symbol) under it.
function Z.show_det_equation(scene, equation, symbol, scale)
  local det_equation = m.Tex('\\det(', 'A', ')', symbol, '0')
  det_equation:scale(scale or 1.25)
  det_equation:next_to(equation, m.DOWN, m.MED_LARGE_BUFF, m.LEFT)
  local det_rect = m.BackgroundRectangle(det_equation)
  det_rect:set_z_index(100)
  det_equation:set_z_index(101)
  scene:play(
    m.FadeIn(det_rect),
    m.Write(det_equation[1]),
    m.ReplacementTransform(equation:get_part_by_tex('A'):copy(), det_equation[2]),
    m.Write(m.VGroup(det_equation[3], det_equation[4], det_equation[5]))
  )
  scene:add_foreground_mobject(det_rect, det_equation)
end

return Z
