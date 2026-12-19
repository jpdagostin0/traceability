-- RepeatedApplicationWithPhiBro: seeded with -1/phi, f gives back -1/phi
-- every time.
--
-- Adapted from 3Blue1Brown's "The other way to visualize derivatives"
-- (_2018/alt_calc.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local P = require 'parts.puzzle'
local T = require 'parts.28-think-about-with-repeated-application'

return function(scene)
  scene:section('Seeded with -1/phi', { source = 472 })
  local s = T.replay(scene, { P.obviously_not })
  P.plug_func_into_self(s, (1 - math.sqrt(5)) / 2, '-1/\\varphi')
  local _ = m
end
