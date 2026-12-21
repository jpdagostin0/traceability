-- MaxwellsEquations (third part): the two curl equations, how each field
-- changes with the curl of the other; a puzzled pi creature.
--
-- Adapted from 3Blue1Brown's "Divergence and curl" (_2018/div_curl.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local D = require 'parts.div_curl'
local X = require 'parts.maxwell'

-- The video cuts a 3D clip of a changing field curling around a loop
-- (IllustrateEMCurlEquations, rendered outside manim) into a screen beside
-- the boxed curl equations; a still of it stands in.
local function curl_still()
  local g = m.VGroup()
  local o = m.vec(-0.9, -0.6, 0)
  local axes = m.VGroup(
    m.Arrow(o + m.vec(-1.4, 0.15, 0), o + m.vec(3.2, -0.25, 0), { buff = 0, stroke_width = 2, color = m.GREY_B, tip_length = 0.15 }),
    m.Arrow(o + m.vec(0, -1.1, 0), o + m.vec(0, 2.6, 0), { buff = 0, stroke_width = 2, color = m.GREY_B, tip_length = 0.15 }),
    m.Line(o + m.vec(0.45, 0.6, 0), o + m.vec(-0.7, -0.95, 0), { stroke_width = 2, color = m.GREY_B }))
  g:add(axes)
  local c, rx, ry = m.vec(0.4, 0.75, 0), 0.75, 0.25
  local loop = m.VGroup()
  local n = 8
  for k = 0, n - 1 do
    local a0, a1 = 2 * math.pi * k / n, 2 * math.pi * (k + 0.55) / n
    local p0 = c + m.vec(rx * math.cos(a0), ry * math.sin(a0), 0)
    local p1 = c + m.vec(rx * math.cos(a1), ry * math.sin(a1), 0)
    loop:add(m.Arrow(p0, p1, { buff = 0, stroke_width = 3, color = m.BLUE_C, tip_length = 0.1 }))
  end
  g:add(loop)
  g:add(m.Arrow(c + m.UP * 0.3, c + m.DOWN * 0.5, { buff = 0, color = m.YELLOW, stroke_width = 4, tip_length = 0.15 }))
  return g
end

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
  local screen = m.Screen({ height = 3.3, content = curl_still })
  screen:move_to(m.vec(2.5, 0.5, 0))
  scene:play(randy:animate():look_at(m.RIGHT * 2), m.FadeIn(screen))
  scene:wait(3)
  scene:play(m.FadeOut(rect), randy:animate():change('pondering', rect))
  scene:wait()
  scene:play(m.Blink(randy))
  scene:wait()
end
