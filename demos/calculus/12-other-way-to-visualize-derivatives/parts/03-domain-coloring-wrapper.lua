-- DomainColoringWrapper: "Complex -> Complex" over a frame. The clip it
-- frames in the video is a complex plane, grid and yellow dots at the
-- Gaussian integers, axes labelled every 4 (measured on the video).
--
-- Adapted from 3Blue1Brown's "The other way to visualize derivatives"
-- (_2018/alt_calc.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local W = require 'parts.wrapper'

--- The framed clip: the complex plane with a dot at every lattice point,
--- laid out in the 16:9 screen of height `h` centred at `center`.
local function complex_plane_clip(center, h)
  local u = h / 6 * 0.298
  local origin = center + m.vec(-2.24, -1.6, 0) * (h / 6)
  local function at(x, y) return origin + m.vec(x * u, y * u, 0) end
  local x0, x1, y0, y1 = -10, 25, -4, 15
  local clip = m.VGroup()
  for x = x0, x1 do
    local line = m.Line(at(x, y0 - 0.6), at(x, y1 + 0.4))
    line:set_stroke(x == 0 and m.WHITE or m.GREY_B, x == 0 and 2 or 1, x == 0 and 1 or 0.5)
    clip:add(line)
  end
  for y = y0, y1 do
    local line = m.Line(at(x0 - 0.4, y), at(x1 + 0.4, y))
    line:set_stroke(y == 0 and m.WHITE or m.GREY_B, y == 0 and 2 or 1, y == 0 and 1 or 0.5)
    clip:add(line)
  end
  for x = x0, x1 do
    for y = y0, y1 do clip:add(m.Dot(at(x, y), { radius = 0.025, color = m.YELLOW })) end
  end
  for x = -8, 20, 4 do
    if x ~= 0 then
      local label = m.Tex(tostring(x), { font_size = 18 })
      label:next_to(at(x, 0), m.DOWN, 0.06)
      label:add_background_rectangle()
      clip:add(label)
    end
  end
  for y = -4, 12, 4 do
    if y ~= 0 then
      local label = m.Tex(tostring(y) .. 'i', { font_size = 18 })
      label:next_to(at(0, y), m.LEFT, 0.06)
      label:add_background_rectangle()
      clip:add(label)
    end
  end
  return clip
end

return function(scene)
  scene:section('Complex to complex', { source = 50 })
  scene:clear()
  -- Where W.play puts its screen (a 6 tall ScreenRectangle under the title).
  local title = m.TexText('Complex $\\rightarrow$ Complex')
  title:to_edge(m.UP)
  local screen = m.ScreenRectangle({ height = 6 })
  screen:next_to(title, m.DOWN)
  scene:add(complex_plane_clip(screen:get_center(), 6))
  W.play(scene, 'Complex $\\rightarrow$ Complex', { wait_time = 1 })
end
