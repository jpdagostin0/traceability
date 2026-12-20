-- WhatIsSpace: the CS student asks what "space" means.
--
-- Adapted from 3Blue1Brown's "Abstract vector spaces"
-- (_2016/eola/chapter11.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local unpack = unpack or table.unpack

return function(scene)
  scene:section('What is space?', { source = 110 })
  scene:clear()
  local physy, compy = C.PhysicsStudent(), C.CSStudent()
  physy:to_edge(m.DOWN):shift(m.LEFT * 4)
  compy:to_edge(m.DOWN):shift(m.RIGHT * 4)
  physy:look_at(compy.eyes)
  compy:look_at(physy.eyes)
  local vector = m.Vector({ 1, 2 })
  local physy_bubble = physy:get_bubble(vector)
  local compy_bubble = compy:get_bubble('What exactly do\\\\ you mean by “space”?', { fill_opacity = 1 })

  scene:add(compy, physy)
  physy:change_mode('pondering')
  scene:play(m.Create(physy_bubble.shape), m.Create(vector))
  compy:change_mode('sassy')
  scene:play(m.Create(compy_bubble.shape), m.Write(compy_bubble.content))
  scene:play(m.Blink(physy))
  scene:wait()
  scene:play(m.Blink(compy))
  scene:wait()
end
