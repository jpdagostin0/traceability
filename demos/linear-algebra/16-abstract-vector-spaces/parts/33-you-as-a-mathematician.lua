-- YouAsAMathematician: you, the mathematician, wonder whether eigenvalues make sense for functions.
--
-- Adapted from 3Blue1Brown's "Abstract vector spaces"
-- (_2016/eola/chapter11.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local unpack = unpack or table.unpack

local function get_content()
  local v = C.vec_tex('v')
  local eigen_equation = m.Tex('A', v, '=', '\\lambda', v)
  local v_ne_zero = m.Tex(v, '\\ne \\vec{\\textbf{0}}')
  local det_equation = m.Tex('\\det(A-', '\\lambda', 'I)=0')
  local arrow = m.Tex('\\Rightarrow')
  eigen_equation[2]:set_color(m.YELLOW)
  eigen_equation[5]:set_color(m.YELLOW)
  eigen_equation[4]:set_color(m.MAROON_B)
  v_ne_zero[1]:set_color(m.YELLOW)
  det_equation[2]:set_color(m.MAROON_B)
  local lhs = m.VGroup(eigen_equation, v_ne_zero)
  lhs:arrange(m.DOWN)
  local group = m.VGroup(lhs, arrow, det_equation)
  group:arrange(m.RIGHT, m.MED_SMALL_BUFF)
  return group
end

return function(scene)
  scene:section('You as a mathematician', { source = 717 })
  scene:clear()
  local mathy = C.Mathematician()
  mathy:to_corner(m.DL)
  local words = m.TexText('You as a mathematician')
  words:shift(m.UP * 2)
  local arrow = m.Arrow(words:get_bottom(), mathy:get_corner(m.UR))
  local equations = get_content()
  local bubble = mathy:get_bubble(equations)

  scene:add(mathy)
  scene:play(m.Write(words, { run_time = 2 }))
  mathy:change_mode('wave_1')
  scene:play(m.Create(arrow))
  scene:play(m.Blink(mathy))
  scene:wait()
  mathy:change_mode('pondering')
  scene:play(m.FadeOut(words), m.FadeOut(arrow), m.Create(bubble.shape))
  scene:play(m.Write(equations))
  scene:play(m.Blink(mathy))
  scene:wait()

  local question = m.TexText('Does this make any sense \\\\ for functions too?')
  question:move_to(bubble.content)
  question:set_width(math.min(question:get_width(), bubble.shape:get_width() * 0.7))
  local eq_target = equations:copy()
  eq_target:next_to(mathy.eyes, m.RIGHT, 2 * m.LARGE_BUFF)
  eq_target:shift(m.DOWN * 0.5)
  mathy:change_mode('confused')
  scene:play(m.Transform(equations, eq_target), mathy:animate():look(m.RIGHT), m.Write(question))
  scene:wait()
  scene:play(m.Blink(mathy))
end
