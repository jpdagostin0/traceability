-- CircleScene (chapter1.py): the disc of radius R with its radius, brace
-- and label, its rings, and unwrapping rings into strips. Shared by the
-- parts that build on it.
--
-- Adapted from 3Blue1Brown's "The essence of calculus" (_2017/eoc/chapter1.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

local C = {
  radius = 1.5,
  stroke_color = m.WHITE,
  fill_color = m.BLUE_E,
  fill_opacity = 0.75,
  radial_line_color = m.MAROON_B,
  outer_ring_color = m.GREEN_E,
  ring_colors = { m.BLUE, m.GREEN },
  dR = 0.1,
  dR_color = m.YELLOW,
}

--- CircleScene.setup: the circle in the upper left corner, its radius, the
--- brace under it and the label R. `config` overrides the defaults above.
function C.setup(config)
  local s = {}
  for k, v in pairs(C) do if type(v) ~= 'function' then s[k] = v end end
  for k, v in pairs(config or {}) do s[k] = v end
  s.circle = m.Circle({ radius = s.radius, stroke_color = s.stroke_color, fill_color = s.fill_color,
    fill_opacity = s.fill_opacity })
  s.circle:to_corner(s.circle_corner or m.UL, m.MED_LARGE_BUFF)
  s.center = s.circle:get_center()
  s.radius_line = m.Line(s.center, s.circle:get_right(), { color = s.radial_line_color })
  s.radius_brace = m.Brace(s.radius_line, m.DOWN)
  s.radius_label = s.radius_brace:get_tex('R')
  s.radius_group = m.VGroup(s.radius_line, s.radius_brace, s.radius_label)
  return s
end

--- CircleScene.introduce_circle: the radius, brace and label appear, the
--- radius sweeps the circle out, and the disc fills.
function C.introduce_circle(scene, s, added_anims)
  scene:play(m.Create(s.radius_line), m.GrowFromCenter(s.radius_brace), m.Write(s.radius_label))
  s.circle:set_fill(nil, 0)
  local anims = { m.Rotate(s.radius_line, 2 * math.pi - 0.001, { about_point = s.center }), m.Create(s.circle) }
  for _, a in ipairs(added_anims or {}) do anims[#anims + 1] = a end
  anims[#anims + 1] = { run_time = 2 }
  scene:play(unpack(anims))
  scene:play(s.circle:animate():set_fill(s.fill_color, s.fill_opacity))
end

--- CircleScene.get_ring: the ring from `radius` to `radius + dR` around the
--- circle's centre, filled, without a stroke. `ring.R`, `ring.dR` keep its size.
function C.get_ring(s, radius, dR, color)
  local ring = m.Annulus({ inner_radius = math.max(radius, 1e-3), outer_radius = radius + dR,
    fill_color = color or m.GREEN, fill_opacity = 1, stroke_width = 0 })
  ring:move_to(s.center)
  ring.R, ring.dR = radius, dR
  return ring
end

--- CircleScene.get_rings: rings of width `dR` (the scene's) from the
--- centre to the radius, coloured BLUE to GREEN.
function C.get_rings(s, dR, colors)
  dR = dR or s.dR
  local radii = {}
  for k = 0, math.huge do
    local r = k * dR
    if r >= s.radius - 1e-9 then break end
    radii[#radii + 1] = r
  end
  local gradient = m.color_gradient(colors or s.ring_colors, #radii)
  local rings = m.VGroup()
  for i, r in ipairs(radii) do rings:add(C.get_ring(s, r, dR, gradient[i])) end
  return rings
end

--- CircleScene.get_unwrapped: the strip a ring straightens into, its
--- bottom edge 2 pi (R + dR) long and top 2 pi R, standing on the point
--- `tip` (the scene's `unwrapped_tip`) moved to `to_edge` (LEFT; false for none).
function C.get_unwrapped(s, ring, to_edge, tip)
  local R, dR = ring.R, ring.dR
  local half = #ring.points / 6
  local pts = {}
  for i = 0, half - 1 do
    local a = i / (half - 1)
    pts[#pts + 1] = { -math.pi * (R + dR) + 2 * math.pi * (R + dR) * a, 0, 0 }
  end
  for i = 0, half - 1 do
    local a = i / (half - 1)
    pts[#pts + 1] = { math.pi * R - 2 * math.pi * R * a, dR, 0 }
  end
  local strip = m.VMobject(pts, { closed = true, stroke_width = ring.stroke_width or 0,
    stroke_color = m.BLACK, fill_color = ring:get_color(), fill_opacity = ring.fill_opacity or 1 })
  strip.fill_color = ring.fill_color
  strip:move_to(tip or s.unwrapped_tip or m.ORIGIN, m.DOWN)
  strip:shift(m.DOWN * (R + dR))
  if to_edge ~= false then strip:to_edge(to_edge or m.LEFT) end
  strip.R, strip.dR = R, dR
  return strip
end

--- CircleScene.unwrap_rings: the rings turn a quarter and rise over where
--- they unwrap, then straighten out.
function C.unwrap_rings(scene, s, rings, opts)
  opts = opts or {}
  local unwrapped = m.VGroup()
  for _, ring in ipairs(rings.submobjects) do unwrapped:add(C.get_unwrapped(s, ring, opts.to_edge, opts.tip)) end
  scene:play(rings:animate({ run_time = 2, path_arc = math.pi / 2 }):rotate(math.pi / 2)
    :next_to(unwrapped:get_bottom(), m.UP))
  local anims = { m.Transform(rings, unwrapped, { run_time = 3 }) }
  for _, a in ipairs(opts.added_anims or {}) do anims[#anims + 1] = a end
  scene:play(unpack(anims))
  return unwrapped
end

return C
