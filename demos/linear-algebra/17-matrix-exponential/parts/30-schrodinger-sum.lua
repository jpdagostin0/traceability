-- SchrodingerSum: three wave functions of a quantum harmonic oscillator,
-- each spinning in the complex plane at its own rate (the i in
-- Schrodinger's equation makes the change perpendicular to the state), and
-- their sum. The 3D axes are drawn as a fixed oblique projection.
--
-- Adapted from 3Blue1Brown's "How (and why) to raise e to the power of a
-- matrix | DE6" (_2021/matrix_exp.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

local cos, sin, exp, sqrt = math.cos, math.sin, math.exp, math.sqrt

return function(scene)
  scene:section('Rotations in function space', { source = 1269 })
  scene:clear()
  -- Add title
  local equation_label = m.VGroup(m.TexText('Schrödinger equation:'),
    m.Tex('i', '\\hbar \\frac{\\partial}{\\partial t}', '|\\psi(t)\\rangle', '= \\hat{H}', '|\\psi(t)\\rangle',
      { font_size = 36 }))
  equation_label[2][3]:set_color(m.BLUE)
  equation_label[2][5]:set_color(m.BLUE)
  equation_label:arrange(m.RIGHT, m.MED_LARGE_BUFF)
  equation_label:set_width(m.FRAME_WIDTH - 1)
  equation_label:to_edge(m.UP)
  local i_part = equation_label[2][1]
  scene:add(equation_label)

  -- Axes: x along the screen, real part up, imaginary part into the
  -- screen, turned -30 degrees about the vertical and 10 about x.
  local ry, rx = -30 * m.DEGREES, 10 * m.DEGREES
  local function make_axes(center, scale)
    local ax = { center = center, scale = scale }
    function ax.c2p(x, y, z)
      local px, py, pz = x * 0.4 * scale, y * 0.625 * scale, z * 0.625 * scale
      local qx, qz = px * cos(ry) + pz * sin(ry), -px * sin(ry) + pz * cos(ry)
      local qy = py * cos(rx) - qz * sin(rx)
      return center + m.vec(qx, qy, 0)
    end
    ax.mob = m.VGroup(m.Line(ax.c2p(-5, 0, 0), ax.c2p(5, 0, 0), { stroke_width = 2 }),
      m.Line(ax.c2p(0, -1, 0), ax.c2p(0, 1, 0), { stroke_width = 2 }),
      m.Line(ax.c2p(0, 0, -1), ax.c2p(0, 0, 1), { stroke_width = 2 }))
    return ax
  end
  local lil = {}
  for k = 1, 3 do lil[k] = make_axes(m.vec(-4.5, 1.6 - 2.1 * k, 0), 1) end
  local big = make_axes(m.vec(2.5, -1.5, 0), 2)
  local brace = m.Brace(m.VGroup(lil[1].mob, lil[3].mob), m.RIGHT, { buff = m.MED_LARGE_BUFF })

  -- Graphs
  local funcs = {
    function(x, t) return exp(-x * x / 2), 0.5 * t end,
    function(x, t) return exp(-x * x / 2) * 2 * x / sqrt(2), 1.5 * t end,
    function(x, t) return -exp(-x * x / 2) * (2 - 4 * x * x) / sqrt(8), 2.5 * t end,
  }
  local function value(k, x, t)
    if k <= 3 then
      local mag, ph = funcs[k](x, t)
      return mag * cos(ph), mag * sin(ph)
    end
    local re, im = 0, 0
    for j = 1, 3 do
      local a, b = value(j, x, t)
      re, im = re + a, im + b
    end
    return re / 3, im / 3
  end
  local t0 = scene.time
  local fades = { m.ValueTracker(0), m.ValueTracker(1), m.ValueTracker(0), m.ValueTracker(0) }
  local colors = { m.BLUE, m.TEAL, m.GREEN, m.YELLOW }
  local zoomed = m.ValueTracker(1)
  local function axes_for(k)
    if k == 4 then return big end
    if k == 2 then
      local z = zoomed:get_value()
      local ax = make_axes(lil[2].center * (1 - z) + m.DOWN * z, 1 + z)
      return ax
    end
    return lil[k]
  end
  local graphs = m.always_redraw(function()
    local t = m.frame_time(t0) - t0
    local g = m.VGroup()
    for k = 1, 4 do
      local f = fades[k]:get_value()
      if f > 0.01 then
        local ax = axes_for(k)
        local pts = {}
        for i = 0, 60 do
          local x = -5 + 10 * i / 60
          local re, im = value(k, x, t)
          local p = ax.c2p(x, re, im)
          pts[#pts + 1] = { p[1], p[2], 0 }
        end
        g:add(m.VMobject(pts, { color = colors[k], stroke_width = 3, stroke_opacity = f }))
        for i = 0, 24 do
          local x = -5 + 10 * i / 24
          local re, im = value(k, x, t)
          g:add(m.Line(ax.c2p(x, 0, 0), ax.c2p(x, re, im), { color = colors[k], stroke_width = 2, stroke_opacity = 0.5 * f }))
        end
        if k == 2 then g:add(ax.mob) end
      end
    end
    return g
  end)
  scene:add(graphs)
  scene:wait(10)
  scene:section('A sum of rotations', { source = 1288 })
  scene:play(m.FadeIn(lil[1].mob), m.FadeIn(lil[3].mob), m.FadeIn(big.mob), m.ChangeValue(zoomed, 0), m.GrowFromCenter(brace),
    m.ChangeValue(fades[1], 1), m.ChangeValue(fades[3], 1), m.ChangeValue(fades[4], 1))
  scene:wait(10)
  scene:section('The role of i', { source = 1300 })
  scene:play(m.FlashAround(i_part, { color = m.RED }), i_part:animate():set_color(m.RED))
  scene:wait(27)
end
