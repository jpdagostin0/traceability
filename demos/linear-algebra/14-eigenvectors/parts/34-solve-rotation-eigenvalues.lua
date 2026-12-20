-- SolveRotationEigenvalues: det(A - lambda I) = lambda^2 + 1 has only the roots i and -i.
--
-- Adapted from 3Blue1Brown's "Eigenvectors and eigenvalues" (_2016/eola/chapter10.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Eigenvalues of the rotation', { source = 660 })
  C.rotate_90_setup(scene)
  scene:apply_transposed_matrix(scene.t_matrix, { run_time = 0 })
  scene:wait()
  local mm = scene.matrix:get_mob_matrix()
  for i = 1, 2 do
    local minus_lambda = m.Tex('-\\lambda', { color = C.LAMBDA }):move_to(mm[i][i]):set_z_index(100)
    scene:play(m.Transform(mm[i][i], minus_lambda))
  end
  scene:wait()
  local det_text = m.get_det_text(scene.matrix)
  local equals = m.Tex('='):next_to(det_text, m.RIGHT)
  scene:play(m.Write(det_text), m.Write(equals))
  scene:wait()
  local line = C.row({ '(', '-\\lambda', ')', '(', '-\\lambda', ')', '-', '(', '1', ')', '(', '-1', ')' },
    { colors = { nil, C.LAMBDA, nil, nil, C.LAMBDA }, buff = 0.06 })
  line:next_to(equals, m.RIGHT)
  line:scale(0.75, { about_edge = m.LEFT })
  local back = m.BackgroundRectangle(line)
  local groups = {
    { parens = { 1, 3, 4, 6 }, entries = { { mm[1][1], 2 }, { mm[2][2], 5 } } },
    { parens = { 8, 10, 11, 13 }, entries = { { mm[2][1], 9 }, { mm[1][2], 12 } } },
  }
  scene:play(m.FadeIn(back, { run_time = 0.5 }))
  for k, g in ipairs(groups) do
    local anims = {}
    for _, p in ipairs(g.parens) do anims[#anims + 1] = m.Write(line[p]) end
    for _, e in ipairs(g.entries) do anims[#anims + 1] = m.TransformFromCopy(e[1], line[e[2]]) end
    anims[#anims + 1] = { run_time = 2 }
    scene:play(unpack(anims))
    scene:wait()
    if k == 1 then scene:play(m.Write(line[7])) end
  end
  local polynomial = C.boxed(C.row({ '=', '\\lambda^2', '+1=0' }, { colors = { nil, C.LAMBDA }, buff = 0.08 }))
  polynomial:next_to(equals, m.DOWN, m.MED_LARGE_BUFF, m.LEFT)
  scene:play(m.Write(polynomial))
  scene:wait()
  local result = C.boxed(C.row({ '\\lambda', '= i', '\\text{ or }', '\\lambda', '= -i' },
    { colors = { C.LAMBDA, nil, nil, C.LAMBDA }, buff = 0.08 }))
  result:next_to(polynomial, m.DOWN, m.MED_LARGE_BUFF, m.LEFT)
  scene:play(m.Write(result))
  scene:wait()
  local tidbit = C.boxed(m.VGroup(
    m.TexText('Interestingly, though, the fact that multiplication by i'),
    m.TexText('in the complex plane looks like a 90 degree rotation is'),
    m.TexText('related to the fact that i is an eigenvalue of this'),
    m.TexText('transformation of 2d real vectors. The specifics of this'),
    m.TexText('are a little beyond what I want to talk about today, but'),
    m.TexText('note that eigenvalues which are complex numbers'),
    m.TexText('generally correspond to some kind of rotation in the'),
    m.TexText('transformation.')
  ):arrange(m.DOWN, 0.1, { aligned_edge = m.LEFT }))
  tidbit:set_height(m.FRAME_Y_RADIUS - 0.5)
  tidbit:to_corner(m.DR)
  scene:play(m.FadeIn(tidbit))
  scene:wait()
end
