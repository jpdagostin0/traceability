-- AddingNumbersOnNumberLine: 2 + 5 as two steps right and then five, the
-- same as seven steps.
--
-- Adapted from 3Blue1Brown's "Vectors" (_2016/eola/chapter1.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Adding numbers on a number line', { source = 345 })
  scene:clear()
  local number_line = m.NumberLine({ x_range = { -7, 7, 1 }, color = m.BLUE })  -- 2016 NumberLine's default colour
  number_line:add_numbers()
  local two_vect = m.Vector({ 2, 0 }, { color = m.YELLOW })
  local five_vect = m.Vector({ 5, 0 }, { color = m.MAROON_B })
  local seven_vect = m.Vector({ 7, 0 }, { color = m.PINK })
  five_vect:shift(two_vect:get_end())
  seven_vect:shift(m.DOWN * 0.5)
  local vects = { two_vect, five_vect, seven_vect }

  local two, five, seven = m.Tex('2'), m.Tex('5'), m.Tex('7')
  two:next_to(two_vect, m.UP)
  five:next_to(five_vect, m.UP)
  seven:next_to(seven_vect, m.DOWN)
  local nums = { two, five, seven }

  local sum_mob = m.Tex('2 + 5'):shift(m.UP * 3)

  scene:play(m.ShowCreation(number_line))
  scene:wait()
  scene:section('2 + 5', { source = 350 })
  scene:play(m.Write(sum_mob, { run_time = 2 }))
  scene:wait()
  for i, vect in ipairs(vects) do
    scene:play(m.ShowCreation(vect), m.Write(nums[i], { run_time = 1 }))
    scene:wait()
  end
end
