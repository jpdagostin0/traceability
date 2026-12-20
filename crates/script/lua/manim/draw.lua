-- Drawing leaf states with the Pass primitives.

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local floor, max = math.floor, math.max
local STROKE_UNIT, cross, dot, norm, normalize, arc_lengths = I.STROKE_UNIT, I.cross, I.dot, I.norm, I.normalize, I.arc_lengths
local count, partial_path, point_at = I.count, I.partial_path, I.point_at

-- The sRGB transfer curve as one exponent.
local BLEND_GAMMA = 2.2
-- How far billboarded text sits in front of its anchor, towards the eye.
local TEXT_LIFT = 0.02

--- Stroke widths are in manim's units at zoom 1; `ctx.stroke_scale` keeps
--- them the same on screen as the camera zooms, as manim's pixel widths do.
local function stroke_opts(s, opacity, ctx)
  return {
    color = s.stroke_color, width = (s.stroke_width or 0) * STROKE_UNIT * (ctx.stroke_scale or 1),
    opacity = (s.stroke_opacity or 1) * opacity, closed = s.closed,
  }
end

--- Opacity of an axis tip from `a` to `b` seen from `eye`: pointing
--- (nearly) at or away from the eye it would show as a blob, so it fades
--- out as the angle closes (cosine 0.9 to 0.97).
local function axis_tip_fade(a, b, eye)
  local along, sight = b - a, b - eye
  local la, ls = norm(along), norm(sight)
  if la <= 1e-12 or ls <= 1e-12 then return 0 end
  local c = math.abs(dot(along, sight)) / (la * ls)
  local x = math.max(0, math.min(1, (c - 0.9) / 0.07))
  return 1 - x * x * (3 - 2 * x)
end

-- Manim's 3D light (9 DOWN + 7 LEFT + 10 OUT), in manim coordinates.
local LIGHT = I.vec(-7, -9, 10)

--- `color` lit as manim's `get_shaded_rgb` does for a face through `pts`
--- (manim coordinates): brighter facing the light, darker facing away.
local function shaded(color, pts)
  local n = count(pts)
  if n < 3 then return color end
  -- Newell's normal of the polygon and its centre.
  local nx, ny, nz, cx, cy, cz = 0, 0, 0, 0, 0, 0
  for i = 1, n do
    local j = i % n + 1
    local a, b = 3 * i - 2, 3 * j - 2
    local x1, y1, z1, x2, y2, z2 = pts[a], pts[a + 1], pts[a + 2], pts[b], pts[b + 1], pts[b + 2]
    nx, ny, nz = nx + (y1 - y2) * (z1 + z2), ny + (z1 - z2) * (x1 + x2), nz + (x1 - x2) * (y1 + y2)
    cx, cy, cz = cx + x1, cy + y1, cz + z1
  end
  local len = math.sqrt(nx * nx + ny * ny + nz * nz)
  if len < 1e-12 then return color end
  local lx, ly, lz = LIGHT[1] - cx / n, LIGHT[2] - cy / n, LIGHT[3] - cz / n
  local ll = math.sqrt(lx * lx + ly * ly + lz * lz)
  local f = 0.5 * ((nx * lx + ny * ly + nz * lz) / (len * ll)) ^ 3
  if f < 0 then f = f * 0.5 end
  local function clip(x) return x < 0 and 0 or (x > 1 and 1 or x) end
  return { clip(color[1] + f), clip(color[2] + f), clip(color[3] + f) }
end

