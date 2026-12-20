-- RoleOfCalculus: no integrals needed to reach the sphere; the arrow turns
-- round, the sphere leading the way to calculus.
--
-- Adapted from 3Blue1Brown's "But why is a sphere's surface area four times
-- its shadow?" (_2018/sphere_area.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local DEG = m.DEGREES

return function(scene)
  scene:section('Calculus without the jargon', { source = 605 })
  scene:clear()
  C.flat_camera(scene)
  local calc = m.Tex('\\int', '\\int')
  calc:space_out_submobjects(0.4)
  calc:scale(2)
  local arrow = m.Arrow(m.ORIGIN, 2 * m.RIGHT, { buff = 0, color = m.WHITE })
  local sphere = C.get_sphere()
  sphere:rotate(70 * DEG, { axis = m.LEFT })
  local group = m.VGroup(calc, arrow, sphere)
  group:arrange(m.RIGHT)
  group:shift(0.5 * m.RIGHT)
  local cross = m.Cross(m.VGroup(calc, arrow), { stroke_width = 10 })

  scene:add(calc, arrow)
  scene:play(m.Write(sphere))
  scene:wait()
  scene:play(m.Create(cross))
  scene:wait()
  local s_target = sphere:copy():next_to(m.ORIGIN, m.LEFT, 1.0)
  local a_target = arrow:copy():move_to(m.ORIGIN, m.LEFT)
  local c_target = calc:copy():next_to(m.ORIGIN, m.RIGHT, 2.25)
  scene:play(
    m.Transform(sphere, s_target, { path_arc = math.pi }),
    m.Transform(arrow, a_target, { path_arc = math.pi }),
    m.Transform(calc, c_target, { path_arc = math.pi }),
    m.FadeOut(cross),
    { run_time = 2 }
  )
  scene:wait(8)
end
