-- DefineTrueDerivative: the true derivative is not the quotient for one dt
-- (0.1, 0.01, ... 0.0000001) but what it approaches as dt -> 0.
--
-- Adapted from 3Blue1Brown's "The paradox of the derivative"
-- (_2017/eoc/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local S = require 'parts.secant'

return function(scene)
  scene:section('The true derivative', { source = 447 })
  scene:clear()
  local title = m.TexText('The true derivative'):to_edge(m.UP)
  local lhs = S.lhs()
  lhs:shift(m.LEFT * 3 + m.UP)
  local dt_rhs = S.get_fraction('dt')
  local numerical = {}
  for x = 0, 6 do numerical[#numerical + 1] = S.get_fraction('0.' .. string.rep('0', x) .. '1') end
  dt_rhs:next_to(lhs, m.RIGHT)
  for _, rhs in ipairs(numerical) do rhs:next_to(lhs, m.RIGHT) end
  local brace, dt_to_zero = S.get_brace_and_text(dt_rhs)

  scene:add(lhs, dt_rhs)
  scene:play(m.Write(title))
  scene:wait()
  dt_rhs:save_state()
  scene:section('Specific values of dt', { source = 460 })
  for _, rhs in ipairs(numerical) do scene:play(m.Transform(dt_rhs, rhs)) end
  scene:wait()
  scene:play(m.Restore(dt_rhs))
  scene:section('As dt approaches 0', { source = 474 })
  scene:play(m.GrowFromCenter(brace), m.Write(dt_to_zero))
  scene:wait()
end
