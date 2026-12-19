-- RepeatedApplicationWithNegativeSeed: the same with a negative seed,
-- -0.65: what about a negative seed?
--
-- Adapted from 3Blue1Brown's "The other way to visualize derivatives"
-- (_2018/alt_calc.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local P = require 'parts.puzzle'
local T = require 'parts.28-think-about-with-repeated-application'

return function(scene)
  scene:section('A negative seed', { source = 465 })
  local s = T.replay(scene, { P.obviously_not, function(st) P.plug_func_into_self(st, -0.65, '-0.65') end })
  local rect = m.SurroundingRectangle(s.top_line)
  local question = m.TexText('What about a negative seed?', { color = m.YELLOW })
  question:next_to(rect, m.UP)
  question:shift_onto_screen()
  scene:play(m.Create(rect))
  scene:play(m.Write(question))
  scene:wait()
  scene:play(m.FadeOut(question), m.FadeOut(rect))
end
