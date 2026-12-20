-- ShowPartialDerivativeSymbols (_2019/diffyq/part2/wordy_scenes.py): dT/dx
-- and dT/dt, then the same with curly partial symbols, and what each
-- numerator means: the change in T caused by a nudge in x or in t.
--
-- Adapted from 3Blue1Brown's "But what is a partial differential
-- equation? | DE2" (github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

--- A derivative as separate pieces (numerator, bar, denominator, inputs) so
--- each can be boxed: manim's {sym, T, \over, sym, var}(x, t).
local function deriv(sym, var)
  local num = m.Tex(sym .. ' T')
  local den = m.Tex(C.color(sym .. ' {' .. var .. '}'))
  local width = math.max(num:get_width(), den:get_width()) + 0.1
  local bar = m.Line(m.LEFT * width / 2, m.RIGHT * width / 2, { stroke_width = 2 })
  num:next_to(bar, m.UP, 0.1)
  den:next_to(bar, m.DOWN, 0.1)
  local args = m.Tex(C.color('({x}, {t})'))
  args:next_to(bar, m.RIGHT, 0.1)
  local g = m.VGroup(num, bar, den, args)
  g.num, g.den = num, den
  return g
end

return function(scene)
  C.start(scene, 'Partial derivatives', 351)
  local dTdx, dTdt = deriv('d', 'x'), deriv('d', 't')
  local delx, delt = deriv('\\partial', 'x'), deriv('\\partial', 't')

  dTdx:to_edge(m.UP)
  scene:play(m.FadeIn(dTdx, { shift = m.DOWN }))
  scene:wait()
  scene:play(C.flash_around(dTdx.den))
  scene:play(C.flash_around(dTdx.num))
  scene:wait()

  dTdt:move_to(dTdx)
  local moved = dTdx:copy()
  moved:next_to(dTdt, m.RIGHT, 1.5)
  moved:set_opacity(0.5)
  scene:play(m.Transform(dTdx, moved), m.FadeInFromDown(dTdt))
  scene:wait()

  delt:move_to(dTdt)
  delx:move_to(dTdx)
  local pd_words = m.TexText('Partial derivatives')
  pd_words:next_to(m.VGroup(delt, delx), m.DOWN, m.MED_LARGE_BUFF)
  scene:play(m.Write(pd_words), dTdx:animate():set_opacity(1), { run_time = 1 })
  scene:wait()
  scene:play(m.ReplacementTransform(dTdx, delx), m.ReplacementTransform(dTdt, delt))
  local style = { color = m.BLUE, buff = 0.05, stroke_width = 2 }
  scene:play(m.LaggedStart(C.flash_around(delt.num, style), C.flash_around(delt.den, style),
    C.flash_around(delx.num, style), C.flash_around(delx.den, style), { lag_ratio = 0.3 }))
  scene:wait()

  -- What the numerators mean.
  local words = {}
  for i, pair in ipairs({ { delx, 'x' }, { delt, 't' } }) do
    local w = m.TexText(C.color('Change in $T$\\\\caused by $\\partial {' .. pair[2] .. '}$'), { font_size = 38 })
    w:move_to(m.vec(pair[1]:get_x(), 0, 0))
    w:to_edge(m.UP, m.MED_SMALL_BUFF)
    words[i] = w
  end
  local group = m.VGroup(delx, delt, pd_words)
  local shifted = group:copy():shift(m.DOWN * 1.6)
  -- A copy's `num` field still names the original's numerator: box the
  -- originals and move the boxes with the group.
  local rect_t = m.SurroundingRectangle(delt.num, { buff = m.SMALL_BUFF, stroke_width = 2, color = m.YELLOW })
    :shift(m.DOWN * 1.6)
  local rect_x = m.SurroundingRectangle(delx.num, { buff = m.SMALL_BUFF, stroke_width = 2, color = m.GREEN })
    :shift(m.DOWN * 1.6)
  scene:play(m.Write(words[2]), m.Transform(group, shifted), m.Create(rect_t))
  scene:play(m.Write(words[1]), m.Create(rect_x))
  scene:wait()
end
