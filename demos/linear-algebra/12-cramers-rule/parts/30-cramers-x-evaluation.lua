-- CramersXEvaluation, FourPlusTwo and Equals3: plugging in the numbers for
-- x, 6 over 2 is 3.
--
-- Adapted from 3Blue1Brown's "Cramer's rule, explained geometrically"
-- (_2018/cramer.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

-- A number colour in \textcolor renders white: pass it as hex.
local function col(c, s) return '\\textcolor{' .. string.format('#%06X', c) .. '}{' .. s .. '}' end

return function(scene, ctx)
  scene:section('Plug in: x', { source = 619 })
  local G, R, M = m.GREEN, m.RED, m.MAROON_B
  local frac = m.Tex('{(' .. col(M, '4') .. ')(' .. col(R, '1') .. ') - (' .. col(R, '-1') .. ')(' .. col(M, '2')
    .. ') \\over (' .. col(G, '2') .. ')(' .. col(R, '1') .. ') - (' .. col(R, '-1') .. ')(' .. col(G, '0') .. ')}',
    { display = true })
  local group = m.VGroup(m.Tex('='), frac, m.Tex('= \\frac{6}{2}', { display = true }))
  group:arrange(m.RIGHT)
  group:add_to_back(m.BackgroundRectangle(group, { fill_opacity = 0.9 }))
  group:set_width(math.min(group:get_width(), 6.4))
  -- Under x's boxed equation.
  group:next_to(ctx.areas.equation_rect, m.DOWN, m.MED_LARGE_BUFF, m.LEFT)
  group:set_z_index(300)
  scene:play(m.FadeIn(group))

  -- FourPlusTwo: (4)(1) is 4, minus (-1)(2) is +2.
  local p1 = m.Tex('(4)(1)')
  local p2 = m.Tex('-(-1)(2)')
  p2:next_to(p1, m.RIGHT, m.SMALL_BUFF)
  local row = m.VGroup(p1, p2)
  row:next_to(group, m.DOWN, m.LARGE_BUFF)
  row:add_to_back(m.BackgroundRectangle(row, { buff = 0.6, fill_opacity = 0.9 }))
  row:set_z_index(300)
  scene:play(m.FadeIn(row))
  for _, pair in ipairs({ { p1, '4' }, { p2, '+2' } }) do
    local b = m.Brace(pair[1], m.UP)
    local t = b:get_tex(pair[2])
    b:set_z_index(301)
    t:set_z_index(301)
    scene:play(m.GrowFromCenter(b), m.Write(t))
  end
  scene:wait()
  local three = m.Tex('= 3')
  three:add_background_rectangle()
  three:next_to(group, m.RIGHT, m.SMALL_BUFF)
  three:set_z_index(301)
  scene:play(m.Write(three))
  scene:wait(3)
end
