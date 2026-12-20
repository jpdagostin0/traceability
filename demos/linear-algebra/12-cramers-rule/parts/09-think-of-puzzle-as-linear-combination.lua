-- ThinkOfPuzzleAsLinearCombination: the output as x times the first column
-- plus y times the second, and the scaled columns adding up to it.
--
-- Adapted from 3Blue1Brown's "Cramer's rule, explained geometrically"
-- (_2018/cramer.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local S = require 'parts.system'

local function rearrange_equation_as_linear_combination(scene, st)
  local system = st.matrix_system
  local corner_rect = st.corner_rect
  local matrix, input_vect, equals, output_vect = system[1], system[2], system[3], system[4]
  local columns = { C.column(matrix, 1), C.column(matrix, 2) }
  local column_arrays = m.VGroup()
  for i = 1, 2 do
    local entries = {}
    for r, e in ipairs(columns[i].submobjects) do entries[r] = { e:copy() } end
    local array = m.MobjectMatrix(entries)
    array:match_height(output_vect)
    column_arrays:add(array)
  end
  local x, y = input_vect.mob_matrix[1][1], input_vect.mob_matrix[2][1]
  local movers = { x, y, equals, output_vect }
  for _, mover in ipairs(movers) do mover:generate_target() end
  local plus = m.Tex('+')
  local new_system = m.VGroup(x.target, column_arrays[1], plus, y.target, column_arrays[2], equals.target,
    output_vect.target)
  new_system:arrange(m.RIGHT, m.SMALL_BUFF)
  new_system:move_to(matrix:get_left(), m.LEFT)
  new_system:set_z_index(101)

  corner_rect:generate_target()
  local left = corner_rect:get_left()
  corner_rect.target:stretch_to_fit_width(new_system:get_width() + m.MED_LARGE_BUFF)
  corner_rect.target:move_to(left, m.LEFT)

  scene:forget(corner_rect, system)
  local arc = { path_arc = 90 * m.DEGREES }
  scene:play(
    m.MoveToTarget(corner_rect),
    m.FadeOut(input_vect.brackets),
    m.ReplacementTransform(matrix.brackets, column_arrays[1].brackets, arc),
    m.ReplacementTransform(matrix.brackets:copy(), column_arrays[2].brackets, arc),
    m.ReplacementTransform(columns[1], column_arrays[1].elements, arc),
    m.ReplacementTransform(columns[2], column_arrays[2].elements, arc),
    m.Write(plus, { rate_func = m.squish_rate_func(m.smooth, 0.5, 1) }),
    m.MoveToTarget(x, arc), m.MoveToTarget(y, arc), m.MoveToTarget(equals, arc), m.MoveToTarget(output_vect, arc),
    { run_time = 2 }
  )
  scene:add_foreground_mobject(corner_rect, new_system)
  scene:wait()
end

local function show_linear_combination_of_vectors(scene, st)
  local basis_vectors = scene.basis_vectors
  local input_vect = C.solve2(st.matrix, st.output_vect)
  local ends = {}
  for i = 1, 2 do
    local basis = basis_vectors[i]
    local ghost = basis:copy()
    ghost:set_color(m.interpolate_color(basis:get_color(), m.BLACK, 0.5))
    scene:add_foreground_mobjects(ghost, basis)
    ends[i] = basis:get_end()
  end
  local function lines_for(e1, e2)
    return m.VGroup(m.DashedLine(e2, e2 + e1), m.DashedLine(e1, e1 + e2))
  end
  local dashed_lines = lines_for(ends[1], ends[2])
  dashed_lines:set_z_index(100)
  scene:play(m.LaggedStartMap(m.ShowCreation, dashed_lines, { lag_ratio = 0.7 }))
  local current = { ends[1], ends[2] }
  for i = 1, 2 do
    local basis = basis_vectors[i]
    local from, to = current[i], ends[i] * input_vect[i]
    local group = m.VGroup(basis, dashed_lines)
    local other = current[3 - i]
    scene:play(m.UpdateFromAlphaFunc(group, function(g, a)
      local e = from + (to - from) * m.smooth(a)
      g[1]:become(m.Vector(e, { color = basis:get_color(), stroke_width = basis.stroke_width }))
      local e1, e2 = e, other
      if i == 2 then e1, e2 = other, e end
      g[2]:become(lines_for(e1, e2))
    end, { run_time = 2, rate_func = m.linear }))
    current[i] = to
  end
  scene:wait()
end

return function(scene)
  scene:section('A linear combination', { source = 139 })
  local st = S.fast_forward(scene, { output_vect = { -4, -2 } })
  rearrange_equation_as_linear_combination(scene, st)
  show_linear_combination_of_vectors(scene, st)
end
