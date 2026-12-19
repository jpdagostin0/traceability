-- DiscussProducts: products are a bit different; the derivative of a
-- product is not the product of the derivatives. A TeacherStudentsScene
-- with stand-in pi creatures.
--
-- Adapted from 3Blue1Brown's "Visualizing the chain rule and product rule"
-- (_2017/eoc/chapter4.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local SINE_COLOR, X_SQUARED_COLOR = m.BLUE, m.GREEN

return function(scene)
  scene:section('Products are different', { source = 251 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  local wrong_product_rule = m.Tex('\\frac{d(\\sin(x)x^2)}{dx}', '\\ne',
    '\\left(\\frac{d(\\sin(x))}{dx}\\right)', '\\left(\\frac{d(x^2)}{dx}\\right)')
  local not_equals = wrong_product_rule[2]
  wrong_product_rule[3]:set_color(SINE_COLOR)
  wrong_product_rule[4]:set_color(X_SQUARED_COLOR)
  wrong_product_rule:next_to(staging:get_teacher():get_corner(m.UL), m.UP, m.MED_LARGE_BUFF)
  wrong_product_rule:shift_onto_screen()

  staging:teacher_says('Products are a bit different', { target_mode = 'sassy' })
  scene:wait(2)
  staging:remove_bubbles()
  staging:get_teacher():change_mode('raise_right_hand')
  scene:play(m.Write(wrong_product_rule))
  scene:play(not_equals:animate():scale(1.3):set_color(m.RED))
  staging:play_student_changes({ 'pondering', 'confused', 'erm' })
  scene:wait()
  scene:play(wrong_product_rule:animate():scale(0.7):to_corner(m.UL))
  staging:teacher_says('Think about the \\\\ underlying meaning')
  staging:play_student_changes({ 'pondering', 'pondering', 'pondering' })
  scene:wait(2)
end
