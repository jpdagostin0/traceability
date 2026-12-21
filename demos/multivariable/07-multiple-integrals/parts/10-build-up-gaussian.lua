-- AltBuildUpGaussian: peeling the normal distribution's formula down to e^{-x^2}.
--
-- Adapted from 3Blue1Brown's "Why pi is in the normal distribution (beyond
-- integral tricks)" (_2023/clt/main.py BuildUpGaussian, used as AltBuildUpGaussian in _2023/gauss_int/integral.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
--
-- Only its first beat (the formula peeled back to e^x and rebuilt as far as
-- e^{-x^2}) is in this video; the later beats (the spread c, other bases) are not.
local m = require 'manim'
local C = require 'parts.common'

local exp, sqrt, PI = math.exp, math.sqrt, math.pi
local unpack = unpack or table.unpack

local function gauss_func(x, mu, sigma)
  return 1 / (sigma * sqrt(2 * PI)) * exp(-0.5 * ((x - mu) / sigma) ^ 2)
end

return function(scene)
  -- The clip plays in parts/09's screen, under its title.
  scene:section('The bell curve\'s formula', { source = 137 })
  scene:clear()
  C.last_video_screen(scene, C.last_video_frame)
  -- get_axes: a plane over the frame, (0, -1) at the bottom edge.
  local axes = m.NumberPlane({ x_range = { -4, 4, 1 }, y_range = { -1, 2, 1 }, width = m.FRAME_WIDTH, height = 6,
    background_line_style = { stroke_color = m.GREY_A, stroke_width = 2, stroke_opacity = 0.5 } })
  axes:shift(m.vec(0, -m.FRAME_HEIGHT / 2, 0) - axes:c2p(0, -1))
  axes.x_axis:add_numbers()
  local bell_graph = axes:plot(function(x) return gauss_func(x, 0, 0.5) end, { color = m.YELLOW, stroke_width = 3 })
  scene:add(axes, bell_graph)

  local kw = { font_size = 72, tex_to_color_map = { ['\\mu'] = m.PINK, ['\\sigma'] = m.RED } }
  local texs = {
    'e^x', 'e^{-x}', 'e^{-x^2}', 'e^{-{1 \\over 2} x^2}',
    '{1 \\over \\sqrt{2\\pi}} e^{-{1 \\over 2} x^2}',
    '{1 \\over \\sigma \\sqrt{2\\pi}} e^{-{1 \\over 2} \\left({x \\over \\sigma}\\right)^2}',
    '{1 \\over \\sigma \\sqrt{2\\pi}} e^{-{1 \\over 2} \\left({x - \\mu \\over \\sigma}\\right)^2}',
  }
  -- tex_to_color_map would split sigma and mu out of a left/right pair,
  -- typesetting unbalanced parts (a white error bar): colour those whole.
  local hex = { ['\\mu'] = string.format('#%06X', m.PINK), ['\\sigma'] = string.format('#%06X', m.RED) }
  local formulas = {}
  for i, t in ipairs(texs) do
    if t:find('\\left', 1, true) then
      formulas[i] = C.ctex(t, { font_size = kw.font_size }, hex)
    else
      formulas[i] = m.Tex(t, kw)
    end
  end

  local morty = m.Mortimer()
  morty:to_edge(m.DOWN):shift(3 * m.RIGHT)

  local full = formulas[#formulas]
  if full:get_height() > 1.25 then full:set_height(1.25) end
  full:to_edge(m.UP)
  scene:add(full)
  scene:play(m.FlashAround(full, { run_time = 2, time_width = 1.5 }))
  scene:wait()
  local spot = morty:get_corner(m.UL) + 0.4 * m.UP
  scene:play(
    m.FadeOut(axes, { shift = 2 * m.DOWN }),
    m.FadeOut(bell_graph, { shift = m.DOWN }),
    m.FadeIn(morty),
    m.ApplyMethod(full, function(f) f:next_to(spot, m.UP) end)
  )
  for i = #formulas, 2, -1 do
    formulas[i - 1]:next_to(spot, m.UP)
    scene:play(m.TransformMatchingTex(formulas[i], formulas[i - 1]))
  end
  local graph = axes:plot(exp, { color = m.YELLOW, stroke_width = 3, clip = true })
  scene:play(
    m.ApplyMethod(formulas[1], function(f) f:center():to_edge(m.UP) end),
    m.FadeIn(axes, { shift = 3 * m.UP }),
    m.FadeOut(morty, { shift = m.DOWN })
  )
  scene:wait()

  -- Show decay, then both directions, then e^{-x^2}.
  local top = {}
  for i = 1, 3 do top[i] = m.Tex(texs[i], kw):center():to_edge(m.UP) end
  scene:remove(formulas[1])
  scene:add(top[1])
  scene:play(m.Create(graph))
  scene:wait()
  local decay = axes:plot(function(x) return exp(-x) end, { color = m.YELLOW, stroke_width = 3, clip = true })
  scene:play(m.TransformMatchingTex(top[1], top[2]), m.Transform(graph, decay, { run_time = 2 }))
  scene:wait(2)
  local abs_formula = m.Tex('e^{-|x|}', kw):to_edge(m.UP)
  local abs_graph = axes:plot(function(x) return exp(-math.abs(x)) end, { color = m.YELLOW, stroke_width = 3 })
  scene:play(m.TransformMatchingTex(top[2], abs_formula), m.Transform(graph, abs_graph))
  scene:wait()
  scene:play(m.Flash(axes:c2p(0, 1)))
  scene:wait()
  local smooth_graph = axes:plot(function(x) return exp(-x * x) end, { color = m.YELLOW, stroke_width = 3 })
  scene:play(m.TransformMatchingTex(abs_formula, top[3]), m.Transform(graph, smooth_graph))
  scene:wait()
  -- The area under it is root pi, divided out to make a distribution (the
  -- clip's next beat, as the video shows it).
  scene:section('Dividing out root pi', { source = 156 })
  local function area_under(f)
    local pts = { axes:c2p(-4, 0) }
    for i = 0, 160 do
      local x = -4 + 8 * i / 160
      pts[#pts + 1] = axes:c2p(x, f(x))
    end
    pts[#pts + 1] = axes:c2p(4, 0)
    local area = m.Polygon(unpack(pts))
    area:set_fill(m.YELLOW, 0.5):set_stroke(m.YELLOW, 0)
    return area
  end
  local function area_label(tex)
    local label = m.Tex(tex, { font_size = 60 })
    label:move_to(axes:c2p(1.9, 1.35))
    local arrow = m.Arrow(label:get_corner(m.DL), axes:c2p(0.3, 0.35), { buff = 0.1 })
    return m.VGroup(label, arrow)
  end
  local area = area_under(function(x) return exp(-x * x) end)
  local root_pi = area_label('\\text{Area} = \\sqrt{\\pi}')
  scene:play(m.FadeIn(area), m.FadeIn(root_pi))
  scene:wait(2)
  local scaled = m.Tex('{1 \\over \\sqrt{\\pi}} e^{-x^2}', kw):to_edge(m.UP)
  local f1 = function(x) return exp(-x * x) / sqrt(PI) end
  local one = area_label('\\text{Area} = 1')
  scene:play(m.TransformMatchingTex(top[3], scaled),
    m.Transform(graph, axes:plot(f1, { color = m.YELLOW, stroke_width = 3 })),
    m.Transform(area, area_under(f1)), m.ReplacementTransform(root_pi, one), { run_time = 2 })
  scene:wait(8)
  local general = C.ctex('{1 \\over \\sigma \\sqrt{2\\pi}} e^{-{1 \\over 2} \\left({x \\over \\sigma}\\right)^2}',
    { font_size = kw.font_size }, hex)
  general:to_edge(m.UP)
  local f2 = function(x) return gauss_func(x, 0, 0.98) end
  scene:play(m.FadeOut(scaled), m.FadeIn(general),
    m.Transform(graph, axes:plot(f2, { color = m.YELLOW, stroke_width = 3 })),
    m.Transform(area, area_under(f2)), { run_time = 2 })
  scene:wait(13)
end
