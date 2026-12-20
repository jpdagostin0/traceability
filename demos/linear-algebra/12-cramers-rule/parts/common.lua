-- Shared pieces of the chapter's scenes: cramer.py's colours, its
-- LinearSystem mobject, get_cramer_matrix, the system of equations written
-- out line by line, and the teacher-and-students staging.
--
-- Adapted from 3Blue1Brown's "Cramer's rule, explained geometrically"
-- (_2018/cramer.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local C = {}

C.X_COLOR, C.Y_COLOR, C.Z_COLOR = m.GREEN, m.RED, m.BLUE
C.OUTPUT_COLOR, C.INPUT_COLOR = m.YELLOW, m.MAROON_B

-- SetupSimpleSystemOfEquations' CONFIG.
C.MATRIX = { { 3, 2 }, { -1, 2 } }
C.OUTPUT = { -4, -2 }

--- A 2x2 matrix's inverse applied to `v`.
function C.solve2(a, v)
  local det = a[1][1] * a[2][2] - a[1][2] * a[2][1]
  return { (a[2][2] * v[1] - a[1][2] * v[2]) / det, (-a[2][1] * v[1] + a[1][1] * v[2]) / det }
end

--- `a` (rows first) times `v`.
function C.mul(a, v)
  local out = {}
  for i, row in ipairs(a) do
    local s = 0
    for j, x in ipairs(row) do s = s + x * v[j] end
    out[i] = s
  end
  return out
end

--- The column `j` of a matrix mobject as a VGroup of its entries.
function C.column(matrix_mob, j)
  local col = m.VGroup()
  for _, row in ipairs(matrix_mob.mob_matrix) do col:add(row[j]) end
  return col
end

--- cramer.py's LinearSystem: `matrix x = output` as Matrix mobjects
--- (`matrix_mobject`, `input_vect_mob`, `equals`, `output_vect_mob`), each
--- `opts.height` (4) tall. `opts.matrix_config` goes to the matrix.
function C.LinearSystem(matrix, output, opts)
  opts = opts or {}
  local dim = #matrix
  local matrix_mobject
  if opts.matrix_config then
    matrix_mobject = m.Matrix(matrix, opts.matrix_config)
  else
    matrix_mobject = m.IntegerMatrix(matrix)
  end
  local equals = m.Tex('='):scale(1.5)
  local chars = { 'x', 'y', 'z' }
  local input = {}
  for i = 1, dim do input[i] = chars[i] end
  local input_vect_mob = m.Matrix(input)
  local colors = { C.X_COLOR, C.Y_COLOR, C.Z_COLOR }
  for i = 1, dim do input_vect_mob.mob_matrix[i][1]:set_color(colors[i]) end
  local output_vect_mob = m.IntegerMatrix(output)
  output_vect_mob.elements:set_color(C.OUTPUT_COLOR)
  local height = opts.height or 4
  for _, mob in ipairs({ matrix_mobject, input_vect_mob, output_vect_mob }) do mob:set_height(height) end
  local system = m.VGroup(matrix_mobject, input_vect_mob, equals, output_vect_mob)
  system:arrange(m.RIGHT, m.SMALL_BUFF)
  system.matrix_mobject, system.input_vect_mob = matrix_mobject, input_vect_mob
  system.equals, system.output_vect_mob = equals, output_vect_mob
  return system
end

--- get_cramer_matrix: a copy of `matrix_mob`'s entries with column `index`
--- (1-based) replaced by copies of the output vector's entries.
function C.get_cramer_matrix(matrix_mob, output_mob, index)
  local rows = {}
  for i, row in ipairs(matrix_mob.mob_matrix) do
    rows[i] = {}
    for j, e in ipairs(row) do
      rows[i][j] = (j == index and output_mob.mob_matrix[i][1] or e):copy()
    end
  end
  local result = m.MobjectMatrix(rows)
  result:match_height(matrix_mob)
  return result
end

--- SetupSimpleSystemOfEquations.get_system: one row of separate TeX pieces
--- per equation (`3`, `x`, `+`, `2`, `y`, `=`, `-4`), the unknowns coloured,
--- the right sides yellow, rows aligned on their `=`. Fields
--- `matrix_elements`, `unknowns`, `output_vect_elements`.
function C.get_system(matrix, output)
  local n = #matrix
  local chars = {}
  if n <= 3 then
    chars = { 'x', 'y', 'z', 'w', 'v' }
  else
    for i = 1, n do chars[i] = 'x_' .. (i - 1) end
  end
  local palette = { C.X_COLOR, C.Y_COLOR, C.Z_COLOR, m.YELLOW, m.MAROON_B, m.TEAL }
  local system = m.VGroup()
  system.matrix_elements, system.unknowns, system.output_vect_elements = m.VGroup(), m.VGroup(), m.VGroup()
  for r, row in ipairs(matrix) do
    local line = m.VGroup()
    for i, a in ipairs(row) do
      local sign
      if i == #row then sign = '=' elseif row[i + 1] < 0 then sign = '-' else sign = '+' end
      local coef = m.Tex(tostring(math.abs(a)))
      local var = m.Tex(chars[i]):set_color(palette[(i - 1) % #palette + 1])
      local s = m.Tex(sign)
      line:add(coef, var, s)
      system.matrix_elements:add(coef)
      system.unknowns:add(var)
    end
    local rhs = m.Tex(tostring(output[r])):set_color(C.OUTPUT_COLOR)
    line:add(rhs)
    system.output_vect_elements:add(rhs)
    line:arrange(m.RIGHT, 0.12, { aligned_edge = m.DOWN })
    -- Signs sit on the maths axis, subscripted unknowns on the baseline.
    for k = 3, #line.submobjects - 1, 3 do line[k]:shift(m.UP * 0.07) end
    system:add(line)
  end
  -- Rows stacked 0.75 apart with their `=` signs lined up.
  local eq_x
  for r, line in ipairs(system.submobjects) do
    line:move_to(m.vec(0, -(r - 1) * (0.75 + 0.4), 0))
    local eq = line[#line.submobjects - 1]
    if not eq_x then
      eq_x = eq:get_center()[1]
    else
      line:shift(m.RIGHT * (eq_x - eq:get_center()[1]))
    end
  end
  system:center()
  return system
end

--- A teacher and three students (TeacherStudentsScene) on a cleared scene.
function C.teacher_students(scene)
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  return staging
end

--- A rectangle filling the frame in black at `opacity` (manim's
--- FullScreenFadeRectangle), three frames tall for tall reader panes.
function C.fade_rectangle(opacity)
  local r = m.Rectangle({ width = 3 * m.FRAME_WIDTH, height = 3 * m.FRAME_HEIGHT, stroke_width = 0,
    fill_color = m.BLACK, fill_opacity = opacity or 0.7 })
  return r
end

--- An animation of a copy of `mob` that leaves nothing behind (manim's
--- `remover=True`): the copy is taken out of the scene when the play ends.
function C.removing(anim)
  local finish = anim._finish
  anim._finish = function(self, scene)
    finish(self, scene)
    scene:remove(self.mobject)
  end
  return anim
end

--- Plays `anims` (a list) with `opts`.
function C.play(scene, anims, opts)
  local list = {}
  for _, a in ipairs(anims) do list[#list + 1] = a end
  if opts then list[#list + 1] = opts end
  scene:play(unpack(list))
end

return C
