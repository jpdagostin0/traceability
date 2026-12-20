-- TwoBodyEquations (_2019/diffyq/part2/staging.py): two bodies pulling on
-- each other are a handful of changing numbers, x1, y1, x2, y2; each one's
-- second derivative is a combination of the others.
--
-- Adapted from 3Blue1Brown's "But what is a partial differential
-- equation? | DE2" (github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'Ordinary equations: a few numbers', 798)
  local grey, blue = C.hex(m.GREY_B), C.hex(m.BLUE)
  local function col(s)
    s = s:gsub('x_1', '{\\textcolor{' .. grey .. '}{x_1}}'):gsub('y_1', '{\\textcolor{' .. grey .. '}{y_1}}')
    s = s:gsub('x_2', '{\\textcolor{' .. blue .. '}{x_2}}'):gsub('y_2', '{\\textcolor{' .. blue .. '}{y_2}}')
    return s
  end
  local rows = {
    { 'x_1', 'x_2 - x_1', 'm_1' }, { 'y_1', 'y_2 - y_1', 'm_1' },
    { 'x_2', 'x_1 - x_2', 'm_2' }, { 'y_2', 'y_1 - y_2', 'm_2' },
  }
  local equations, variables, lhss, rhss = m.VGroup(), m.VGroup(), m.VGroup(), m.VGroup()
  for _, r in ipairs(rows) do
    local lhs = m.Tex(col('\\frac{d^2 ' .. r[1] .. '}{dt^2}'), { display = true })
    local rhs = m.Tex(col('= \\frac{' .. r[2] .. '}{' .. r[3] .. ' \\left((x_2 - x_1)^2 + (y_2 - y_1)^2\\right)^{3/2}}'),
      { display = true })
    local eq = m.VGroup(lhs, rhs):arrange(m.RIGHT, 0.15)
    equations:add(eq)
    lhss:add(lhs)
    rhss:add(rhs)
    variables:add(m.Tex(col(r[1]), { font_size = 72 }))
  end
  equations:arrange(m.DOWN, m.LARGE_BUFF, { aligned_edge = m.LEFT })
  equations:set_height(6)
  equations:to_edge(m.LEFT)
  for k = 1, 4 do variables[k]:move_to(lhss[k]:get_left() + m.RIGHT * 0.4) end

  scene:play(m.LaggedStartMap(m.FadeIn, variables))
  scene:wait()
  scene:play(m.LaggedStart(m.ReplacementTransform(variables[1], lhss[1]), m.ReplacementTransform(variables[2], lhss[2]),
    m.ReplacementTransform(variables[3], lhss[3]), m.ReplacementTransform(variables[4], lhss[4]), { run_time = 2 }))
  scene:wait()
  scene:play(m.LaggedStartMap(m.FadeIn, rhss))
  scene:wait()
  scene:play(m.LaggedStart(C.flash_around(lhss[1]), C.flash_around(lhss[2]), C.flash_around(lhss[3]),
    C.flash_around(lhss[4]), { lag_ratio = 0.2 }))
  scene:wait()
  scene:play(m.LaggedStart(C.flash_around(rhss[1]), C.flash_around(rhss[2]), C.flash_around(rhss[3]),
    C.flash_around(rhss[4]), { lag_ratio = 0.2 }))
  scene:wait()
end
