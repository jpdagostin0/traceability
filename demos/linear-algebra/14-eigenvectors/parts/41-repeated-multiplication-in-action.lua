-- RepeatedMultiplicationInAction: each multiplication by the diagonal matrix scales x by 3 and y by 2 again.
--
-- Adapted from 3Blue1Brown's "Eigenvectors and eigenvalues" (_2016/eola/chapter10.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Multiplying again and again', { source = 834 })
  scene:clear()
  local function state(k)
    local function entry(base, var)
      if k == 0 then return var end
      if k == 1 then return base .. var end
      return base .. '^{' .. k .. '}' .. var
    end
    local v = m.Matrix({ entry('3', 'x'), entry('2', 'y') })
    v:set_color(m.YELLOW)
    local mm = v:get_mob_matrix()
    if k > 0 then
      mm[1][1]:set_color(m.X_COLOR)
      mm[2][1]:set_color(m.Y_COLOR)
    end
    v:scale(1.2)
    v:move_to(m.RIGHT, m.LEFT)
    return v
  end
  local function matrix_for(vector)
    local mx = m.Matrix({ { 3, 0 }, { 0, 2 } })
    mx:set_column_colors(m.X_COLOR, m.Y_COLOR)
    mx:next_to(vector, m.LEFT)
    return mx
  end
  local vector = state(0)
  scene:add(vector)
  for k = 1, 5 do
    local mx = matrix_for(vector)
    scene:play(m.FadeIn(mx))
    scene:wait(0.5)
    local new = state(k)
    scene:play(m.FadeOut(mx), m.Transform(vector, new))
    scene:wait(0.5)
  end
end
