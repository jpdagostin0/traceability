-- ShowCreationThenDestruction and ShowPassingFlash: a stroke drawn along
-- its path while its tail follows, leaving nothing behind (manim's
-- passing flashes, e.g. a dashed line lighting up, a cobweb flash).

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local min, max = math.min, math.max
local partial_path, point_at = I.partial_path, I.point_at

--- A copy of snapshot `s` showing its path from fraction `a` to `b`, or nil.
local function window(s, a, b)
  if b - a <= 1e-6 then return nil end
  local c = {}
  for k, v in pairs(s) do c[k] = v end
  if s.kind == 'path' then
    c.points = partial_path(s.points, s.closed, a, b)
    c.partial = true
    c.closed = false
    c.fill_opacity = 0
  elseif s.kind == 'arrow' then
    local p, q = point_at(s.points, 1), point_at(s.points, 2)
    local e0, e1 = p + (q - p) * a, p + (q - p) * b
    c.points = { e0[1], e0[2], e0[3], e1[1], e1[2], e1[3] }
  else
    local f = 1 - math.abs(a + b - 1)
    c.stroke_opacity = (s.stroke_opacity or 1) * f
    c.fill_opacity = (s.fill_opacity or 0) * f
  end
  return c
end

--- Shows a window `time_width` long (a fraction of the path) passing along
--- each leaf's path from its start past its end, then removes the mobject
--- (manim's ShowPassingFlash; `time_width` 0.1). `lag_ratio` staggers leaves.
function M.ShowPassingFlash(mob, opts)
  opts = opts or {}
  local width = opts.time_width or 0.1
  local a = M.Create(mob, opts)
  a._states = function(self, alpha)
    local out = {}
    local n = #self.start_states
    for i, s in ipairs(self.start_states) do
      local t = I.sub_alpha(alpha, i, n, self.lag_ratio)
      if t > 0 and t < 1 then
        local upper = t * (1 + width)
        local c = window(s, max(0, upper - width), min(1, upper))
        if c then out[#out + 1] = c end
      end
    end
    return out
  end
  a._finish = function(self, scene) scene:remove(self.mobject) end
  return a
end

--- Draws each leaf along its path, then erases it from its start, and
--- removes the mobject (manim's ShowCreationThenDestruction: a passing flash
--- of width 2 over two seconds by default).
function M.ShowCreationThenDestruction(mob, opts)
  opts = opts or {}
  if opts.run_time == nil then opts.run_time = 2 end
  local a = M.Create(mob, opts)
  a._states = function(self, alpha)
    local out = {}
    local n = #self.start_states
    for i, s in ipairs(self.start_states) do
      local t = I.sub_alpha(alpha, i, n, self.lag_ratio)
      if t > 0 and t < 1 then
        local c = window(s, max(0, 2 * t - 1), min(1, 2 * t))
        if c then out[#out + 1] = c end
      end
    end
    return out
  end
  a._finish = function(self, scene) scene:remove(self.mobject) end
  return a
end
