-- More stand-ins for 3Blue1Brown's custom scene pieces: a lone pi
-- creature's speech bubble as animations (PiCreatureSays,
-- RemovePiCreatureBubble, for PiCreatureScenes without the
-- teacher-and-students staging) and titled cards standing in for images
-- (portraits, photos) the port cannot show.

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
  if creature.bubble then creature.bubble = nil end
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

--- Takes `creature`'s bubble away (manim's RemovePiCreatureBubble):
--- `opts.target_mode` sets the mood and `opts.look_at` turns the eyes.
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

--- A titled card standing in for an image the port cannot show (manim's
--- ImageMobject of a file): a framed rectangle (`opts.height` 2,
--- `opts.aspect` width over height, 0.8) with `title` in it (the file name by
--- default, `opts.caption` a smaller line under it), `opts.color` (GREY_B).
function M.ImageMobject(title, opts)
  opts = opts or {}
  local h = opts.height or 2
  local color = opts.color or M.GREY_B
  local frame = M.Rectangle({ width = h * (opts.aspect or 0.8), height = h, color = color,
    stroke_width = 2, fill_color = M.GREY_E, fill_opacity = 1 })
  local label = M.TexText((title:gsub('_', ' ')))
  local lines = M.VGroup(label)
  if opts.caption then lines:add(M.TexText(opts.caption):scale(0.7)) end
  lines:arrange(M.DOWN, M.SMALL_BUFF)
  lines:set_color(color)
  local max_w = frame:get_width() * 0.85
  if lines:get_width() > max_w then lines:set_width(max_w) end
  lines:move_to(frame)
  local card = M.VGroup(frame, lines)
  card.frame, card.label = frame, lines
  return card
end
