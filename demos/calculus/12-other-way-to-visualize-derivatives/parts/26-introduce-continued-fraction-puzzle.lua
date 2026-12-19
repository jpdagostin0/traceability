-- IntroduceContinuedFractionPuzzle: a friend asks whether the infinite
-- fraction could equal -0.61803...; setting it equal to x makes it a fixed
-- point of f(x) = 1 + 1/x.
--
-- Adapted from 3Blue1Brown's "The other way to visualize derivatives"
-- (_2018/alt_calc.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local P = require 'parts.puzzle'

return function(scene)
  scene:section('A puzzle about an infinite fraction', { source = 344 })
  local s = P.setup(scene)
  P.ask_question(s)
  scene:section('Set it equal to x', { source = 365 })
  P.set_equal_to_x(s)
  local _ = m
end
