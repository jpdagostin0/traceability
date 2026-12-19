-- Speech-bubble animations for a single pi creature (manim's PiCreatureScene
-- helpers), outside the teacher-and-students staging.

local shared = require 'manim.shared'
local M = shared.M

--- `creature` says `content` (text or a mobject): its bubble grows and the
--- words are written (manim's PiCreatureSays). The bubble is kept in
--- `creature.bubble` (with `content`) for `RemovePiCreatureBubble` or a
--- FadeOut. `opts.target_mode` records a mood, `opts.kind = 'thought'`,
--- `opts.run_time`.
function M.PiCreatureSays(creature, content, opts)
  opts = opts or {}
  local bubble = creature:get_bubble(content, { kind = opts.kind, fill_opacity = opts.fill_opacity })
  if opts.target_mode then creature:change_mode(opts.target_mode) end
  creature.bubble = bubble
  return M.AnimationGroup(M.GrowFromCenter(bubble.shape), M.Write(bubble.content),
    { run_time = opts.run_time or 1.5 })
end
M.PiCreatureBubbleIntroduction = M.PiCreatureSays

--- The creature's bubble fades out (manim's RemovePiCreatureBubble);
--- `opts.target_mode` records a mood.
function M.RemovePiCreatureBubble(creature, opts)
  opts = opts or {}
  if opts.target_mode then creature:change_mode(opts.target_mode) end
  local bubble = creature.bubble
  creature.bubble = nil
  if not bubble then return M.Wait(opts.run_time or 1) end
  return M.FadeOut(bubble, { run_time = opts.run_time or 1 })
end
