-- PlanForThisVideo (a TeacherStudentsScene): "But what is e^M?" and
-- "And who cares?". The pi creatures are stand-ins (manim/creatures.lua).
--
-- Adapted from 3Blue1Brown's "How (and why) to raise e to the power of a
-- matrix | DE6" (_2021/matrix_exp.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

local F = require 'parts.phase_flow_scene'

return function(scene)
  scene:section('But what is e to the M?', { source = 61 })
  scene:clear()
  -- LaterWrapper: "Later..." over a screen (a still of the Romeo and Juliet
  -- scene stands in for the footage), then (editing) a preview of the
  -- [[0, 1], [1, 0]] flow, 1:05.7 to 1:18.7.
  local later = m.Text('Later...')
  later:to_edge(m.UP)
  local screen = m.Screen({ height = 6.2, color = m.BLUE_D, buff = 0, content = function()
    local g = m.VGroup()
    local eqs = m.Tex('\\frac{dx}{dt} = -y(t) \\qquad \\frac{dy}{dt} = x(t)'):scale(0.6)
    eqs:move_to(m.UP * 2.2)
    local j = m.Randolph({ height = 1.1, color = m.BLUE_B }):move_to(m.vec(-1.2, -1, 0))
    local r = m.Randolph({ height = 1.1, color = m.BLUE_D }):flip():move_to(m.vec(1.2, -1, 0))
    local jl = m.TexText('Juliet'):scale(0.5):next_to(j, m.DOWN, 0.1)
    local rl = m.TexText('Romeo'):scale(0.5):next_to(r, m.DOWN, 0.1)
    g:add(eqs, j, r, jl, rl)
    return g
  end })
  screen:next_to(later, m.DOWN)
  scene:add(m.FullScreenRectangle({ fill_color = m.GREY_E, fill_opacity = 1 }), later, screen.frame, screen.content)
  scene:wait(4.7)
  -- The video's preview: a wider plane, time running at 0.1 per second.
  F.play(scene, { { 0, 1 }, { 1, 0 } }, 13, { inset = true, x_range = { -8, 8 }, y_range = { -4, 4 },
    slow_factor = 0.1 })
  scene:clear()
  F.reset_camera(scene)
  local staging = m.TeacherStudents(scene)
  local s = staging:get_students()
  local s0, s1, s2 = s[1], s[2], s[3]
  scene:add(staging:get_pi_creatures())
  scene:play(m.PiCreatureSays(s0, m.TexText('But what\\\\is $e^{M}$?'), { target_mode = 'raise_left_hand' }),
    s1:animate():change('erm', m.UL), s2:animate():change('pondering', m.UL))
  scene:wait()
  scene:play(m.PiCreatureSays(s2, m.TexText('And who cares?'), { target_mode = 'sassy' }),
    s1:animate():change('hesitant', m.UL), staging:get_teacher():animate():change('guilty'))
  -- The bubbles stay up until the cut to the next scene.
  scene:wait()
end
