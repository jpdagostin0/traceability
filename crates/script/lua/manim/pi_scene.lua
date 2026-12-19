-- PiCreatureScene's staging: one pi creature in a corner (Mortimer lower
-- right, or Randolph lower left without `use_morty`) that says and thinks
-- things in bubbles and changes mode, as 3Blue1Brown's scenes do with
-- `self.say`, `self.think`, `self.change_mode` and `RemovePiCreatureBubble`.

local shared = require 'manim.shared'
local M = shared.M
local unpack = unpack or table.unpack

local Staging = {}
Staging.__index = Staging

--- The staging for `scene`: `opts.use_morty` (true) picks Mortimer in the
--- lower right, else Randolph in the lower left; `opts.height` (2.2),
--- `opts.color`. The creature is `staging.pi_creature`; add it yourself
--- (manim adds it in `setup`).
function M.PiCreatureScene(scene, opts)
  opts = opts or {}
  local h = opts.height or 2.2
  local creature
  if opts.use_morty == false then
    creature = M.Randolph({ height = h, color = opts.color }):to_corner(M.DL, 0.4)
  else
    creature = M.Mortimer({ height = h, color = opts.color }):to_corner(M.DR, 0.4)
  end
  return setmetatable({ scene = scene, pi_creature = creature }, Staging)
end

--- The creature says `content` (TeX text or a mobject) in a speech bubble;
--- `opts.target_mode`, `opts.added_anims` (played along), `opts.run_time`
--- (1.5), `opts.kind = 'thought'` for a thought bubble. Returns the bubble.
function Staging:say(content, opts)
  opts = opts or {}
  local creature = self.pi_creature
  local bubble = creature:get_bubble(content, { kind = opts.kind })
  local anims = { M.GrowFromCenter(bubble.shape), M.Write(bubble.content) }
  if self.bubble then anims[#anims + 1] = M.FadeOut(self.bubble) end
  for _, a in ipairs(opts.added_anims or {}) do anims[#anims + 1] = a end
  if opts.target_mode then creature:change_mode(opts.target_mode) end
  anims[#anims + 1] = { run_time = opts.run_time or 1.5 }
  self.scene:play(unpack(anims))
  self.bubble = bubble
  creature.bubble = bubble
  return bubble
end

--- `say` with a thought bubble.
function Staging:think(content, opts)
  opts = opts or {}
  local o = { kind = 'thought' }
  for k, v in pairs(opts) do o[k] = v end
  return self:say(content, o)
end

--- The animation taking the creature's bubble away (manim's
--- RemovePiCreatureBubble), or nil when it has none.
function Staging:remove_bubble_animation(opts)
  local bubble = self.bubble
  if not bubble then return nil end
  self.bubble, self.pi_creature.bubble = nil, nil
  return M.FadeOut(bubble, opts)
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
