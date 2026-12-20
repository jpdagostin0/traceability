-- Speech bubbles for a lone pi creature, outside the teacher-and-students
-- staging (manim's PiCreatureSays, PiCreatureBubbleIntroduction and
-- RemovePiCreatureBubble), and PiCreatureScene's one-creature staging.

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
  local anims = { M.GrowFromCenter(bubble.shape), M.Write(bubble.content) }
  if opts.target_mode or opts.look_at then
    local change = creature:animate()
    if opts.target_mode then change:change_mode(opts.target_mode) end
    if opts.look_at then change:look_at(opts.look_at) end
    anims[#anims + 1] = change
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
  local anims = {}
  if creature.bubble then anims[#anims + 1] = M.FadeOut(creature.bubble) end
  if opts.target_mode or opts.look_at then
    local change = creature:animate()
    if opts.target_mode then change:change_mode(opts.target_mode) end
    if opts.look_at then change:look_at(opts.look_at) end
    anims[#anims + 1] = change
  end
  creature.bubble = nil
  if #anims == 0 then anims[1] = M.Wait(opts.run_time or 1) end
  anims[#anims + 1] = { run_time = opts.run_time or 1 }
  return M.AnimationGroup(unpack(anims))
end

local Staging = {}
Staging.__index = Staging

--- PiCreatureScene's staging for `scene`: one pi creature in a corner
--- (Mortimer lower right, or Randolph lower left with `use_morty = false`)
--- that says and thinks things and changes mode, as 3Blue1Brown's scenes do
--- with `self.say`, `self.think` and `self.change_mode`. `opts.height`
--- (2.8, as measured on the videos), `opts.color`. The creature is
--- `staging.pi_creature`; add it yourself (manim adds it in `setup`).
function M.PiCreatureScene(scene, opts)
  opts = opts or {}
  local h = opts.height or 2.8
  local creature
  if opts.use_morty == false then
    creature = M.Randolph({ height = h, color = opts.color }):to_corner(M.DL, 0.25)
  else
    creature = M.Mortimer({ height = h, color = opts.color }):to_corner(M.DR, 0.25)
  end
  return setmetatable({ scene = scene, pi_creature = creature }, Staging)
end

--- The creature says `content` (`m.PiCreatureSays`), its previous bubble
--- going: `opts.target_mode`, `opts.added_anims` (played along),
--- `opts.run_time` (1.5, for everything), `opts.kind = 'thought'`. Returns
--- the bubble.
function Staging:say(content, opts)
  opts = opts or {}
  local creature = self.pi_creature
  local anims = { M.PiCreatureSays(creature, content, { kind = opts.kind, target_mode = opts.target_mode }) }
  if self.bubble then anims[#anims + 1] = M.FadeOut(self.bubble) end
  for _, a in ipairs(opts.added_anims or {}) do anims[#anims + 1] = a end
  anims[#anims + 1] = { run_time = opts.run_time or 1.5 }
  self.scene:play(unpack(anims))
  self.bubble = creature.bubble
  return self.bubble
end

--- `say` with a thought bubble.
function Staging:think(content, opts)
  local o = { kind = 'thought' }
  for k, v in pairs(opts or {}) do o[k] = v end
  return self:say(content, o)
end

--- The animation taking the creature's bubble away
--- (`m.RemovePiCreatureBubble`), or nil when it has none.
function Staging:remove_bubble_animation(opts)
  if not self.bubble then return nil end
  self.bubble = nil
  return M.RemovePiCreatureBubble(self.pi_creature, opts)
end

--- Plays the bubble going away.
function Staging:remove_bubble(opts)
  local a = self:remove_bubble_animation(opts)
  if a then self.scene:play(a) end
  return self
end

--- manim's `self.change_mode(mode)`: a one-second play while the creature
--- changes mood (the stand-in records it; nothing is drawn differently).
function Staging:change_mode(mode, opts)
  opts = opts or {}
  local creature = self.pi_creature
  self.scene:play(M.ApplyMethod(creature, function(c) c:change_mode(mode) end, { run_time = opts.run_time or 1 }))
  creature:change_mode(mode)
  return self
end

--- The creature looks at `target`, in a one-second play.
function Staging:look_at(target, opts)
  opts = opts or {}
  self.scene:play(self.pi_creature:animate({ run_time = opts.run_time or 1 }):look_at(target))
  return self
end
