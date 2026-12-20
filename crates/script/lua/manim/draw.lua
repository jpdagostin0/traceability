-- Drawing leaf states with the Pass primitives.

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local floor, max = math.floor, math.max
local STROKE_UNIT, cross, dot, norm, normalize, arc_lengths = I.STROKE_UNIT, I.cross, I.dot, I.norm, I.normalize, I.arc_lengths
local count, partial_path, point_at = I.count, I.partial_path, I.point_at

-- The sRGB transfer curve as one exponent.
local BLEND_GAMMA = 2.2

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
      pl:polygon(s.fill_points or pts, { fill = s.fill_color, fillOpacity = fill, style = ctx.style })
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
      -- A hair towards the camera: text on a fill in the same plane (a
      -- label on a card in a flat part of a 3D scene) would z-fight it.
      if ctx.eye then center = center + (ctx.eye - center) * 2e-3 end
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
