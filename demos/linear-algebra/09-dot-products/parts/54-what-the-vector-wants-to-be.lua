-- WhatTheVectorWantsToBe: the vector (2, 4) as the transformation [2 4] it
-- wants to be.
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local S = require 'parts.separate'

return function(scene)
  scene:section('What the vector wants to be', { source = 805 })
  scene:clear()
  local s = S.build({ 2, 4 }, 6, 7, 'yx')
  local words = m.TexText('What the vector', '\\\\ wants', 'to be', { arg_separator = ' ' })
  words[2]:set_color(m.BLUE)
  words:next_to(s.matrix, m.UP, m.MED_SMALL_BUFF)
  scene:add(s.plane, s.v_line, s.number_line, s.numbers)
  scene:play(m.ShowCreation(s.vect))
  scene:play(m.Write(s.coords))
  scene:wait()
  scene:play(m.TransformFromCopy(s.coords, s.matrix), m.Write(words))
  scene:play(m.TransformFromCopy(s.plane, s.squish), { run_time = 3 })
  scene:wait()
end
