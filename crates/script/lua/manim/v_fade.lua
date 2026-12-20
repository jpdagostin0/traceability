-- VFadeIn, VFadeOut and VFadeInThenOut: opacity-only fades (manim's
-- fading.py), the last one there and back, removing its mobject.

local shared = require 'manim.shared'
local M = shared.M

--- Fades in without moving (manim's VFadeIn).
function M.VFadeIn(mob, opts)
  return M.FadeIn(mob, opts)
end

--- Fades out without moving and removes the mobject (manim's VFadeOut).
function M.VFadeOut(mob, opts)
  return M.FadeOut(mob, opts)
end

--- Fades in and back out over the run time, then removes the mobject
--- (manim's VFadeInThenOut, rate `there_and_back`).
function M.VFadeInThenOut(mob, opts)
  local o = {}
  for k, v in pairs(opts or {}) do o[k] = v end
  o.rate_func = o.rate_func or M.there_and_back
  local a = M.FadeIn(mob, o)
  a._finish = function(self, scene) scene:remove(self.mobject) end
  return a
end
