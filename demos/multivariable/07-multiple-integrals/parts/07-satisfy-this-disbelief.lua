-- SatisfyThisDisbelief: what explanation would satisfy the friend.
--
-- Adapted from 3Blue1Brown's "Why pi is in the normal distribution (beyond
-- integral tricks)" (_2023/gauss_int/supplements.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'Satisfy their disbelief', 103)
  local words = m.VGroup(m.Text('What explanation would'), m.Text('satisfy their disbelief?'))
  words:arrange(m.DOWN, 0.15, { aligned_edge = m.LEFT })
  words[2]:align_to(words[1], m.LEFT)
  words:to_corner(m.UR)
  local arrow = m.Arrow(words:get_left(), 2 * m.LEFT + 2 * m.UP)
  local pis = m.VGroup(
    m.Mortimer(),
    m.Randolph({ color = m.BLUE_D, flip = true }),
    m.Randolph({ color = m.BLUE_E, flip = true }),
    m.Randolph({ color = m.BLUE_C, flip = true })
  )
  pis:arrange_in_grid({ rows = 2, cols = 2 })
  pis:set_height(4)
  pis:to_corner(m.DR)
  scene:add(pis)
  local function look(target, who)
    local anims = {}
    for _, pi in ipairs(who) do
      anims[#anims + 1] = m.ApplyMethod(pi, function(c) c:look_at(target) end)
    end
    return unpack(anims)
  end
  scene:play(m.LaggedStart(look(arrow:get_end(), { pis[2], pis[3], pis[4] }), { lag_ratio = 0.5 }))
  for i = 1, 2 do
    scene:play(m.Blink(pis[({ 2, 4 })[i]]))
    scene:wait()
  end
  scene:play(m.FadeIn(words, { lag_ratio = 0.1 }), m.GrowArrow(arrow), look(words, { pis[1], pis[2], pis[3], pis[4] }))
  for i = 1, 3 do
    scene:play(m.Blink(pis[({ 3, 1, 2 })[i]]))
    scene:wait()
  end
  scene:wait()
end
