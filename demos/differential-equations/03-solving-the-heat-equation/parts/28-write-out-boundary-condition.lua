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

  -- add_ic: a picture of an initial condition (a titled card here).
  local ic = m.ImageMobject('Initial temperatures', { height = 1.7, aspect = 1.6 })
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
  local equation = H.tex('{\\partial T \\over \\partial {x}}(0, {t}) = {\\partial T \\over \\partial {x}}(L, {t}) = 0',
    { display = true })
  equation:next_to(bc_words, m.DOWN, m.MED_LARGE_BUFF)
  scene:move_camera({ focus = { 0, -0.8, 0 }, run_time = 1 })
  scene:play(m.FadeIn(equation, { shift = m.UP }))
  scene:wait()
end
