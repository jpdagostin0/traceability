-- AxiomsAreInterface: axioms are not rules of nature but an interface between the mathematician and everyone else.
--
-- Adapted from 3Blue1Brown's "Abstract vector spaces"
-- (_2016/eola/chapter11.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local unpack = unpack or table.unpack

return function(scene)
  scene:section('An interface', { source = 778 })
  scene:clear()
  local mathy = C.Mathematician():to_edge(m.LEFT)
  mathy:change_mode('pondering')
  local list = {}
  for k, color in ipairs({ m.BLUE_D, m.GREEN_E, m.GOLD_E, m.BLUE_C }) do list[k] = C.flipped_randolph(color) end
  local others = m.VGroup(m.VGroup(list[1], list[2]), m.VGroup(list[3], list[4]))
  for _, group in ipairs(others.submobjects) do group:arrange(m.RIGHT) end
  others:arrange(m.DOWN)
  others:scale(0.8)
  others:to_edge(m.RIGHT)
  m.VGroup(mathy, others):to_edge(m.DOWN)
  mathy:look_at(others)
  local double_arrow = m.DoubleArrow(mathy:get_right(), others:get_left())

  local words = C.text('Axioms', 'are', 'rules of nature')
  local axioms, rules_of_nature = words[1], words[3]
  words:to_edge(m.UP)
  axioms:set_color(m.YELLOW)
  local an_interface = m.TexText('an interface')
  an_interface:next_to(words, m.DOWN)
  an_interface:align_to(rules_of_nature, m.LEFT)
  local red_line = m.Line(rules_of_nature:get_left(), rules_of_nature:get_right(), { color = m.RED })

  scene:play(m.Write(words))
  scene:wait()
  scene:play(m.Create(red_line))
  scene:play(m.Transform(rules_of_nature:copy(), an_interface))
  scene:wait()
  scene:play(m.FadeIn(mathy))
  scene:play(m.Create(double_arrow), m.FadeIn(others, { lag_ratio = 0.5, run_time = 2 }))
  local word = axioms:copy()
  scene:play(word:animate():next_to(double_arrow, m.UP))
  scene:play(m.Blink(mathy))
  scene:wait()
end
