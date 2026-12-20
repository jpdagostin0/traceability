-- ComplexExtension: a complex function with a derivative, known on a small
-- domain, either has no such extension or exactly one: the analytic
-- continuation.
--
-- Adapted from 3Blue1Brown's "But what is a Laplace Transform?" (_2025/laplace/main_equations.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local L = require 'parts.laplace'

local function f(x, y)
  -- -0.05 i z^3
  local a, b = x * x - y * y, 2 * x * y
  local c, d = L.cmul(a, b, x, y)
  return 0.05 * d, -0.05 * c
end

return function(scene)
  scene:section('Extending a complex function', { source = 1305 })
  scene:clear()
  L.flat(scene)
  local input = L.plane({ -3, 3 }, { -3, 3 }, { width = 5, labels = false, line_opacity = 0.5 })
  local output = L.plane({ -3, 3 }, { -3, 3 }, { width = 5, labels = false, line_opacity = 0.5 })
  m.VGroup(input, output):arrange(m.RIGHT, 1.5)
  scene:add(input, output)
  -- Grids of little squares, mapped point by point.
  local function squares(plane, x0, y0, w, h, density, color, skip)
    local g, mapped = m.VGroup(), m.VGroup()
    local d = 1 / density
    for i = 0, w * density - 1 do
      for j = 0, h * density - 1 do
        local x, y = x0 + i * d, y0 + j * d
        if not (skip and skip(x + d / 2, y + d / 2)) then
          local pts, mpts = {}, {}
          local corners = { { x, y }, { x + d, y }, { x + d, y + d }, { x, y + d } }
          for k = 1, 4 do
            local a, b = corners[k], corners[k % 4 + 1]
            for q = 0, 3 do
              local px, py = a[1] + (b[1] - a[1]) * q / 4, a[2] + (b[2] - a[2]) * q / 4
              pts[#pts + 1] = plane:n2p(px, py)
              mpts[#mpts + 1] = output:n2p(f(px, py))
            end
          end
          local style = { fill_color = color, fill_opacity = 1, stroke_color = m.WHITE, stroke_width = 0.5 }
          pts[#pts + 1] = style
          mpts[#mpts + 1] = style
          g:add(m.Polygon(unpack(pts)))
          mapped:add(m.Polygon(unpack(mpts)))
        end
      end
    end
    return g, mapped
  end
  local domain, mapped = squares(input, 0.2, 0.2, 2, 1, 5, m.BLUE_E)
  local arrow = m.CurvedArrow(domain:get_top() + 0.2 * m.UP, mapped:get_top() + 0.2 * m.UP, { angle = -90 * L.DEG })
  arrow:set_color(m.TEAL)
  local label = m.Tex('f(z)'):next_to(arrow, m.UP, m.SMALL_BUFF)
  scene:add(domain)
  scene:play(m.Create(arrow), m.Write(label), m.TransformFromCopy(domain, mapped, { path_arc = -90 * L.DEG }), { run_time = 3 })
  -- An extension.
  scene:section('An extension', { source = 1316 })
  local dark_red = m.interpolate_color(m.RED_E, m.BLACK, 0.5)
  local function inside(x, y) return x > 0.2 and x < 2.2 and y > 0.2 and y < 1.2 end
  local ext, mext = squares(input, -1, -1 + 1, 4, 2, 5, dark_red, inside)
  scene:play(m.FadeIn(ext, { lag_ratio = 0.01 }))
  scene:wait()
  scene:play(m.TransformFromCopy(ext, mext, { path_arc = -90 * L.DEG }), { run_time = 3 })
  scene:wait()
  -- Two possibilities.
  scene:section('One of two things', { source = 1327 })
  local poss = m.VGroup(m.Text('1) There is no such extension', { font_size = 48 }),
    m.Text('2) There is only one extension', { font_size = 48 }))
  poss:arrange(m.DOWN, m.MED_LARGE_BUFF, { aligned_edge = m.LEFT })
  poss:next_to(m.VGroup(input, output), m.UP, m.LARGE_BUFF)
  L.reorient(scene, 0, 0, { 0, 1.5, 0 }, 9, 1)
  scene:play(m.FadeIn(poss[1], { lag_ratio = 0.1 }))
  scene:wait(2)
  scene:play(m.FadeIn(poss[2], { lag_ratio = 0.1 }))
  local underline = m.Line(poss[2]:get_corner(m.DL), poss[2]:get_corner(m.DR), { color = m.YELLOW, stroke_width = 3 })
  scene:play(m.Create(underline))
  scene:wait(2)
  -- Analytic continuation.
  scene:section('Analytic continuation', { source = 1340 })
  local words = m.Text('Analytic Continuation', { font_size = 60 }):next_to(output, m.UP, m.MED_LARGE_BUFF)
  local darkest = m.interpolate_color(m.RED_E, m.BLACK, 0.9)
  local function in_ext(x, y) return x > -1 and x < 3 and y > -1 and y < 1 end
  local big, mbig = squares(input, -3, -3, 6, 6, 2, darkest, in_ext)
  scene:play(m.FadeOut(poss), m.FadeOut(underline), m.Write(words))
  scene:play(m.FadeIn(big, { lag_ratio = 0.02 }), m.FadeIn(mbig, { lag_ratio = 0.02 }), { run_time = 5 })
end
