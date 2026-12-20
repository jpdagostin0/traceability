-- ShowCreationThenFadeOut: draws a mobject, then fades it out and removes it
-- (manim's composition.py helper).

local shared = require 'manim.shared'
local M = shared.M

--- Draws `mob` over the first half of the run time (2 s by default) and
--- fades it over the second, then removes it.
function M.ShowCreationThenFadeOut(mob, opts)
  opts = opts or {}
  if opts.run_time == nil then opts.run_time = 2 end
  local a = M.Create(mob, opts)
  local create = a._states
  a._states = function(self, alpha)
    if alpha <= 0.5 then return create(self, alpha * 2) end
    local out = {}
    local f = 2 - 2 * alpha
    for _, s in ipairs(create(self, 1)) do
      local c = {}
      for k, v in pairs(s) do c[k] = v end
      c.stroke_opacity = (s.stroke_opacity or 1) * f
      c.fill_opacity = (s.fill_opacity or 0) * f
      out[#out + 1] = c
    end
    return out
  end
  a._finish = function(self, scene) scene:remove(self.mobject) end
  return a
end
