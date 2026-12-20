-- ReallyHardToSolve (wordy_scenes.py): "They're really freaking hard
-- to solve", word by word, then the undamped pendulum's exact solution
-- (an image in the video, rebuilt here as TeX): Jacobi's elliptic sine and
-- the integral it inverts.
--
-- Adapted from 3Blue1Brown's "Differential equations, a tourist's guide"
-- (_2019/diffyq/part1/ of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Really hard to solve', { source = 579 })
  C.reset(scene)
  local words = m.VGroup(m.TexText("They're really"), m.TexText('freaking hard'), m.TexText('to solve'))
  words:arrange(m.DOWN):set_height(6)
  local parts = {}
  for _, line in ipairs(words.submobjects) do parts[#parts + 1] = line end
  scene:wait()
  for _, line in ipairs(parts) do
    scene:add(line)
    scene:wait(0.6)
  end
  scene:wait()

  scene:section('An exact solution', { source = 590 })
  scene:play(m.FadeOut(words))
  local sol = m.Tex(C.THETA .. '(t) = 2\\arcsin\\Big(k\\, \\mathrm{sn}\\big(K(k) - \\sqrt{g/L}\\,t;\\; k\\big)\\Big)',
    { display = true })
  local kdef = m.Tex('k = \\sin(\\theta_0 / 2)')
  local K = m.Tex('K(k) = \\int_0^{\\pi/2} {d\\phi \\over \\sqrt{1 - k^2 \\sin^2\\phi}}', { display = true })
  local sn = m.Tex('\\mathrm{sn}(u; k) = \\sin\\phi, \\quad u = \\int_0^{\\phi} {d\\varphi \\over ' ..
    '\\sqrt{1 - k^2\\sin^2\\varphi}}', { display = true })
  local group = m.VGroup(sol, kdef, K, sn):arrange(m.DOWN, m.MED_LARGE_BUFF)
  if group:get_width() > 13 then group:set_width(13) end
  scene:play(m.FadeIn(sol, { shift = m.UP }))
  scene:play(m.LaggedStart(m.FadeIn(kdef), m.FadeIn(K), m.FadeIn(sn), { lag_ratio = 0.5, run_time = 3 }))
  scene:wait(9)
end
