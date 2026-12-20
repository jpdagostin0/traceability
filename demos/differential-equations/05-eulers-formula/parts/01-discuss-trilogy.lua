-- DiscussTrilogy, WhatAndWhy and VariousExponentials: the teacher points
-- at the two Laplace chapters ahead and back at this one; this lesson's two
-- goals; e^{st} for a sliding s.
--
-- Adapted from 3Blue1Brown's "The Physics of Euler's Formula | Laplace
-- Transform Prelude" (_2025/laplace/prequel_equations.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  -- DiscussTrilogy
  scene:section('A trilogy', { source = 8 })
  C.fresh(scene)
  local screens = m.VGroup()
  for _ = 1, 3 do screens:add(m.ScreenRectangle({ height = 2.4 }):set_stroke(m.WHITE, 2)) end
  screens:arrange(m.RIGHT, 0.6)
  screens:set_width(m.FRAME_WIDTH - 1)
  screens:to_edge(m.UP)
  local titles = { 'Part 1: this video', 'Part 2', 'Part 3' }
  for i, screen in ipairs(screens.submobjects) do
    screen:add(m.Text(titles[i], { font_size = 24, color = m.GREY_B }):move_to(screen))
  end
  local staging = m.TeacherStudents(scene)
  local morty = staging.teacher
  scene:add(screens, staging.creatures)
  local brace1 = m.Brace(screens[1], m.DOWN)
  local brace2 = m.Brace(m.VGroup(screens[2], screens[3]), m.DOWN)
  scene:wait(1)
  morty:change_mode('raise_left_hand')
  scene:play(m.GrowFromCenter(brace2))
  staging:look_at(brace2, { who = staging:get_students() })
  scene:wait(3)
  morty:change_mode('raise_right_hand')
  scene:play(m.ReplacementTransform(brace2, brace1, { path_arc = -30 * C.DEG }))
  staging:look_at(brace1, { who = staging:get_students() })
  scene:wait(5)

  -- WhatAndWhy
  scene:section('What and why', { source = 21 })
  C.fresh(scene)
  local words = m.VGroup(
    m.TexText('1) Understanding $e^{i ' .. C.c(m.GREY_B, 't') .. '}$', '\\\\', 'intuitively'),
    m.TexText('2) How they', '\\\\', 'naturally arise')
  )
  words:scale(1.25)
  words:arrange(m.DOWN, 2.5, { aligned_edge = m.LEFT })
  words:next_to(m.ORIGIN, m.RIGHT)
  for _, word in ipairs(words.submobjects) do
    scene:play(m.Write(word))
    scene:wait()
  end

  -- VariousExponentials
  scene:section('The exponentials e^{st}', { source = 35 })
  C.fresh(scene)
  local s = m.ValueTracker(-1)
  local gen_exp = m.always_redraw(function()
    local v = s:get_value()
    local text = string.format('%+.2f', v)
    return m.Tex('e^{' .. C.c(m.YELLOW, text) .. C.c(m.BLUE, 't') .. '}', { font_size = 90 })
      :to_edge(m.UP, m.MED_LARGE_BUFF)
  end)
  scene:add(gen_exp)
  scene:play(m.ChangeValue(s, 0.5, { run_time = 4 }))
  scene:wait()
  local exp_st = m.Tex(C.est(), { font_size = 90 }):to_edge(m.UP, m.MED_LARGE_BUFF)
  scene:play(m.VFadeOut(gen_exp), m.FadeIn(exp_st))
  scene:wait(6)
end
