-- InvestedMoney: money growing at a rate proportional to itself, dM/dt =
-- (1 + r) M, piles up exponentially: M(t) = e^((1 + r) t).
--
-- Adapted from 3Blue1Brown's "What's so special about Euler's number e?"
-- (_2017/eoc/chapter5.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Invested money', { source = 751 })
  scene:clear()
  local cash_str = 'M'
  local equation = m.Tex('{d', cash_str, '\\over', 'dt}', '=', '(1 + r)', cash_str)
  equation:set_color_by_tex(cash_str, m.GREEN, { substring = false })
  equation:next_to(m.ORIGIN, m.LEFT)
  equation:to_edge(m.UP)
  local arrow = m.Arrow(m.LEFT, m.RIGHT, { color = m.WHITE })
  arrow:next_to(equation)
  local solution = m.Tex(cash_str, '(', 't', ')', '=', 'e^', '{(1+r)', 't}')
  solution:set_color_by_tex('t', m.YELLOW)
  solution:set_color_by_tex(cash_str, m.GREEN, { substring = false })
  solution:next_to(arrow, m.RIGHT)

  local cash = m.Tex('\\$')
  local w, h = cash:get_width(), cash:get_height()
  local cash_pile = m.VGroup()
  for x = 0, 39 do
    for y = 0, 7 do
      cash_pile:add(cash:copy():shift(m.RIGHT * (x * (1 + m.MED_SMALL_BUFF) * w) + m.UP * (y * (1 + m.MED_SMALL_BUFF) * h)))
    end
  end
  cash_pile:set_color(m.GREEN)
  cash_pile:center()
  cash_pile:shift(m.DOWN)

  local run_time = 10
  local function grow_anims()
    local anims = {}
    local n = cash_pile:len()
    local const = math.log(n) / run_time
    for i = 1, n do
      local start_time = math.log(i) / const
      local prop = start_time / run_time
      local a = math.max(0, math.min(1, prop - 0.5 / run_time))
      local b = math.max(0, math.min(1, prop + 0.5 / run_time))
      anims[#anims + 1] = m.GrowFromCenter(cash_pile[i], { rate_func = m.squish_rate_func(m.smooth, a, b) })
    end
    anims[#anims + 1] = { run_time = run_time }
    return anims
  end
  scene:add(equation)
  scene:play(unpack(grow_anims()))
  scene:wait()
  scene:play(m.Create(arrow))
  scene:play(m.Write(solution, { run_time = 2 }))
  scene:wait()
  scene:play(m.FadeOut(cash_pile))
  scene:play(unpack(grow_anims()))
  scene:wait()
end
