-- MathematicalEmpathy: A^-1 M A suggests a mathematical sort of empathy.
--
-- Adapted from 3Blue1Brown's "Change of basis" (_2016/eola/chapter9.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local J = require 'parts.jennifer'

return function(scene)
  scene:section('Mathematical empathy', { source = 718 })
  local staging = J.teacher_students(scene)
  -- A^{-1}, M and A as their own parts (the 2016 code indexes the glyphs).
  local words = m.TexText('An expression like', '$A^{-1}$', '$M$', '$A$', '\\\\ suggests a mathematical \\\\',
    'sort of empathy', { arg_separator = ' ' })
  local As = m.VGroup(words[2], words[4])
  local M = words[3]
  m.VGroup(As, M):set_color(m.YELLOW)

  staging:teacher_says(words)
  J.random_blink(staging)
  for _, t in ipairs({ { M, m.BLUE }, { As, m.MAROON_B } }) do
    local mob, color = t[1], t[2]
    scene:play(m.ApplyMethod(mob, function(c) c:set_color(color) end))
    scene:play(m.ApplyMethod(mob, function(c) c:scale(1.2) end, { rate_func = m.there_and_back }))
    J.random_blink(staging, 2)
  end
end
