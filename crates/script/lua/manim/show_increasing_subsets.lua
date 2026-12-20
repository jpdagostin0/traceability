-- ShowIncreasingSubsets: a group's submobjects appear one after another
-- (manim's ShowIncreasingSubsets), e.g. time slices stacking up.

local shared = require 'manim.shared'
local M = shared.M
local floor, max, min = math.floor, math.max, math.min

--- Shows the first `int_func(alpha * n)` of `group`'s `n` submobjects at
--- each moment (`opts.int_func`: `math.floor`, or `math.ceil` as manim's
--- `int_func=np.ceil`); all of them stay at the end.
function M.ShowIncreasingSubsets(group, opts)
  opts = opts or {}
  local int_func = opts.int_func or floor
  local a = M.Create(group, opts)
  local begin = a._begin
  a._begin = function(self, scene)
    begin(self, scene)
    -- Leaves are snapshotted in family order: record where each
    -- submobject's leaves end.
    self.leaf_ends = {}
    local total = 0
    for _, sub in ipairs(group.submobjects) do
      total = total + #sub:family_leaves()
      self.leaf_ends[#self.leaf_ends + 1] = total
    end
  end
  a._states = function(self, alpha)
    local n = #self.leaf_ends
    local k = max(0, min(n, int_func(alpha * n)))
    local out = {}
    for i = 1, k > 0 and self.leaf_ends[k] or 0 do out[#out + 1] = self.start_states[i] end
    return out
  end
  return a
end
