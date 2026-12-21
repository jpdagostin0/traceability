-- GoalsListed's highlights: the list of the three goals comes back with
-- goal 1, the formal definition of a derivative, in yellow, which passes to
-- goal 2, the epsilon-delta definition of limits. (The video uses this
-- part of GoalsListed here; the Goals cards appear in part 03's preview.)
--
-- Adapted from 3Blue1Brown's "Limits, L'Hopital's rule, and epsilon delta
-- definitions" (_2017/eoc/chapter7.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Goal 2: what approach means', { source = 293 })
  scene:clear()
  local goals = m.VGroup()
  for d, s in ipairs({
    'Formal definition of a derivative',
    '$(\\epsilon, \\delta)$ definition of limits',
    "L'H$\\hat{\\text{o}}$pital's rule",
  }) do
    goals:add(m.TexText(string.format('Goal %d: %s', d, s)))
  end
  goals:arrange(m.DOWN, m.LARGE_BUFF, { aligned_edge = m.LEFT })
  goals[1]:set_color(m.YELLOW)

  scene:wait(1.5)
  scene:play(m.FadeIn(goals, { run_time = 0.5 }))
  scene:wait()
  scene:play(goals[2]:animate():set_color(m.YELLOW), goals[1]:animate():set_color(m.WHITE))
  scene:wait(3)
end
