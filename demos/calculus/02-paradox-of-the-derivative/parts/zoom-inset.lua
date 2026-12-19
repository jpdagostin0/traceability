-- The ZoomedScene of DsOverDtGraphically and TinyMovement, drawn by hand: a
-- small frame on the main picture and a display in the upper right showing
-- what is inside the frame magnified. The display content is rebuilt at
-- display scale (curve, lines, braces and labels at normal stroke widths),
-- as manim's zoomed camera rendered it at its own resolution; the
-- library's ZoomedScene magnifies strokes along with everything else.
--
-- Adapted from 3Blue1Brown's "The paradox of the derivative"
-- (_2017/eoc/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local G = require 'parts.graph-car'

local Z = {}

Z.DISPLAY_SIZE = 3

--- The display: an opaque square with a white border in the upper right.
function Z.display()
  local s = Z.DISPLAY_SIZE
  local backing = m.Rectangle({ width = s, height = s, stroke_width = 0, fill_color = m.BLACK, fill_opacity = 1 })
  local border = m.Rectangle({ width = s, height = s, color = m.WHITE, stroke_width = 3 })
  local display = m.VGroup(backing, border)
  display:to_corner(m.UR, m.MED_SMALL_BUFF)
  return display
end

--- The frame on the main picture: centre `center`, `zoom` times smaller
--- than the display.
function Z.frame(center, zoom)
  local w = Z.DISPLAY_SIZE / zoom
  return m.Rectangle({ width = w, height = w, color = m.WHITE, stroke_width = 2 }):move_to(center)
end

--- Maps a main-picture point inside the frame onto the display.
function Z.mapper(display, center, zoom)
  local dc = display:get_center()
  return function(p) return dc + (m.tovec(p) - center) * zoom end
end

--- DsOverDtGraphically's magnified ds/dt group: the graph of `f` on `axes`
--- around times `t` and `t + dt`, the run dt (yellow) and rise ds (blue)
--- with braces and labels, seen through a frame `zoom` times smaller than
--- the display, centred between the two points. Returns the inset group
--- (curve, dt part, ds part) and the frame.
function Z.ds_dt_inset(display, axes, f, t, dt, zoom)
  local p1 = axes:c2p(t, f(t))
  local p2 = axes:c2p(t + dt, f(t + dt))
  local center = (p1 + p2) / 2
  local map = Z.mapper(display, center, zoom)
  local half = Z.DISPLAY_SIZE / 2 * 0.98
  local dc = display:get_center()
  -- The graph through the display: times whose points land inside it.
  local unit = axes:c2p(1, 0)[1] - axes:c2p(0, 0)[1]
  local span = Z.DISPLAY_SIZE / zoom / unit
  local pts = {}
  for i = 0, 40 do
    local time = t + dt / 2 - span + 2 * span * i / 40
    local q = map(axes:c2p(time, f(time)))
    q[1] = math.max(dc[1] - half, math.min(dc[1] + half, q[1]))
    q[2] = math.max(dc[2] - half, math.min(dc[2] + half, q[2]))
    pts[#pts + 1] = { q[1], q[2], 0 }
  end
  local curve = m.VMobject(pts, { color = G.DISTANCE_COLOR, stroke_width = 4 })
  local q1, q2 = map(p1), map(p2)
  local interim = m.vec(q2[1], q1[2], 0)
  local group = m.VGroup(curve)
  for _, spec in ipairs({ { q1, interim, G.TIME_COLOR, 't', m.DOWN }, { interim, q2, G.DISTANCE_COLOR, 's', m.RIGHT } }) do
    local line = m.Line(spec[1], spec[2], { color = spec[3] })
    local brace = m.Brace(line, spec[5], { buff = m.SMALL_BUFF })
    local text = m.Tex('d' .. spec[4]):set_color(spec[3]):next_to(brace, spec[5], m.SMALL_BUFF)
    group:add(m.VGroup(line, brace, text))
  end
  return group, Z.frame(center, zoom)
end

return Z
