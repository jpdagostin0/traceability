-- Other ways to see a multivariable function, for the next videos: a
-- contour map (the input space), a parametric function (the output space)
-- and a vector field (the input space carrying every output). Built from
-- the captions (no scene code for this Khan Academy video), as small
-- manim sketches of each.
--
-- Adapted from 3Blue1Brown's "Introduction to 3d graphs" (Grant Sanderson for Khan Academy,
-- multivariable calculus). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local G = require 'parts.graph'

local hud = G.hud
local cos, sin, sqrt, TAU = math.cos, math.sin, math.sqrt, 2 * math.pi

-- A square panel of side 3.6 centred at `x`, with a title and a caption.
local function panel(x, title, caption, color)
  local frame = m.Square({ side_length = 3.6, color = m.GREY_B, stroke_width = 2 }):move_to({ x, -0.3, 0 })
  local t = m.Text(title, { font_size = 42, color = color }):next_to(frame, m.UP, m.MED_SMALL_BUFF)
  local c = m.Text(caption, { font_size = 32, color = m.GREY_A }):next_to(frame, m.DOWN, m.MED_SMALL_BUFF)
  return hud(m.VGroup(frame, t, c))
end

local function contour_map(x)
  local rings = m.VGroup()
  local colors = m.color_gradient({ m.BLUE_E, m.TEAL, m.YELLOW }, 6)
  for k = 1, 6 do
    -- Level x^2 + y^2 = k / 2: radius sqrt(k / 2), scaled to the panel.
    rings:add(m.Circle({ radius = 0.6 * sqrt(k / 2) * 1.15, color = colors[k], stroke_width = 3 }))
  end
  rings:move_to({ x, -0.3, 0 })
  return hud(rings)
end

local function parametric_curve(x)
  local pts = {}
  for k = 0, 200 do
    local t = TAU * 2 * k / 200
    local r = 0.35 + 1.25 * k / 200
    pts[#pts + 1] = { x + r * cos(t), -0.3 + r * sin(t) * 0.8 + 0.3 * sin(3 * t), 0 }
  end
  return hud(m.VMobject(pts, { color = m.PINK, stroke_width = 4 }))
end

local function vector_field(x)
  local arrows = m.VGroup()
  for i = -2, 2 do
    for j = -2, 2 do
      local px, py = i * 0.7, j * 0.7
      local vx, vy = -py, px
      local len = sqrt(vx * vx + vy * vy)
      if len > 1e-9 then
        local s = 0.45 / math.max(len, 0.6)
        local start = { x + px - vx * s / 2, -0.3 + py - vy * s / 2, 0 }
        local finish = { x + px + vx * s / 2, -0.3 + py + vy * s / 2, 0 }
        arrows:add(m.Arrow(start, finish, { buff = 0, color = m.interpolate_color(m.BLUE, m.RED, len / 2),
          stroke_width = 3, tip_length = 0.15 }))
      end
    end
  end
  return hud(arrows)
end

return function(scene, ctx)
  scene:section('Other ways to visualize', { source = 399 })
  scene:play(m.FadeOut(ctx.caution), { run_time = 1.5 })
  local title = hud(m.TexText('Other ways to see functions', { font_size = 44 }))
  title:to_edge(m.UP)
  scene:play(m.Write(title))

  scene:section('Contour maps', { source = 405 })
  local contour_panel = panel(-4.4, 'Contour map', 'input space', m.TEAL)
  local rings = contour_map(-4.4)
  scene:play(m.FadeIn(contour_panel), m.Create(rings, { lag_ratio = 0.2, run_time = 2 }))
  scene:wait(1)

  scene:section('Parametric functions', { source = 410 })
  local param_panel = panel(0, 'Parametric functions', 'output space', m.PINK)
  local curve = parametric_curve(0)
  scene:play(m.FadeIn(param_panel), m.Create(curve, { run_time = 2 }))
  scene:wait(1)

  scene:section('Vector fields', { source = 414 })
  local field_panel = panel(4.4, 'Vector fields', 'input space, every output', m.BLUE)
  local arrows = vector_field(4.4)
  scene:play(m.FadeIn(field_panel), m.LaggedStartMap(m.GrowArrow, arrows, { run_time = 2 }))
  scene:wait(3)

  scene:section("That's three-dimensional graphs", { source = 422 })
  scene:play(m.FadeOut(m.VGroup(contour_panel, rings, param_panel, curve, field_panel, arrows)), m.FadeOut(title))
  scene:set_camera_orientation(G.VIEW)
  scene:play(m.FadeIn(ctx.axes), m.FadeIn(ctx.labels), m.FadeIn(G.graph(ctx.axes)), m.FadeIn(ctx.formula))
  scene:begin_ambient_camera_rotation(0.08)
end
