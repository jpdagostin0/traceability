-- Antiderivative's helpers (chapter8.py), shared with FindAntiderivative:
-- a function and its derivative side by side, the arcs between them and
-- their labels, and the PiCreatureScene's creature.
--
-- Adapted from 3Blue1Brown's "Integration and the fundamental theorem of
-- calculus" (_2017/eoc/chapter8.py of github.com/3b1b/videos). CC BY-NC-SA
-- 4.0, see demos/LICENSE.
local m = require 'manim'
local V = require 'parts.velocity'

local A = {}

function A.get_functions(left_tex, right_tex)
  local left = m.Tex(left_tex):shift(m.LEFT * 2):set_color(V.DISTANCE_COLOR)
  local right = m.Tex(right_tex):shift(m.RIGHT * 2):set_color(V.VELOCITY_COLOR)
  local result = m.VGroup(left, right)
  result:shift(m.UP)
  return result
end

function A.get_arcs(functions)
  local f1, f2 = functions[1], functions[2]
  local top_line = m.Line(f1:get_corner(m.UR), f2:get_corner(m.UL))
  local bottom_line = m.Line(f1:get_corner(m.DR), f2:get_corner(m.DL))
  local top_arc = m.Arc({ start_angle = 5 * math.pi / 6, angle = -2 * math.pi / 3 })
  local bottom_arc = top_arc:copy()
  bottom_arc:rotate(math.pi)
  top_arc:set_width(top_line:get_width())
  bottom_arc:set_width(top_line:get_width())
  top_arc:add_tip()
  bottom_arc:add_tip()
  top_arc:next_to(top_line, m.UP)
  bottom_arc:next_to(bottom_line, m.DOWN)
  bottom_arc:set_color(m.MAROON_B)
  return m.VGroup(top_arc, bottom_arc)
end

function A.get_arc_labels(arcs)
  local derivative = m.TexText('Derivative'):next_to(arcs[1], m.UP)
  local antiderivative = m.TexText("``Antiderivative''"):next_to(arcs[2], m.DOWN)
  antiderivative:set_color(m.MAROON_B)
  return m.VGroup(derivative, antiderivative)
end

--- The pi creature of a PiCreatureScene: Mortimer in the lower right, as
--- the video shows it.
function A.pi_creature()
  return m.Mortimer({ height = 2.8 }):to_corner(m.DR)
end

return A
