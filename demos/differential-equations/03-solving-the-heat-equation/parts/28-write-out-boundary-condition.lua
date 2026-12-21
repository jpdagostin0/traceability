-- WriteOutBoundaryCondition (_2019/diffyq/part3/wordy_scenes.py): back to
-- the three constraints (ThreeConstraints' end, an initial-condition
-- picture under item 3), "(Explained soon)" becomes "Flat at boundary for
-- all t > 0", and the camera drops to the equation
-- dT/dx(0, t) = dT/dx(L, t) = 0.
--
-- Adapted from 3Blue1Brown's "Solving the heat equation | DE3"
-- (github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local H = require 'parts.heat'
local C = require 'parts.01-three-constraints'
local F = require 'parts.25-flat-edges-continuous-evolution'

return function(scene)
  H.begin(scene, 'Writing out the boundary condition', 557)
  local s = C.build()
  scene:add(s.title, s.items, s.pde, s.bc_paren)

  -- add_ic: a picture of an initial condition, as the video's still of the
  -- rod simulation (a rising temperature line over the rod, a clock).
  local ic = m.Screen({ height = 1.7, content = function()
    local g = m.VGroup(
      m.Line(m.vec(-3, -1.5, 0), m.vec(-3, 1.6, 0), { stroke_width = 2, color = m.GREY_B }),
      m.Line(m.vec(-3.2, -1.3, 0), m.vec(3, -1.3, 0), { stroke_width = 2, color = m.GREY_B }))
    -- Coloured from cold to hot along the rod, piece by piece.
    local n = 20
    for i = 0, n - 1 do
      local a, b = i / n, (i + 1) / n
      local color = m.interpolate_color(m.interpolate_color(m.BLUE, m.YELLOW, math.min(1, 2 * a)), m.RED,
        math.max(0, 2 * a - 1))
      g:add(m.Line(m.vec(-3 + 5.5 * a, -1.1 + 2.2 * a, 0), m.vec(-3 + 5.5 * b, -1.1 + 2.2 * b, 0),
        { stroke_width = 3, color = color }))
      g:add(m.Rectangle({ width = 5.5 / n, height = 0.12, stroke_width = 0, fill_opacity = 1, fill_color = color })
        :move_to(m.vec(-3 + 5.5 * (a + b) / 2, -1.3, 0)))
    end
    g:add(m.Clock():scale(0.3):move_to(m.vec(2.6, 1.3, 0)))
    return g
  end })
  ic:next_to(s.items[3], m.DOWN)
  scene:add(ic)

  -- write_bc_words
  local bc_words = F.bc_words()
  bc_words:scale(0.7)
  bc_words:move_to(s.bc_paren, m.UP)
  scene:play(m.ShowCreationThenFadeAround(m.VGroup(s.items[1], s.pde)))
  scene:play(m.FadeOut(s.bc_paren, { shift = m.UP }), m.FadeIn(bc_words, { shift = m.DOWN }))
  scene:wait()

  -- write_bc_equation
  scene:section('The boundary condition', { source = 567 })
  local equation = H.tex('{\\partial T \\over \\partial {x}}(0, {t}) = {\\partial T \\over \\partial {x}}(L, {t}) = 0')
  equation:next_to(bc_words, m.DOWN, m.MED_LARGE_BUFF)
  scene:move_camera({ focus = { 0, -0.8, 0 }, run_time = 1 })
  scene:play(m.FadeIn(equation, { shift = m.UP }))
  scene:wait()
end
