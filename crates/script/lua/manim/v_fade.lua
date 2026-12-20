-- Fades that also fade `always_redraw` mobjects (manim's VFadeIn, VFadeOut,
-- VFadeInThenOut): what a redrawn mobject builds at each frame is drawn with
-- its opacity scaled, so moving, updating things appear and vanish smoothly
-- instead of popping in after a plain FadeIn.

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local min, max = math.min, math.max

local VFade = setmetatable({}, { __index = M.Animation })
VFade.__index = VFade

local function v_fade(mob, opts, mode)
  opts = opts or {}
  local a = setmetatable({}, VFade)
  a.mobject = mob
  a.run_time = opts.run_time or 1
  a.rate_func = opts.rate_func or (mode == 'in_out' and M.linear or M.smooth)
  a.lag_ratio = opts.lag_ratio or 0
  a.opts = opts
  a.mode = mode
  return a
end

--- Fades `mob` in, redrawn (`always_redraw`) members included.
function M.VFadeIn(mob, opts) return v_fade(mob, opts, 'in') end

--- Fades `mob` out and removes it, redrawn members included.
function M.VFadeOut(mob, opts) return v_fade(mob, opts, 'out') end

--- Fades `mob` in and back out over the run time (it stays in the scene,
--- invisible, as in manim).
function M.VFadeInThenOut(mob, opts) return v_fade(mob, opts, 'in_out') end

function VFade:_begin(scene)
  scene:_ensure_added(self.mobject)
  self.claimed = self.mobject:family_leaves()
end

function VFade:_claims() return self.claimed end

function VFade:_finish(scene)
  if self.mode == 'out' then scene:remove(self.mobject) end
  if self.mode == 'in_out' then self.mobject:set_opacity(0) end
end

local function faded(s, k)
  local c = {}
  for key, v in pairs(s) do c[key] = v end
  c.stroke_opacity = (s.stroke_opacity or 1) * k
  c.fill_opacity = (s.fill_opacity or 0) * k
  return c
end

function VFade:_states(alpha)
  local shown = alpha
  if self.mode == 'out' then shown = 1 - alpha end
  if self.mode == 'in_out' then shown = M.there_and_back(alpha) end
  local out = {}
  local claimed = self.claimed or self.mobject:family_leaves()
  local n = #claimed
  local reader = I.drawing
  for i, leaf in ipairs(claimed) do
    local k = I.sub_alpha(shown, i, n, self.lag_ratio)
    if leaf.kind == 'dynamic' then
      local built = leaf.builder()
      if built then
        for _, sub in ipairs(built:family_leaves()) do
          local s = I.snapshot(sub)
          s.source = nil
          out[#out + 1] = faded(s, k)
        end
      end
    else
      local s = reader and reader.state_of(leaf) or I.snapshot(leaf)
      if s and s.kind ~= 'value' and s.kind ~= 'group' then
        s = faded(s, max(0, min(1, k)))
        s.source = leaf
        out[#out + 1] = s
      end
    end
  end
  return out
end
