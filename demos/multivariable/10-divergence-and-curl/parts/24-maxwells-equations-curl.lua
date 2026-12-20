-- MaxwellsEquations (third part): the two curl equations, how each field
-- changes with the curl of the other; a puzzled pi creature.
--
-- Adapted from 3Blue1Brown's "Divergence and curl" (_2018/div_curl.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local D = require 'parts.div_curl'
local X = require 'parts.maxwell'

return function(scene, ctx)
  scene:section('The curl equations', { source = 433 })
  scene:clear()
  local s = ctx.maxwell
  scene:add(s.title, s.defs, s.equations)
  local equations = s.equations
  -- circle_curl_equations
  local curl_eqs = m.VGroup(equations[3], equations[4])
  local rect = m.SurroundingRectangle(curl_eqs)
  local randy = m.Randolph({ height = 2 })
  randy:flip()
  randy:next_to(rect, m.RIGHT, m.MED_SMALL_BUFF, m.DOWN)
  randy:look_at(rect)
  scene:play(equations[2]:animate():set_opacity(X.FADED_OPACITY), curl_eqs:animate():set_opacity(1))
  scene:play(m.Create(rect))
  randy:change_mode('confused')
  scene:play(m.FadeIn(randy))
  scene:play(m.Blink(randy))
  scene:play(randy:animate():look_at(m.RIGHT * 2))
  scene:wait(3)
  scene:play(m.FadeOut(rect), randy:animate():change('pondering', rect))
  scene:wait()
  scene:play(m.Blink(randy))
  scene:wait()
end