--- Draws one leaf state with the pass.
local function draw_state(pl, s, ctx)
  local kind = s.kind
  if kind == 'path' then
    local pts = s.points
    local fill = s.fill_opacity or 0
    -- Manim blends in sRGB, the view in linear light: a dark backing at
    -- opacity a lets (1 - a) of sRGB through there, (1 - a)^2.2 here.
    if s.source and s.source.backing and fill < 1 then fill = 1 - (1 - fill) ^ BLEND_GAMMA end
    if fill > 0 and count(s.fill_points or pts) >= 3 then
      local color = s.fill_color
      if s.shade_in_3d and ctx.three_d then color = shaded(color, pts) end
      pl:polygon(s.fill_points or pts, { fill = color, fillOpacity = fill, style = ctx.style })
    end
    if (s.stroke_width or 0) > 0 and (s.stroke_opacity or 1) > 0 and count(pts) >= 2 then
      local o = stroke_opts(s, 1, ctx)
      o.style = ctx.style
      if s.dash_length then
        local _, total = arc_lengths(pts, s.closed)
        local dashes = max(1, floor(total / (2 * s.dash_length)))
        for k = 0, dashes - 1 do
          local seg = partial_path(pts, s.closed, k / dashes, (k + 0.5) / dashes)
          if #seg >= 6 then pl:polyline(seg, o) end
        end
      else
        pl:polyline(pts, o)
      end
    end
  elseif kind == 'arrow' then
    local p = s.points
    local n = count(p)
    local tip = s.tip_length or 0.35
    local opacity = s.stroke_opacity or 1
    if n >= 2 and opacity > 0 and tip > 1e-6 then
      local a, b = point_at(p, 1), point_at(p, n)
      if s.role == 'axis_tip' and ctx.eye then opacity = opacity * axis_tip_fade(a, b, ctx.eye) end
      if opacity <= 0 then return end
      -- As in manim, tips are geometry and scale with the scene; a 2D
      -- arrow's shaft is a stroke (the same on screen under zoom), an
      -- Arrow3D's shaft a tube of world size.
      local width = (s.stroke_width or 6) * STROKE_UNIT
      if not s.tube then width = width * (ctx.stroke_scale or 1) end
      pl:arrow(a[1], a[2], a[3], b[1], b[2], b[3], {
        width = width, color = s.stroke_color,
        opacity = opacity, tipLength = tip,
        maxTipRatio = s.max_tip_ratio or 0.25,
        style = s.tube and 'tube' or ctx.style,
      })
    end
  elseif kind == 'dot' then
    local p = s.points
    if #p >= 3 and (s.radius or 0) > 0 and (s.fill_opacity or 1) > 0 then
      pl:dot(p[1], p[2], p[3], { radius = s.radius, color = s.fill_color, opacity = s.fill_opacity or 1,
        style = ctx.style })
    end
  elseif kind == 'text' then
    local p = s.points
    if #p < 12 or (s.fill_opacity or 1) <= 0 then return end
    local bl, br, tl = point_at(p, 1), point_at(p, 2), point_at(p, 4)
    local center = (point_at(p, 1) + point_at(p, 3)) / 2
    local right = (br - bl) / s.text_width
    local up = (tl - bl) / s.text_height
    local h = norm(up)
    if h <= 1e-9 or norm(right) <= 1e-9 then return end
    local opts = { size = 1, color = s.fill_color, opacity = s.fill_opacity or 1 }
    if ctx.three_d and (s.billboard ~= false) then
      opts.size = h
      opts.billboard = true
      -- A billboard facing the camera lies in the plane of any flat fill
      -- under it when the camera looks straight at that fill (2D shots in
      -- a ThreeDScene): lift it a little towards the eye so it never
      -- z-fights with the backing (glyphs came out half hidden).
      if ctx.eye then
        local d = ctx.eye - center
        local len = norm(d)
        if len > 1e-9 then center = center + d * (TEXT_LIFT / len) end
      end
      pl:text(center[1], center[2], center[3], s.text, opts)
      return
    end
    local n = cross(right, up)
    if norm(n) <= 1e-12 then return end
    n = normalize(n)
    pl:push()
    pl:translate(center[1], center[2], center[3])
    pl:transform({ { right[1], up[1], n[1] }, { right[2], up[2], n[2] }, { right[3], up[3], n[3] } })
    opts.billboard = false
    pl:text(0, 0, 0, s.text, opts)
    pl:pop()
  elseif kind == 'surface' then
    local pts, nu, nv = s.points, s.nu, s.nv
    local row = nu + 1
    local c = s.fill_color
    pl:setColor(c[1], c[2], c[3], s.fill_opacity or 1)
    local opts = { segments = { nu, nv }, name = s.name or 'surface' }
    local colors = s.vertex_colors
    if colors then
      local opacity = s.fill_opacity or 1
      opts.color = function(u, v)
        local vc = colors[floor(v * nv + 0.5) * row + floor(u * nu + 0.5) + 1] or c
        return vc[1], vc[2], vc[3], opacity
      end
    end
    pl:surface(function(u, v)
      local i = floor(u * nu + 0.5)
      local j = floor(v * nv + 0.5)
      local k = 3 * (j * row + i)
      return pts[k + 1], pts[k + 2], pts[k + 3]
    end, opts)
    pl:setColor(1, 1, 1, 1)
  end
end

I.draw_state = draw_state
