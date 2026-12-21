-- VectorAddition: adding v and w tip to tail, why not some other rule, and
-- the answer: each vector is a movement, and the sum is both steps at once.
-- The pi creature is a stand-in (see manim/creatures.lua).
--
-- Adapted from 3Blue1Brown's "Vectors" (_2016/eola/chapter1.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local function define_addition(scene)
  scene:section('Two vectors', { source = 288 })
  local v1 = scene:add_vector({ 1, 2 })
  local v2 = scene:add_vector({ 3, -1 }, { color = m.MAROON_B })
  -- In the video each label travels with its vector (it is part of it).
  local function attach(v, label)
    scene:remove(label)
    v:add(label)
  end
  attach(v1, scene:label_vector(v1, 'v'))
  attach(v2, scene:label_vector(v2, 'w'))
  -- One more second than the source, so the narration keeps its pace.
  scene:wait(2)
  scene:section('Tip to tail', { source = 293 })
  scene:play(v2:animate():shift(v1:get_end()))
  scene:wait()
  scene:section('The sum', { source = 300 })
  local v_sum = scene:add_vector(v2:get_end(), { color = m.PINK })
  attach(v_sum, scene:label_vector(v_sum, C.VEC('v') .. ' + ' .. C.VEC('w'), { rotate = true }))
  scene:wait(3)
  return v1, v2, v_sum
end

local function ask_why(scene, v1, v2, v_sum)
  local why = m.TexText('Why?')
  local why_not_this = m.TexText('Why not \\\\ this?')
  local new_v2 = v2:copy():shift(-v2:get_start())
  -- The sum turned and stretched (label and all) to run from v's tip to
  -- the tip of w moved back to the origin.
  local alt = new_v2:get_end() - v1:get_end()
  local cur = v_sum:get_end() - v_sum:get_start()
  local new_v_sum = v_sum:copy()
  new_v_sum:shift(-v_sum:get_start())
  new_v_sum:rotate(math.atan2(alt[2], alt[1]) - math.atan2(cur[2], cur[1]), { about_point = m.ORIGIN })
  new_v_sum:scale(math.sqrt(alt[1] ^ 2 + alt[2] ^ 2) / math.sqrt(cur[1] ^ 2 + cur[2] ^ 2), { about_point = m.ORIGIN })
  new_v_sum:shift(v1:get_end())
  local original_v_sum = v_sum:copy()

  why:next_to(v2, m.RIGHT)
  why_not_this:next_to(new_v_sum, m.RIGHT)
  why_not_this:shift(m.UP * 0.5)

  scene:play(m.Write(why, { run_time = 1 }))
  scene:wait(2)
  scene:play(m.Transform(v2, new_v2), m.Transform(v_sum, new_v_sum), m.Transform(why, why_not_this))
  scene:wait(2)
  scene:play(m.FadeOut(why), m.Transform(v_sum, original_v_sum))
  scene:remove(why)
  scene:wait()
end

local function answer_why(scene, v1, v2, v_sum)
  local randy = m.Randolph({ color = m.PINK })
  randy:shift(-randy:get_bottom())
  scene:remove(v1, v2, v_sum)
  for _, v in ipairs({ v1, v2, v_sum }) do
    scene:add(v)
    scene:show_ghost_movement(v)
    scene:remove(v)
  end
  scene:add(v1, v2)
  scene:wait()
  scene:section('Step along v, then w', { source = 333 })
  scene:play(randy:animate():scale(0.3))
  scene:play(randy:animate():shift(v1:get_end()))
  scene:wait()
  scene:play(v2:animate():shift(v1:get_end()))
  scene:play(randy:animate():move_to(v2:get_end()))
  scene:wait()
  scene:remove(randy)
  randy:move_to(m.ORIGIN)
  scene:play(m.FadeIn(v_sum))
  scene:play(randy:animate():shift(v_sum:get_end()))
  scene:wait()
end

return function(scene)
  scene:section('Vector addition', { source = 276 })
  scene:clear()
  scene:add_plane()
  local v1, v2, v_sum = define_addition(scene)
  scene:section('Why this definition?', { source = 319 })
  ask_why(scene, v1, v2, v_sum)
  scene:section('Vectors as movements', { source = 325 })
  answer_why(scene, v1, v2, v_sum)
end
