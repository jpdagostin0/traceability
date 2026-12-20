-- The damped harmonic oscillator, recalled (no Scene class of the listed
-- files matches these shots; built from the captions with the spring of
-- shm.py): a mass on a spring, the spring force -k x, a damping force
-- -mu x', all terms moved to one side, and the guess e^{st}.
--
-- Adapted from 3Blue1Brown's "Why Laplace transforms are so useful"
-- (_2025/laplace/shm.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local S = require 'parts.spring'

return function(scene)
  C.start(scene, 'The damped oscillator', 373)
  local x_of = S.solve({ k = 3, mu = 0.4, F_0 = 0, x0 = 2, t_max = 80 })
  local clock = m.ValueTracker(0)
  local t = 0
  local show_spring_force, show_damping = false, false
  local function tick(dur, ...)
    local anims = { ... }
    t = t + dur
    anims[#anims + 1] = m.ChangeValue(clock, t, { rate_func = m.linear, run_time = dur })
    anims[#anims + 1] = { run_time = dur }
    scene:play(unpack(anims))
  end
  local eq = { 0, -1.5, 0 }
  local spring = m.always_redraw(function()
    local tt = clock:get_value()
    local x = x_of(tt)
    local g = S.spring_mass(x, { equilibrium = eq })
    local c = { eq[1] + x, eq[2] - 0.75, 0 }
    if show_spring_force and math.abs(x) > 0.05 then
      g:add(m.Arrow(c, { c[1] - 0.6 * x, c[2], 0 }, { buff = 0, color = m.RED, stroke_width = 5, tip_length = 0.15 }))
    end
    if show_damping then
      local v = (x_of(tt + 0.01) - x) / 0.01
      if math.abs(v) > 0.1 then
        local d = { c[1], c[2] - 0.3, 0 }
        g:add(m.Arrow(d, { d[1] - 0.3 * v, d[2], 0 }, { buff = 0, color = m.PINK, stroke_width = 5, tip_length = 0.15 }))
      end
    end
    return g
  end)
  local wall = m.Line({ -6.5, eq[2] - 0.8, 0 }, { -6.5, eq[2] + 0.8, 0 }, { color = m.GREY_B, stroke_width = 4 })
  scene:add(wall, spring)
  tick(8)

  local kw = { font_size = 48 }
  local eq1 = C.tex('m @a = ', '-k @x', kw):to_edge(m.UP, 0.6)
  scene:section('The spring force', { source = 381 })
  show_spring_force = true
  tick(1.5, m.Write(eq1))
  tick(11.5)
  local eq2 = C.tex('m @a = ', '-k @x', ' - \\mu @v', kw):to_edge(m.UP, 0.6)
  scene:section('Damping', { source = 394 })
  show_damping = true
  tick(1.5, m.TransformMatchingTex(eq1, eq2))
  tick(10.5)
  local eq3 = C.tex('m @a', ' + \\mu @v', ' + k @x', ' = 0', kw):to_edge(m.UP, 0.6)
  scene:section('All on one side', { source = 406 })
  tick(1.5, m.TransformMatchingShapes(eq2, eq3, { path_arc = 30 * m.DEGREES }))
  tick(8.5)
  local guess = C.tex('@x = e^{@s@t}', kw):next_to(eq3, m.DOWN, 0.5)
  scene:section('Substituting e^{st}', { source = 416 })
  tick(1.5, m.FadeIn(guess, { shift = m.DOWN * 0.3 }))
  tick(17.5)
end
