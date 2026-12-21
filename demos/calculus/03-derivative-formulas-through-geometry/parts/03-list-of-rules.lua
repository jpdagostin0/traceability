-- ListOfRules: a list of derivative rules, and a tired pi creature.
--
-- Adapted from 3Blue1Brown's "Derivative formulas through geometry"
-- (_2017/eoc/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('A list of rules', { source = 67 })
  scene:clear()
  local s = m.PiCreatureScene(scene, { use_morty = false })
  local pi = s.pi_creature
  scene:add(pi)
  local rules = m.VGroup(
    m.Tex('\\frac{d}{dx} x^n = nx^{n-1}'),
    m.Tex('\\frac{d}{dx} \\sin(x) = \\cos(x)'),
    m.Tex('\\frac{d}{dx} \\cos(x) = -\\sin(x)'),
    m.Tex('\\frac{d}{dx} a^x = \\ln(a) a^x'),
    m.Tex('\\vdots'))
  rules:arrange(m.DOWN, m.MED_LARGE_BUFF, { aligned_edge = m.LEFT })
  rules[5]:shift(m.RIGHT * m.MED_LARGE_BUFF)
  rules:set_height(m.FRAME_HEIGHT - 1)
  rules:next_to(pi, m.RIGHT)
  rules:to_edge(m.DOWN)
  scene:play(m.Write(rules), pi:animate():change_mode('pleading'))
  s:change_mode('tired')
  scene:wait()

  -- The video then previews the chapter's pictures (an edit, not a Scene
  -- class): the square x^2 growing by dx, then sine on the unit circle.
  scene:wait(math.max(0, 84 - scene.time))
  scene:clear()
  local x, dx = 3, 0.3
  local square = m.Square({ side_length = x, stroke_width = 0, fill_color = m.GREEN, fill_opacity = 0.75 })
  square:move_to(m.LEFT * 4.6 + m.UP * 1.7)
  local function strip(w, h)
    return m.Rectangle({ width = w, height = h, stroke_width = 0, fill_color = m.YELLOW, fill_opacity = 0.75 })
  end
  local right, bottom, corner = strip(dx, x), strip(x, dx), strip(dx, dx)
  right:next_to(square, m.RIGHT, m.SMALL_BUFF / 2)
  bottom:next_to(square, m.DOWN, m.SMALL_BUFF / 2)
  corner:next_to(square, m.DR, m.SMALL_BUFF / 2)
  local x2 = m.Tex('x^2'):move_to(square)
  local x_brace = m.Brace(square, m.DOWN)
  local x_label = x_brace:get_tex('x')
  local side_brace = m.Brace(m.VGroup(square, right), m.RIGHT)
  local side_label = side_brace:get_tex('x')
  local dx_brace = m.Brace(corner, m.DOWN)
  local dx_label = dx_brace:get_tex('dx'):set_color(m.BLUE_B)
  local fx = m.Tex('f(x) = x^2'):move_to(m.LEFT * 0.6 + m.UP * 3.3)
  local df = m.Tex('df', '='):set_color(m.YELLOW)
  df[2]:set_color(m.WHITE)
  df:next_to(fx, m.DOWN, m.LARGE_BUFF, m.LEFT):shift(m.DOWN * 0.6)
  local row = m.VGroup(right:copy(), m.Tex('+'), right:copy(), m.Tex('+'), corner:copy())
  row:arrange(m.RIGHT, m.MED_SMALL_BUFF):next_to(df, m.RIGHT)
  local morty = m.Mortimer():set_height(2.2):move_to(m.LEFT * 0.6 + m.DOWN * 2.6)
  scene:add(fx, morty)
  scene:play(m.FadeIn(square), m.Write(x2), m.GrowFromCenter(x_brace), m.Write(x_label),
    morty:animate():change('pondering', square))
  scene:wait()
  scene:play(m.FadeIn(right), m.FadeIn(bottom), m.FadeIn(corner), m.GrowFromCenter(side_brace),
    m.Write(side_label), m.GrowFromCenter(dx_brace), m.Write(dx_label))
  scene:wait()
  scene:play(m.Write(df))
  scene:play(m.ReplacementTransform(right:copy(), row[1]), m.ReplacementTransform(bottom:copy(), row[3]),
    m.ReplacementTransform(corner:copy(), row[5]), m.Write(row[2]), m.Write(row[4]), { run_time = 2 })
  scene:play(m.Blink(morty))
  scene:wait(math.max(0, 98 - scene.time))

  scene:remove(morty, pi)
  scene:clear()
  local center, radius, theta = m.LEFT * 3 + m.DOWN * 0.5, 2.2, math.pi / 3
  local axes = m.VGroup(m.Line(center + m.LEFT * 3, center + m.RIGHT * 9, { color = m.GREY_B, stroke_width = 2 }),
    m.Line(center + m.DOWN * 3, center + m.UP * 3.5, { color = m.GREY_B, stroke_width = 2 }))
  local circle = m.Circle({ radius = radius, color = m.BLUE }):move_to(center)
  local p = center + m.RIGHT * radius * math.cos(theta) + m.UP * radius * math.sin(theta)
  local radial = m.Line(center, p, { color = m.WHITE })
  local height = m.Line(m.RIGHT * p[1] + m.UP * center[2], p, { color = m.RED })
  local arc = m.Arc({ radius = 0.5, start_angle = 0, angle = theta, color = m.YELLOW }):shift(center)
  local theta_label = m.Tex('\\theta'):set_color(m.YELLOW):next_to(arc, m.RIGHT, m.SMALL_BUFF):shift(m.UP * 0.15)
  local f = m.Tex('f(\\theta) = \\sin(\\theta)'):to_corner(m.UL)
  scene:play(m.FadeIn(m.VGroup(axes, circle, f)), m.Create(radial), m.Create(arc), m.Write(theta_label))
  scene:play(m.Create(height))
  scene:wait(math.max(0, 104.5 - scene.time))
end
