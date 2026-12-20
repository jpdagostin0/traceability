-- DescribeSVG (_2019/diffyq/part4/staging.py).
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series?" (DE4,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- Where f(t) comes from: the program reads a path from an SVG file, a
-- chain of Bezier curves (here the eighth-note outline stands in for the
-- video's treble clef, and its anchor points for the curves' handles).
local m = require 'manim'
local S = require 'parts.shapes'
local IO = require 'parts.io'

return function(scene)
  scene:section('The path comes from an SVG', { source = 1251 })
  scene:clear()
  local plane = m.ComplexPlane({ x_range = { -4, 4, 1 }, y_range = { -2, 2, 1 }, x_length = 16, y_length = 8 })
  plane:add_coordinates(nil, nil, { font_size = 22 })
  scene:add(plane)
  local flat = S.place(S.eighth_note(), 6, m.RIGHT * 0.5)
  local f = IO.path_function(flat)
  local path = S.mob(flat, { color = m.YELLOW, stroke_width = 2 })
  scene:add(path)
  local a = m.ValueTracker(0)
  local dot = m.always_redraw(function() return m.Dot(f(a:get_value()), { color = m.PINK }) end)
  local LP = m.interpolate_color(m.PINK, m.WHITE, 0.25)
  local ft = m.Tex('f(t) = '):to_corner(m.UL)
  local z = m.always_redraw(function()
    local p = f(a:get_value())
    local x, y = p[1] / 2, p[2] / 2
    return m.Tex(string.format('%.3f %s %.3fi', x, y < 0 and '-' or '+', math.abs(y)), { color = LP })
      :next_to(ft, m.RIGHT)
  end)
  local rect = m.BackgroundRectangle(m.VGroup(ft, m.Tex('0.000 + 0.000i'):next_to(ft, m.RIGHT)))
  local brace = m.Brace(rect, m.DOWN)
  local question = m.TexText('Where is this defined?'):add_background_rectangle():next_to(brace, m.DOWN)
  local answer = m.TexText('Read in some .svg'):add_background_rectangle():next_to(question, m.DOWN, m.LARGE_BUFF)
  scene:add(rect, ft, z, question, brace, dot)
  scene:play(m.ChangeValue(a, 1, { rate_func = function(t) return 0.3 * m.there_and_back(t) end }), { run_time = 5 })
  scene:wait()
  scene:play(m.FadeIn(answer, { shift = m.UP }))
  -- CurvesAsSubmobjects: the outline cut into pieces, spaced apart.
  local parts = m.VGroup()
  local n = #flat / 3
  local per = 6
  for k = 0, n - 1, per do
    local pts = {}
    for j = k, math.min(n, k + per) do
      local i = (j % n) * 3
      pts[#pts + 1] = { flat[i + 1], flat[i + 2], 0 }
    end
    parts:add(m.VMobject(pts, { color = m.GREEN, stroke_width = 3 }))
  end
  scene:play(m.FadeOut(path), m.FadeOut(dot), m.FadeIn(parts))
  parts:save_state()
  local target = parts:copy()
  target:space_out_submobjects(1.3)
  for _, part in ipairs(target.submobjects) do part:shift(m.RIGHT * (0.2 * part:get_center()[1])) end
  target:move_to(parts)
  scene:play(m.Transform(parts, target))
  local indicators = m.VGroup()
  for _, part in ipairs(parts.submobjects) do
    local s, e = part:get_start(), part:get_end()
    indicators:add(m.Dot(s, { radius = 0.025 }), m.Dot(e, { radius = 0.025 }))
    local h1, h2 = s + (e - s) * 0.33 + m.vec(0.08, 0.08, 0), e + (s - e) * 0.33 + m.vec(-0.08, 0.08, 0)
    indicators:add(m.Dot(h1, { radius = 0.025, color = m.YELLOW }), m.Dot(h2, { radius = 0.025, color = m.YELLOW }))
    indicators:add(m.Line(s, h1, { stroke_width = 1 }), m.Line(e, h2, { stroke_width = 1 }))
  end
  scene:play(m.Create(indicators, { lag_ratio = 0.5, run_time = 3 }))
  scene:wait()
  scene:play(m.FadeOut(indicators), m.Restore(parts))
end
