-- CramersYEvaluation and Equals2: back on y's solved system, 4 over 2 is
-- 2.
--
-- Adapted from 3Blue1Brown's "Cramer's rule, explained geometrically"
-- (_2018/cramer.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local A = require 'parts.areas'

-- A number colour in \textcolor renders white: pass it as hex.
local function col(c, s) return '\\textcolor{' .. string.format('#%06X', c) .. '}{' .. s .. '}' end

return function(scene)
  scene:section('Plug in: y', { source = 636 })
  local st = A.new(scene, 2)
  scene:force_skipping()
  A.setup(st)
  A.show_coord_parallelogram(st)
  A.transform_space(st)
  A.solve_for_coord(st)
  scene:revert_to_original_skipping_status()

  local G, R, M = m.GREEN, m.RED, m.MAROON_B
  local frac = m.Tex('{(' .. col(G, '2') .. ')(' .. col(M, '2') .. ') - (' .. col(M, '4') .. ')(' .. col(G, '0')
    .. ') \\over (' .. col(G, '2') .. ')(' .. col(R, '1') .. ') - (' .. col(R, '-1') .. ')(' .. col(G, '0') .. ')}',
    { display = true })
  local group = m.VGroup(m.Tex('='), frac, m.Tex('= \\frac{4}{2}', { display = true }), m.Tex('= 2'))
  group:arrange(m.RIGHT)
  group:add_to_back(m.BackgroundRectangle(group, { fill_opacity = 0.9 }))
  group:set_width(math.min(group:get_width(), 6.4))
  group:next_to(st.equation_rect, m.DOWN, m.MED_LARGE_BUFF, m.LEFT)
  group:set_z_index(300)
  scene:play(m.FadeIn(group))
  scene:wait(2)
end
