-- CompareTermsInLinearAlgebraToFunction: linear algebra terms and their names for functions.
--
-- Adapted from 3Blue1Brown's "Abstract vector spaces"
-- (_2016/eola/chapter11.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local unpack = unpack or table.unpack

return function(scene)
  scene:section('Inner products, eigenfunctions', { source = 671 })
  scene:clear()
  local l_title = m.TexText('Linear algebra \\\\ concepts')
  local r_title = m.TexText('Alternate names when \\\\ applied to functions')
  for _, pair in ipairs({ { l_title, m.LEFT }, { r_title, m.RIGHT } }) do
    pair[1]:to_edge(m.UP)
    pair[1]:shift(pair[2] * m.FRAME_X_RADIUS / 2)
  end
  local h_line = m.Line(m.LEFT, m.RIGHT):scale(m.FRAME_X_RADIUS)
  h_line:shift(m.UP * (m.VGroup(l_title, r_title):get_bottom()[2] - m.SMALL_BUFF))
  local v_line = m.Line(m.UP, m.DOWN):scale(m.FRAME_Y_RADIUS)
  m.VGroup(h_line, v_line):set_color(m.BLUE)

  scene:add(l_title, r_title)
  scene:play(m.Create(h_line), m.Create(v_line))
  scene:wait()
  local lin_alg = m.VGroup(m.TexText('Linear transformations'), m.TexText('Dot products'), m.TexText('Eigenvectors'))
  local functions = m.VGroup(m.TexText('Linear operators'), m.TexText('Inner products'), m.TexText('Eigenfunctions'))
  for _, pair in ipairs({ { lin_alg, m.LEFT }, { functions, m.RIGHT } }) do
    local concepts = pair[1]
    concepts:arrange(m.DOWN, m.MED_LARGE_BUFF, { aligned_edge = m.LEFT })
    concepts:next_to(h_line, m.DOWN, m.LARGE_BUFF)
    concepts:shift(pair[2] * m.FRAME_X_RADIUS / 2)
    concepts:set_color_by_gradient(m.YELLOW_B, m.YELLOW_C)
    for _, concept in ipairs(concepts.submobjects) do scene:play(m.Write(concept, { run_time = 1 })) end
    scene:wait()
  end
end
