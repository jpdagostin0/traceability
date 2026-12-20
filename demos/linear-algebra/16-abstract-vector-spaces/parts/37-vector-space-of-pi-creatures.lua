-- VectorSpaceOfPiCreatures: a vector space of pi creatures: adding and scaling them.
--
-- Adapted from 3Blue1Brown's "Abstract vector spaces"
-- (_2016/eola/chapter11.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local unpack = unpack or table.unpack

local seed = 3
local function random()
  seed = (seed * 16807) % 2147483647
  return seed / 2147483647
end
local function choice(list) return list[math.floor(random() * #list) + 1] end

local MODES = { 'pondering', 'pondering', 'happy', 'happy', 'happy', 'confused', 'angry', 'erm', 'sassy', 'hooray',
  'speaking', 'tired', 'plain', 'plain' }
local COLORS = { m.BLUE_B, m.BLUE_C, m.BLUE_D, m.BLUE_E, m.MAROON_B, m.MAROON_C, m.MAROON_D, m.MAROON_E,
  m.GREY_BROWN, m.GREY_BROWN, m.GREY, m.YELLOW_C, m.YELLOW_D, m.YELLOW_E }

local function creature(color, flip, height)
  local pi = m.PiCreature({ color = color, flip = flip, height = height })
  pi.pi_color, pi.flipped, pi.h = color, flip, height
  return pi
end

return function(scene)
  scene:section('A vector space of pi creatures', { source = 791 })
  scene:clear()
  local cells = m.VGroup()
  local list = {}
  for row = 1, 4 do
    for col = 1, 4 do
      local h = 1.4 * (random() + 0.5)
      local pi = creature(choice(COLORS), random() < 0.5, h)
      pi:change_mode(choice(MODES))
      pi:move_to(m.vec((col - 2.5) * 3.2 + (random() - 0.5) * 0.5, (2.5 - row) * 1.85 + (random() - 0.5) * 0.5, 0))
      cells:add(pi)
      list[#list + 1] = pi
    end
  end
  scene:play(m.FadeIn(cells, { lag_ratio = 0.5, run_time = 3 }))
  scene:wait()

  -- Three creatures of different colours, the first two facing the same way.
  local pi1, pi2, pi3
  repeat
    pi1, pi2, pi3 = choice(list), choice(list), choice(list)
  until pi1.pi_color ~= pi2.pi_color and pi2.pi_color ~= pi3.pi_color and pi1.pi_color ~= pi3.pi_color
    and pi1.flipped == pi2.flipped
  local rest = m.VGroup()
  for _, pi in ipairs(list) do if pi ~= pi1 and pi ~= pi2 and pi ~= pi3 then rest:add(pi) end end

  local sum_pi = creature(m.interpolate_color(pi1.pi_color, pi2.pi_color, 0.5), pi1.flipped, pi1.h + pi2.h)
  local t1, t2, t3 = pi1:copy(), pi2:copy(), pi3:copy()
  local plus, equals = m.Tex('+'), m.Tex('=')
  local sum_equation = m.VGroup(t1, plus, t2, equals, sum_pi)
  sum_equation:arrange(m.RIGHT):center()
  local scaled_pi3 = creature(pi3.pi_color, pi3.flipped, pi3.h * 2)
  local equals2, two = m.Tex('='), m.Tex('2 \\cdot')
  local scale_equation = m.VGroup(two, t3, equals2, scaled_pi3)
  scale_equation:arrange(m.RIGHT)
  local both = m.VGroup(sum_equation, scale_equation)
  both:arrange(m.DOWN, m.MED_SMALL_BUFF)
  if both:get_height() > m.FRAME_HEIGHT - 0.5 then both:set_height(m.FRAME_HEIGHT - 0.5) end
  both:center()

  scene:play(m.FadeOut(rest))
  scene:play(m.Transform(pi1, t1), m.Transform(pi2, t2), m.Transform(pi3, t3),
    m.Write(plus), m.Write(equals), m.Write(two), m.Write(equals2))
  scene:play(m.Transform(pi1:copy(), sum_pi), m.Transform(pi2:copy(), sum_pi:copy()),
    m.Transform(pi3:copy(), scaled_pi3))
  for _, pi in ipairs({ pi1, sum_pi, scaled_pi3, pi3 }) do scene:play(m.Blink(pi)) end
end
