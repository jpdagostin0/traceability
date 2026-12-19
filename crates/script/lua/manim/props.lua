-- More stand-ins for 3Blue1Brown's custom mobjects (see creatures.lua): a
-- laptop, and a lone pi creature saying something (PiCreatureSays, for
-- scenes without the teacher-and-students staging).

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local vec = I.vec

--- A laptop seen from the front: a screen above a keyboard base, `opts.width`
--- (2) wide. Fields `screen` (the display, for `look_at`) and `base`.
function M.Laptop(opts)
  opts = opts or {}
  local w = opts.width or 2
  local body_color = opts.body_color or M.GREY_B
  local lid = M.Rectangle({ width = w, height = w * 0.62, color = body_color, fill_color = M.GREY_D,
    fill_opacity = 1, stroke_width = 2 })
  local screen = M.Rectangle({ width = w * 0.88, height = w * 0.52, stroke_width = 0,
    fill_color = opts.screen_color or M.BLACK, fill_opacity = 1 })
  screen:move_to(lid)
  local base = M.Polygon(vec(-w / 2, 0, 0), vec(w / 2, 0, 0), vec(w * 0.62, -w * 0.12, 0), vec(-w * 0.62, -w * 0.12, 0),
    { color = body_color, fill_color = M.GREY_C, fill_opacity = 1, stroke_width = 2 })
  base:next_to(lid, M.DOWN, 0)
  local laptop = M.VGroup(lid, screen, base)
  laptop.screen, laptop.base = screen, base
  return laptop
end

--- `creature` says `content` (manim's PiCreatureSays): returns an animation
--- growing a bubble from it (see `PiCreature:get_bubble`) and the bubble,
--- also kept in `creature.bubble`. `opts.target_mode` sets the mood.
function M.PiCreatureSays(creature, content, opts)
  opts = opts or {}
  local bubble = creature:get_bubble(content, opts)
  if opts.target_mode then creature:change_mode(opts.target_mode) end
  creature.bubble = bubble
  return M.AnimationGroup(M.GrowFromCenter(bubble.shape, { run_time = opts.run_time or 1.5 }),
    M.Write(bubble.content, { run_time = opts.run_time or 1.5 })), bubble
end

--- Takes `creature`'s bubble away (manim's RemovePiCreatureBubble), or does
--- nothing for 0 s when it has none.
function M.RemovePiCreatureBubble(creature, opts)
  opts = opts or {}
  local bubble = creature.bubble
  if opts.target_mode then creature:change_mode(opts.target_mode) end
  if not bubble then return M.Wait(0) end
  creature.bubble = nil
  return M.FadeOut(bubble, { run_time = opts.run_time })
end
