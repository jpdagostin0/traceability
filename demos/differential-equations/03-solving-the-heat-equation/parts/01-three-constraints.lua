-- ThreeConstraints (_2019/diffyq/part3/wordy_scenes.py): "Solve this
-- equation" crossed out, then the three constraints on T(x, t): the PDE, a
-- boundary condition ("explained soon") and an initial condition.
--
-- Adapted from 3Blue1Brown's "Solving the heat equation | DE3"
-- (github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local H = require 'parts.heat'

local P = {}

--- The finished layout of the class (WriteOutBoundaryCondition starts
--- from it): title, items, the PDE and "(Explained soon)".
function P.build()
  local equation = H.d1_equation()
  local title = H.tex('\\text{Constraints }', 'T({x}, {t})', '\\text{ must satisfy:}')
  title:to_edge(m.UP)
  local items = m.VGroup(
    m.TexText('1)', ' The PDE'),
    m.TexText('2)', ' Boundary condition'),
    m.TexText('3)', ' Initial condition')
  )
  items:scale(0.85)
  -- Spread by centres (multi-part TexText edges are not their ink's).
  local y = title:get_center()[2] - 1.3
  for i, x in ipairs({ -4.6, 0, 4.6 }) do items[i]:move_to({ x, y, 0 }) end
  items[2]:set_color(m.MAROON_B)
  items[3]:set_color(m.RED)
  local pde = equation:copy():scale(0.6)
  pde:next_to(items[1], m.DOWN)
  pde:shift_onto_screen()
  local bc_paren = m.TexText('(Explained soon)')
  bc_paren:scale(0.7)
  bc_paren:next_to(items[2], m.DOWN)
  bc_paren:match_y(pde)
  return { equation = equation, title = title, items = items, pde = pde, bc_paren = bc_paren }
end

function P.run(scene)
  H.begin(scene, 'Three constraints', 31)
  local s = P.build()
  -- cross_out_solving
  local words = m.TexText('Solve this equation')
  words:to_edge(m.UP)
  local equation = s.equation
  equation:next_to(words, m.DOWN)
  local cross = m.Cross(words)
  scene:add(words, equation)
  scene:wait()
  scene:play(m.Create(cross))
  scene:wait()

  -- show_three_conditions
  local items = s.items
  scene:play(m.FadeInFromDown(s.title), m.FadeOut(m.VGroup(words, cross), { shift = m.UP }),
    m.Transform(equation, s.pde),
    m.LaggedStart(m.FadeIn(items[1]), m.FadeIn(items[2][1]), m.FadeIn(items[3][1])))
  scene:wait()
  scene:section('Boundary condition', { source = 45 })
  scene:play(m.Write(items[2][2]))
  scene:play(m.FadeIn(s.bc_paren, { shift = m.UP }))
  scene:section('Initial condition', { source = 49 })
  scene:play(m.Write(items[3][2]))
  scene:wait(2)
  H.ctx.constraints = s
end

return setmetatable(P, { __call = function(_, scene) return P.run(scene) end })
