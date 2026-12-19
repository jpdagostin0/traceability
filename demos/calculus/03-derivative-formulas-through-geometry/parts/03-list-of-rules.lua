-- ListOfRules: a list of derivative rules, and a tired pi creature.
--
-- Adapted from 3Blue1Brown's "Derivative formulas through geometry"
-- (_2017/eoc/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('A list of rules', { source = 67 })
  scene:clear()
  local s = m.PiCreatureScene(scene, { use_morty = false })
  local pi = s.pi_creature
  scene:add(pi)
  local rules = m.VGroup(
    m.Tex('\\frac{d}{dx} x^n = nx^{n-1}'),
    m.Tex('\\frac{d}{dx} \\sin(x) = \\cos(x)'),
    m.Tex('\\frac{d}{dx} \\cos(x) = -\\sin(x)'),
    m.Tex('\\frac{d}{dx} a^x = \\ln(a) a^x'),
    m.Tex('\\vdots'))
  rules:arrange(m.DOWN, m.MED_LARGE_BUFF, { aligned_edge = m.LEFT })
  rules[5]:shift(m.RIGHT * m.MED_LARGE_BUFF)
  rules:set_height(m.FRAME_HEIGHT - 1)
  rules:next_to(pi, m.RIGHT)
  rules:to_edge(m.DOWN)
  scene:play(m.Write(rules), pi:animate():change_mode('pleading'))
  s:change_mode('tired')
  scene:wait()
end
