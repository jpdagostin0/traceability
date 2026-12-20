-- AskAbout4DPhysicsStudent: the physics student pictures 1D, 2D, 3D and 4D cubes; the CS student is confused.
--
-- Adapted from 3Blue1Brown's "Abstract vector spaces"
-- (_2016/eola/chapter11.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local unpack = unpack or table.unpack

return function(scene)
  scene:section('Four dimensions, vaguely', { source = 55 })
  scene:clear()
  local physy = C.PhysicsStudent():to_edge(m.DOWN):shift(m.LEFT * 2)
  local compy = C.CSStudent():to_edge(m.DOWN):shift(m.RIGHT * 2)
  physy:look_at(compy.eyes)
  compy:look_at(physy.eyes)
  local holder = m.Rectangle({ width = 3.6, height = 3, stroke_width = 0 })
  local bubble = physy:get_bubble(holder)
  local line = m.Line(m.LEFT, m.RIGHT, { color = m.BLUE_B })
  local square = m.Square({ color = m.BLUE_C }):scale(0.5)
  local cube = C.HyperCube({ color = m.BLUE_D, dims = 3 })
  local hyper_cube = C.HyperCube()
  local thought_mobs = {}
  for i, mob in ipairs({ line, square, cube, hyper_cube }) do
    if i == 1 then mob:set_width(2) else mob:set_height(2) end
    local tex = m.Tex(string.format('%dD', i))
    tex:next_to(mob, m.UP)
    local group = m.VGroup(mob, tex)
    group:shift(holder:get_top() - tex:get_top() + m.DOWN * m.MED_SMALL_BUFF)
    thought_mobs[i] = group
  end
  line:shift(m.DOWN)
  local curr = thought_mobs[1]

  scene:add(compy, physy)
  compy:change_mode('confused')
  physy:change_mode('hooray')
  scene:play(m.Create(bubble.shape), m.Write(curr, { run_time = 1 }))
  scene:play(m.Blink(compy))
  for i = 2, 4 do
    scene:play(m.Transform(curr, thought_mobs[i]))
    if i % 2 == 1 then scene:play(m.Blink(physy)) else scene:wait() end
  end
  scene:play(m.Blink(compy))
  scene:wait()
end
