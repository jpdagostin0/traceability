-- Goals: goal 1, the formal definition of derivatives, gives way to goal 2,
-- the epsilon-delta definition of a limit.
--
-- Adapted from 3Blue1Brown's "Limits, L'Hopital's rule, and epsilon delta
-- definitions" (_2017/eoc/chapter7.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Goal 2: what approach means', { source = 293 })
  scene:clear()
  local goals = {}
  for d, s in ipairs({
    'Formal definition of derivatives',
    '$(\\epsilon, \\delta)$ definition of a limit',
    "L'H$\\hat{\\text{o}}$pital's rule",
  }) do
    local goal = m.TexText(string.format('Goal %d:', d), s, { arg_separator = ' ' })
    goal:scale(1.3)
    goal:shift(m.DOWN * 3):to_edge(m.LEFT)
    goals[d] = goal
  end
  -- The video shows the first two goals; the third is the subject of part 17.
  local curr_goal = goals[1]
  scene:play(m.FadeIn(curr_goal))
  scene:wait(2)
  scene:play(m.Transform(curr_goal, goals[2]))
  scene:wait(2)
end
