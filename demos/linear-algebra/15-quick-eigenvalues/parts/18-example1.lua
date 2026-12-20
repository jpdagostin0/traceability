-- Example1: [[3, 1], [4, 1]] straight to 2 +- sqrt(5): m = 2 from the
-- diagonal, p = 3 - 4 = -1 from the determinant.
--
-- Adapted from 3Blue1Brown's "A quick trick for computing eigenvalues"
-- (_2021/quick_eigen.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'Example: [[3, 1], [4, 1]]', 291)
  local staging = m.TeacherStudents(scene)
  local teacher, students = staging.teacher, staging:get_students()
  local all = { students[1], students[2], students[3], teacher }
  scene:add(staging:get_pi_creatures())
  local mat = m.IntegerMatrix({ { 3, 1 }, { 4, 1 } })
  mat:set_column_colors(C.COL_COLORS[1], C.COL_COLORS[2])
  mat:move_to(staging:get_hold_up_spot(), m.DOWN)
  scene:play(teacher:animate():change('raise_right_hand', mat), m.FadeIn(mat:get_brackets(), { shift = m.UP }))
  C.play(scene, m.Write(mat:get_entries(), { lag_ratio = 0.1, run_time = 2 }),
    C.change_students(staging, { 'pondering', 'pondering', 'thinking' }, mat))
  scene:wait()

  local bubble = m.ThoughtBubble(m.Tex('\\phantom{\\begin{matrix}a & b & c & d & e \\\\ a \\\\ a\\end{matrix}}'),
    { at = students[3]:get_corner(m.UR) + m.vec(-0.2, 0.1, 0), direction = m.LEFT })
  scene:play(students[3]:animate():change('tease', bubble), m.Write(bubble))
  scene:wait(3)

  scene:section('Start writing the formula', { source = 298 })
  local shift_vect = 5 * m.LEFT
  local arrow = m.Vector(0.75 * m.RIGHT)
  arrow:next_to(mat, m.RIGHT)
  local two = C.tc(C.MEAN_COLOR, '2')
  local formula = m.Tex(C.L1 .. ', \\, ' .. C.L2 .. ' =', two, '\\pm \\sqrt{\\,', two, '^2 -',
    C.tc(C.PROD_COLOR, '(-1)'), '}')
  formula:next_to(arrow, m.RIGHT)
  m.VGroup(formula, arrow):shift(shift_vect)
  local twos = m.VGroup(formula[2], formula[4])
  local min1 = formula[6]
  local m_rects = m.VGroup(C.part_rect(formula[2], '2', { buff = 0, color = C.MEAN_COLOR }),
    C.part_rect(formula[4], '2', { buff = 0, color = C.MEAN_COLOR }))
  local p_rect = C.part_rect(min1, '(-1)', { buff = 0, color = C.PROD_COLOR })
  local visible = m.VGroup(formula[1], formula[3], formula[5], formula[7])
  scene:remove(bubble)
  C.play(scene, m.FadeOut(bubble), mat:animate():shift(shift_vect), m.FadeIn(arrow, { shift = shift_vect }),
    m.FadeIn(visible), m.FadeIn(m_rects), m.FadeIn(p_rect),
    C.change_students(staging, { 'pondering', 'pondering', 'pondering' }, m.ORIGIN))
  C.play(scene, teacher:animate():change('tease', formula), C.look(students, formula))
  scene:wait()

  scene:section('The mean is 2', { source = 312 })
  local m_eq = C.row({ C.M, '=', two })
  m_eq:next_to(mat, m.UP, m.LARGE_BUFF)
  local diag_rects = C.get_diag_rects(mat, C.MEAN_COLOR)
  C.play(scene, m.Write(m.VGroup(m_eq[1], m_eq[2])), C.look(all, m_eq))
  C.play(scene, m.ShowCreation(diag_rects), teacher:animate():change('tease', diag_rects), C.look(students, diag_rects))
  scene:wait()
  C.play(scene, m.FadeTransform(diag_rects[1]:copy(), m_eq[3]), m.FadeTransform(diag_rects[2]:copy(), m_eq[3]:copy()),
    C.look(all, m_eq[3]))
  scene:wait(2)
  for i = 1, 2 do
    C.play(scene, m.TransformFromCopy(m_eq[3], twos[i]), m.FadeOut(m_rects[i]),
      teacher:animate():change('raise_right_hand', twos), C.look(students, twos, 'thinking'))
  end
  scene:wait()

  scene:section('The product is 3 - 4 = -1', { source = 323 })
  local P = function(s) return C.tc(C.COL_COLORS[1], s) end
  local prod_eq = C.row({ C.P, '=', P('3'), '-', P('4'), '=', '-1' })
  prod_eq:next_to(mat, m.UP, m.LARGE_BUFF)
  prod_eq:align_to(mat:get_center(), m.LEFT)
  C.play(scene, m_eq:animate():scale(0.7):next_to(mat, m.LEFT):to_edge(m.LEFT), m.FadeIn(prod_eq[1]),
    m.FadeOut(diag_rects), teacher:animate():change('happy'),
    C.change_students(staging, { 'erm', 'hesitant', 'thinking' }, prod_eq))
  scene:play(C.det_path_anim(mat, 1))
  local e = mat:get_entries()
  scene:play(m.FadeIn(prod_eq[2]), m.FadeTransform(e[1]:copy(), prod_eq[3]), m.FadeTransform(e[4]:copy(), prod_eq[3]:copy()),
    m.VFadeInThenOut(C.get_diag_rects(mat, m.YELLOW)), teacher:animate():change('coin_flip_1'))
  scene:play(m.FadeIn(prod_eq[4]), m.FadeTransform(e[2]:copy(), prod_eq[5]), m.FadeTransform(e[3]:copy(), prod_eq[5]:copy()),
    m.VFadeInThenOut(C.get_diag_rects(mat, m.YELLOW, true)))
  scene:wait()
  C.play(scene, m.Write(m.VGroup(prod_eq[6], prod_eq[7])),
    C.change_students(staging, { 'tease', 'tease', 'happy' }, prod_eq:get_right()))
  C.play(scene, m.FadeOut(p_rect), m.FadeTransform(prod_eq[7]:copy(), min1),
    teacher:animate():change('raise_left_hand', min1), C.look(students, min1))
  scene:wait()
  scene:play(prod_eq:animate():scale(0.7):next_to(m_eq, m.UP):to_edge(m.LEFT))
  scene:wait(2)

  scene:section('2 plus or minus the root of 5', { source = 334 })
  local rhs = m.Tex(two .. '\\pm\\sqrt{5}')
  local rest = m.VGroup(formula[2], formula[3], formula[4], formula[5], formula[6], formula[7])
  rhs:move_to(formula[2], m.LEFT)
  scene:play(teacher:animate():change('tease', rhs), m.TransformFromCopy(rest, rhs), rest:animate():shift(m.UP))
  scene:wait()
end
