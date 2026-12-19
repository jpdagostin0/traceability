-- Speech bubbles for a lone pi creature, outside the teacher-and-students
-- staging (manim's PiCreatureSays, PiCreatureBubbleIntroduction and
-- RemovePiCreatureBubble).

local shared = require 'manim.shared'
local M = shared.M
local unpack = unpack or table.unpack

--- `creature` says `content` (TeX text or a mobject): its bubble grows and
--- the content is written (manim's PiCreatureSays). `opts.target_mode`
--- sets the mood, `opts.look_at` where it looks, `opts.kind = 'thought'`,
--- `opts.fill_opacity` the bubble's; `run_time` 1.5. The bubble is kept in
--- `creature.bubble` for RemovePiCreatureBubble.
function M.PiCreatureSays(creature, content, opts)
  opts = opts or {}
  local bubble = creature:get_bubble(content, opts)
  if opts.target_mode then creature:change_mode(opts.target_mode) end
  local anims = { M.GrowFromCenter(bubble.shape), M.Write(bubble.content) }
  if opts.look_at then
    anims[#anims + 1] = creature:animate():look_at(opts.look_at)
  end
  creature.bubble = bubble
  anims[#anims + 1] = { run_time = opts.run_time or 1.5 }
  return M.AnimationGroup(unpack(anims))
end
M.PiCreatureBubbleIntroduction = M.PiCreatureSays

--- Takes `creature`'s bubble away (manim's RemovePiCreatureBubble), over
--- `opts.run_time` (1): `opts.target_mode` sets the mood and
--- `opts.look_at` turns the eyes. Without a bubble it only waits.
function M.RemovePiCreatureBubble(creature, opts)
  opts = opts or {}
  if opts.target_mode then creature:change_mode(opts.target_mode) end
  local anims = {}
  if creature.bubble then anims[#anims + 1] = M.FadeOut(creature.bubble) end
  if opts.look_at then anims[#anims + 1] = creature:animate():look_at(opts.look_at) end
  creature.bubble = nil
  if #anims == 0 then anims[1] = M.Wait(opts.run_time or 1) end
  anims[#anims + 1] = { run_time = opts.run_time or 1 }
  return M.AnimationGroup(unpack(anims))
end
