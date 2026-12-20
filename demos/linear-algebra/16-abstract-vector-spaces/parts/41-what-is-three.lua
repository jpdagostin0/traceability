-- WhatIsThree: 3 abstracts every triplet of things.
--
-- Adapted from 3Blue1Brown's "Abstract vector spaces"
-- (_2016/eola/chapter11.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local unpack = unpack or table.unpack

return function(scene)
  scene:section('What is 3?', { source = 881 })
  scene:clear()
  local words = m.TexText('What is ', '3', '?')
  local what_is, three, q_mark = words[1], words[2], words[3]
  words:scale(1.5)
  scene:play(m.Write(words))
  scene:wait()
  scene:play(m.FadeOut(what_is), m.FadeOut(q_mark), three:animate():center())

  local pis = m.VGroup()
  for _, color in ipairs({ m.BLUE_E, m.BLUE_C, m.BLUE_D }) do pis:add(m.PiCreature({ color = color }):scale(0.4)) end
  local cubes = m.VGroup(C.HyperCube():scale(0.3), C.HyperCube():scale(0.3), C.HyperCube():scale(0.3))
  local vectors = m.VGroup(m.Vector(m.RIGHT), m.Vector(m.RIGHT), m.Vector(m.RIGHT))
  local sets = m.Tex('\\Big\\{ \\emptyset, \\{\\emptyset\\}, \\{\\{\\emptyset\\}, \\emptyset\\} \\Big\\}')
  vectors:arrange(m.RIGHT)
  vectors:set_color_by_gradient(m.YELLOW, m.MAROON_B)
  for _, group in ipairs({ pis, cubes }) do
    group[2]:next_to(group[1], m.RIGHT, m.MED_SMALL_BUFF)
    group[3]:next_to(m.VGroup(group[1], group[2]), m.DOWN, m.MED_SMALL_BUFF)
  end
  local triplets = { pis, cubes, vectors, sets }
  for k, vect in ipairs({ m.UL, m.UR, m.DL, m.DR }) do
    triplets[k]:next_to(three, vect, m.LARGE_BUFF)
    scene:play(m.FadeIn(triplets[k]))
  end
  scene:wait()
  local anims = {}
  for _, trip in ipairs(triplets) do
    anims[#anims + 1] = m.Transform(trip, three:copy(), { lag_ratio = 0.5, run_time = 2 })
  end
  scene:play(unpack(anims))
end
