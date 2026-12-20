-- MathematicianSpeakingToAll: the mathematician doesn't want to think about everyone's crazy vector spaces.
--
-- Adapted from 3Blue1Brown's "Abstract vector spaces"
-- (_2016/eola/chapter11.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local unpack = unpack or table.unpack

return function(scene)
  scene:section("Y'all's crazy vector spaces", { source = 740 })
  scene:clear()
  local mathy = C.Mathematician():to_corner(m.DL)
  local others = m.VGroup()
  for _, color in ipairs({ m.BLUE_D, m.GREEN_E, m.GOLD_E, m.BLUE_C }) do others:add(C.flipped_randolph(color)) end
  others:arrange(m.RIGHT)
  others:scale(0.8)
  others:to_corner(m.DR)
  mathy:look_at(others)
  local bubble = mathy:get_bubble("I don't want to think \\\\ about all y'all's crazy \\\\ vector spaces")

  scene:add(mathy, others)
  mathy:change_mode('sassy')
  scene:play(m.Create(bubble.shape), m.Write(bubble.content))
  scene:play(m.Blink(others[4]))
  scene:wait()
  local holder = m.Rectangle({ width = 2.5, height = 1.2, stroke_width = 0 })
  local thought = mathy:get_bubble(holder)
  local anims = { m.FadeOut(bubble.content), m.Transform(bubble.shape, thought.shape) }
  for _, pi in ipairs(others.submobjects) do anims[#anims + 1] = pi:animate():look_at(thought.shape) end
  mathy:change_mode('speaking')
  scene:play(unpack(anims))

  -- Everything is flung out of the frame from the bubble's centre.
  local center = thought.shape:get_center()
  local function func(p)
    local d = p - center
    local n = math.sqrt(d[1] * d[1] + d[2] * d[2]) + 1e-6
    return d * (10 / n)
  end
  local pushes = {}
  for _, mob in ipairs(scene.mobjects) do pushes[#pushes + 1] = m.ApplyPointwiseFunction(func, mob) end
  scene:play(unpack(pushes))
  scene:clear()
end
