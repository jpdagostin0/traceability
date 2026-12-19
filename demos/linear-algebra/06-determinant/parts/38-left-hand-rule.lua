-- LeftHandRule: the same with the left hand: orientation flipped, determinant negative.
--
-- Adapted from 3Blue1Brown's "The determinant" (_2016/eola/chapter5.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('The left hand rule', { source = 441 })
  scene:clear()
  -- The hand is an SVG the port cannot show: a titled card stands in.
  local hand = m.ImageMobject('Left hand', { height = 3, aspect = 1, caption = 'hand outline' })
  local v1 = m.Vector({ -1.75, 0.5 })
  local v2 = m.Vector({ -1.4, -0.7 })
  local v3 = m.Vector({ 0, 1.7 })
  local vects = { v1, v2, v3 }
  -- RightHandRule with flip: everything mirrored left to right.
  for _, v in ipairs(vects) do v:flip(m.UP, { about_point = m.ORIGIN }) end
  local labels = {}
  for i, tex in ipairs({ '\\hat{\\imath}', '\\hat{\\jmath}', '\\hat{k}' }) do
    labels[i] = m.Tex(tex):scale(1.5)
  end
  labels[1]:next_to(v1:get_end(), m.UP)
  labels[2]:next_to(v2:get_end(), m.DOWN)
  labels[3]:next_to(v3:get_end(), m.UP)
  scene:play(m.Create(hand.frame, { run_time = 2, rate_func = m.linear }), m.FadeIn(hand.label))
  scene:wait()
  local colors = { C.X_COLOR, C.Y_COLOR, C.Z_COLOR }
  for i = 1, 3 do
    vects[i]:set_color(colors[i])
    labels[i]:set_color(colors[i])
    vects[i]:set_stroke(nil, 8)
    scene:play(m.Create(vects[i]))
    scene:play(m.Write(labels[i]))
    scene:wait()
  end
end
