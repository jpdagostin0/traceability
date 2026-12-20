-- BreakingSecondOrderIntoTwoFirstOrder (staging.py): one
-- second order equation becomes a system of two first order ones, and
-- theta-dot gets its own name, omega.
--
-- Adapted from 3Blue1Brown's "Differential equations, a tourist's guide"
-- (_2019/diffyq/part1/ of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local TH, THD, THDD = C.col(m.BLUE, '\\theta'), C.col(m.YELLOW, '\\dot\\theta'), C.col(m.RED, '\\ddot\\theta')
local OM = C.col(m.YELLOW, '\\omega')

local function vector_symbol(a, b) return C.get_vector_symbol(a, b):scale(0.9) end

local function system(t1, t2)
  local g = m.VGroup(m.Tex('{d \\over dt}', { display = true }), vector_symbol(t1 .. '(t)', t2 .. '(t)'), m.Tex('='),
    vector_symbol(t2 .. '(t)', '-\\mu ' .. t2 .. '(t) - (g / L)\\sin\\big(' .. t1 .. '(t)\\big)'))
  g:arrange(m.RIGHT)
  return g
end

return function(scene)
  scene:section('Two first order equations', { source = 896 })
  scene:clear()
  local ode = m.Tex(THDD .. '(t)', '=', '-\\mu ' .. THD .. '(t) - (g / L)\\sin\\big(' .. TH .. '(t)\\big)')
  local so_word = m.TexText('Second order ODE'):to_edge(m.UP)
  local sys_word = m.TexText('System of two first order ODEs'):move_to(m.ORIGIN)
  ode:next_to(so_word, m.DOWN)
  local system1 = system(TH, THD):next_to(sys_word, m.DOWN)
  local system2 = system(TH, OM):move_to(system1)
  scene:add(ode)
  scene:play(m.FadeIn(so_word, { shift = 0.5 * m.DOWN }))
  scene:play(m.TransformFromCopy(ode[3], system1[4]:get_entries()[2]), m.TransformFromCopy(ode[2], system1[3]),
    m.TransformFromCopy(ode[1], m.VGroup(system1[1], system1[2]:get_entries()[2])))
  scene:play(m.FadeIn(system1[2]:get_brackets()), m.FadeIn(system1[2]:get_entries()[1]),
    m.FadeIn(system1[4]:get_brackets()), m.FadeIn(system1[4]:get_entries()[1]))
  scene:add(system1)
  scene:play(m.FadeInFromDown(sys_word))
  scene:play(m.ShowCreationThenDestruction(m.SurroundingRectangle(system1[2]:get_entries()[2], { color = m.PINK })),
    m.ShowCreationThenDestruction(m.SurroundingRectangle(system1[4]:get_entries()[1], { color = m.PINK })))
  scene:section('Calling it omega', { source = 904 })
  scene:play(m.ReplacementTransform(system1, system2))
  scene:wait(5)
  scene:section('A common trick', { source = 914 })
  scene:wait(3)
end
