-- TechnicalNuances (_2019/diffyq/part4/staging.py).
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series?" (DE4,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- The questions real analysis answers, one after another.
local m = require 'manim'

return function(scene)
  scene:section('Technical nuances', { source = 533 })
  scene:clear()
  local title = m.TexText('Technical nuances not discussed'):scale(1.5):set_color(m.YELLOW)
  local line = m.DashedLine(title:get_left(), title:get_right(), { stroke_width = 3, color = m.GREY_B })
  line:next_to(title, m.DOWN, m.SMALL_BUFF)
  local questions = {
    m.TexText('Does the value at $0.5$ matter?'),
    m.TexText('What does it mean to solve a PDE with\\\\a discontinuous initial condition?'),
    m.TexText('Is the limit of a sequence of solutions\\\\also a solution?'),
    m.TexText('Do all functions have a Fourier series?'),
  }
  scene:play(m.Write(title), m.Create(line))
  local head = m.VGroup(title, line)
  scene:play(head:animate():to_edge(m.UP))
  local times = { 535, 543, 549, 553 }
  local last
  for i, q in ipairs(questions) do
    q:next_to(line, m.DOWN, m.MED_LARGE_BUFF)
    if i > 1 then scene:section('Nuance ' .. i, { source = times[i] }) end
    if last then
      scene:play(m.FadeInFromDown(q), m.FadeOut(last, { shift = m.UP }))
    else
      scene:play(m.FadeInFromDown(q))
    end
    scene:wait(2)
    last = q
  end
  -- A long sentence follows: give it a moment more than the video does.
  scene:section('Real analysis answers these', { source = 559 })
  scene:wait(10)
end
