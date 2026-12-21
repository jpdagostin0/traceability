-- FeelsLikeATrick: a pretty argument, but it feels like a trick.
--
-- Adapted from 3Blue1Brown's "Why pi is in the normal distribution (beyond
-- integral tricks)" (_2023/gauss_int/supplements.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local function lines(a, b)
  local g = m.VGroup(m.Text(a), m.Text(b))
  g:arrange(m.DOWN, 0.15)
  return g
end

return function(scene)
  C.start(scene, 'It feels like a trick', 730)
  local words = { lines('This feels', 'like a trick'), lines('How could you have', 'discovered this?') }
  for _, w in ipairs(words) do w:to_corner(m.UL) end
  -- The screen shows the three integrals of CompareThreeIntegrals (video).
  local screen = m.Screen({ height = 5, fill_color = m.GREY_E, content = C.three_integrals, buff = 0.3 })
  screen:to_corner(m.DR)
  scene:add(screen)
  local arrows = {}
  for i, w in ipairs(words) do
    arrows[i] = m.CurvedArrow(w:get_right(), screen:get_top(), { buff = 0.25, angle = -0.3 * math.pi })
  end
  scene:play(m.Write(words[1], { run_time = 1 }), m.Create(arrows[1]))
  scene:wait(2)
  scene:play(m.FadeOut(words[1], { shift = m.UP }), m.FadeIn(words[2], { shift = m.UP }), m.Transform(arrows[1], arrows[2]))
  scene:wait(2)
end
