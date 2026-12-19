-- Shared pieces of the chapter's scenes: the 2016 colours, bold vector
-- symbols, rows of separate TeX pieces, LinearSystemTransformationScene and
-- cutaways.
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (_2016/eola/chapter6.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local C = {}

-- eola's X_COLOR, Y_COLOR, Z_COLOR.
C.X, C.Y, C.Z = m.GREEN_C, m.RED_C, m.BLUE_D

--- `\\vec{\\textbf{s}}`.
function C.vec(s) return '\\vec{\\textbf{' .. s .. '}}' end

--- A row of separate Tex mobjects (each its own box, so braces and moves
--- fit them), bottoms aligned; `=`, `+` and `-` sit on the maths axis.
function C.row(strings, opts)
  opts = opts or {}
  local g = m.VGroup()
  for _, s in ipairs(strings) do g:add(m.Tex(s, { font_size = opts.font_size })) end
  g:arrange(m.RIGHT, opts.buff or 0.1, { aligned_edge = m.DOWN })
  local k = (opts.font_size or 48) / 48
  for i, s in ipairs(strings) do
    if s == '=' or s == '+' or s == '-' then g[i]:shift(m.UP * 0.08 * k) end
  end
  return g
end

--- LinearSystemTransformationScene.setup: a LinearTransformationScene
--- with `A x = v` at the top (x pink, v yellow) on a backing, in front.
--- Returns the equation and its pieces A, x, v.
function C.linear_system(scene, opts)
  scene:setup_linear_transformation(opts)
  local equation = C.row({ 'A', C.vec('x'), '=', C.vec('v') })
  equation:scale(1.5)
  equation:next_to(m.ORIGIN, m.LEFT):to_edge(m.UP)
  local A, x, v = equation[1], equation[2], equation[4]
  x:set_color(m.PINK)
  v:set_color(m.YELLOW)
  equation:add_background_rectangle()
  scene:add_foreground_mobject(equation)
  return equation, A, x, v
end

--- A teacher and three students (TeacherStudentsScene) on a cleared scene.
function C.teacher_students(scene)
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  return staging
end

--- A short scene cut into a longer one: `f()` plays on a cleared screen,
--- then what was on screen before comes back.
function C.cutaway(scene, f)
  local saved = {}
  for i, mob in ipairs(scene.mobjects) do saved[i] = mob end
  scene:clear()
  f()
  scene:clear()
  scene:add(unpack(saved))
end

return C
