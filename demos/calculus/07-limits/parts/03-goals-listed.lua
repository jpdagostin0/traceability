-- GoalsListed: the formal definition of a derivative, the epsilon-delta
-- definition of limits and L'Hopital's rule, each highlighted as the
-- narration names it.
--
-- Adapted from 3Blue1Brown's "Limits, L'Hopital's rule, and epsilon delta
-- definitions" (_2017/eoc/chapter7.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Three goals', { source = 36 })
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

  for i = 1, goals:len() do
    scene:play(m.FadeIn(goals[i]))
    scene:wait()
  end
  -- The video holds each highlight while it talks about that goal.
  local sources = { 40, 64, 72 }
  local names = { 'Goal 1: the formal derivative', 'Goal 2: epsilon-delta', "Goal 3: L'Hopital's rule" }
  for i = 1, goals:len() do
    if i > 1 then scene:section(names[i], { source = sources[i] }) end
    local anims = { goals[i]:animate():set_color(m.YELLOW) }
    if i > 1 then anims[#anims + 1] = goals[i - 1]:animate():set_color(m.WHITE) end
    scene:play(unpack(anims))
    scene:wait()
  end
end
