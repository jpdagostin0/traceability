-- UsefulnessOfMatrices (continued): a system of equations: unknown variables and equations.
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (_2016/eola/chapter6.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Systems of equations', { source = 69 })
  scene:clear()
  local title = m.TexText('Usefulness of matrices')
  title:set_color(m.YELLOW)
  title:to_edge(m.UP)
  scene:add(title)
  local rows = {
    { '6', 'x', '-', '3', 'y', '+', '2', 'z', '=', '7' },
    { '', 'x', '+', '2', 'y', '+', '5', 'z', '=', '0' },
    { '2', 'x', '-', '8', 'y', '-', '', 'z', '=', '-2' },
  }
  local equations = m.VGroup()
  for _, r in ipairs(rows) do
    local parts = {}
    for _, s in ipairs(r) do if s ~= '' then parts[#parts + 1] = s end end
    equations:add(C.row(parts, { buff = 0.12 }))
  end
  equations:arrange(m.DOWN, 0.35, { aligned_edge = m.RIGHT })
  equations:to_edge(m.RIGHT, 2)
  local top = equations[1]
  local syms = m.VGroup(top[2], top[5], top[8])
  local new_syms = m.VGroup()
  for i, color in ipairs({ C.X, C.Y, C.Z }) do
    new_syms:add(m.Tex(({ 'x', 'y', 'z' })[i]):set_color(color))
  end
  new_syms:arrange(m.RIGHT, 0.5)
  new_syms:next_to(equations, m.LEFT, 3)
  local sym_brace = m.Brace(new_syms, m.DOWN)
  local unknowns = sym_brace:get_text('Unknown variables')
  local eq_brace = m.Brace(equations, m.DOWN)
  local eq_words = eq_brace:get_text('Equations')

  scene:play(m.Write(equations))
  scene:wait()
  scene:play(m.Transform(syms:copy(), new_syms, { path_arc = math.pi / 2 }))
  for _, pair in ipairs({ { sym_brace, unknowns }, { eq_brace, eq_words } }) do
    scene:play(m.GrowFromCenter(pair[1]), m.Write(pair[2]))
    scene:wait()
  end
end
