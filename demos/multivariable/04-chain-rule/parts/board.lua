-- The board the whole video is drawn on: the chain rule across the top, the
-- picture t -> xy plane -> f below it, and the nudges' algebra underneath.
--
-- The video ("Multivariable chain rule intuition", Khan Academy) is Grant
-- Sanderson writing on a blackboard; 3b1b/videos has no scene for it. The
-- parts rebuild what the captions describe in manim's style. The example
-- functions are ours (the video keeps them abstract), so the nudges are true
-- to scale: the path r(t) = (t, t^2 / 2) and f(x, y) = x^2 y, at t = 0.8
-- with dt = 0.5, where both inputs' changes move f by the same amount.
--
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

local B = {}

-- The video's chalk colours: nudges dt, dx, dy, df in yellow and gold,
-- derivatives dx/dt, dy/dt in blue, partial derivatives in pink, the
-- function and its picture in teal, on a dark grey board.
B.T_COLOR, B.X_COLOR, B.Y_COLOR, B.F_COLOR = m.YELLOW, m.GOLD, m.GOLD, m.TEAL
B.D_COLOR, B.P_COLOR, B.LINE_COLOR = m.BLUE, m.PINK, m.BLUE_B
B.BACKGROUND = 0x121212

B.T0, B.DT = 0.8, 0.5
function B.x(t) return t end
function B.y(t) return t * t / 2 end
function B.f(x, y) return x * x * y end
B.DXDT, B.DYDT = 1, B.T0 -- dx/dt, dy/dt at T0
B.X0, B.Y0 = B.x(B.T0), B.y(B.T0)
B.FX, B.FY = 2 * B.X0 * B.Y0, B.X0 * B.X0 -- partial derivatives there
B.F0 = B.f(B.X0, B.Y0)
B.DX, B.DY = B.DXDT * B.DT, B.DYDT * B.DT
B.DF_X, B.DF_Y = B.FX * B.DX, B.FY * B.DY

--- A row of separate Tex mobjects (each keeps its own box, so braces, strikes
--- and transforms land on the right glyphs), arranged left to right.
function B.row(items, opts)
  opts = opts or {}
  local group = m.VGroup()
  for _, item in ipairs(items) do
    local tex, color = item, nil
    if type(item) == 'table' then tex, color = item[1], item[2] end
    group:add(m.Tex(tex, { font_size = opts.font_size or 48, color = color or m.WHITE }))
  end
  group:arrange(m.RIGHT, opts.buff or 0.15)
  return group
end

local function frac(num, den) return '\\frac{' .. num .. '}{' .. den .. '}' end
B.frac = frac
B.DXDT_TEX, B.DYDT_TEX = frac('dx', 'dt'), frac('dy', 'dt')
B.FX_TEX, B.FY_TEX = frac('\\partial f', '\\partial x'), frac('\\partial f', '\\partial y')

--- The multivariable chain rule, as the video's opening shows it.
function B.chain_rule(font_size)
  return B.row({
    { '\\frac{d}{dt} f(x(t), y(t))', B.F_COLOR }, { '=', B.F_COLOR },
    { B.FX_TEX, B.P_COLOR }, { B.DXDT_TEX, B.D_COLOR }, { '+', B.F_COLOR }, { B.FY_TEX, B.P_COLOR },
    { B.DYDT_TEX, B.D_COLOR },
  }, { font_size = font_size })
end

--- A short red slash over `half` ('lower': a cancelled denominator, 'upper':
--- a numerator) of `mob`, or over all of it.
function B.slash(mob, half)
  local lo, hi = mob:get_bounds()
  local mid = (lo[2] + hi[2]) / 2
  local bottom = half == 'upper' and mid or lo[2]
  local top = half == 'lower' and mid or hi[2]
  return m.Line({ lo[1], bottom, 0 }, { hi[1], top, 0 }, { color = m.RED, stroke_width = 4 })
end

--- Builds the picture: number line t, the xy plane with the path, the
--- number line of outputs f, and their labels. Fields go into `b`.
function B.build(b)
  -- The chain rule boxed across the top; the picture down the right (t on
  -- top, the xy plane, f at the bottom, curved arrows on the right) and the
  -- algebra on the left, as the video's board.
  b.formula = B.chain_rule(44)
  b.formula:move_to({ 0, 4.7, 0 })
  b.formula_box = m.SurroundingRectangle(b.formula, { color = m.TEAL, buff = 0.2, stroke_width = 3 })

  local cx = 2.1
  b.t_line = m.NumberLine({ x_range = { 0, 1.6, 0.4 }, length = 2.4, color = B.LINE_COLOR })
  b.t_line:move_to({ cx, 2.9, 0 })
  b.t_label = m.Tex('t', { color = B.LINE_COLOR, font_size = 48 }):next_to(b.t_line, m.RIGHT, 0.15)

  b.plane = m.NumberPlane({
    x_range = { -0.5, 2, 0.5 }, y_range = { -0.5, 1.5, 0.5 }, x_length = 2.75, y_length = 2.2,
    background_line_style = { stroke_color = m.BLUE_E, stroke_width = 1, stroke_opacity = 0.4 },
    axis_config = { stroke_width = 2, color = B.LINE_COLOR },
  })
  b.plane:move_to({ cx, 0.45, 0 })
  b.plane_label = m.VGroup(
    m.Tex('x', { font_size = 36, color = B.LINE_COLOR }):next_to(b.plane:c2p(2, 0), m.RIGHT, 0.08),
    m.Tex('y', { font_size = 36, color = B.LINE_COLOR }):next_to(b.plane:c2p(0, 1.5), m.LEFT, 0.12)
  )
  local pts = {}
  for k = 0, 64 do
    local t = 1.6 * k / 64
    pts[#pts + 1] = b.plane:c2p(B.x(t), B.y(t))
  end
  b.path = m.VMobject(pts, { color = m.TEAL, stroke_width = 2.5, stroke_opacity = 0.8 })

  b.f_line = m.NumberLine({ x_range = { -0.2, 1.4, 0.2 }, length = 2.4, color = B.LINE_COLOR })
  b.f_line:move_to({ cx, -2.0, 0 })
  b.f_label = m.Tex('f', { color = B.LINE_COLOR, font_size = 48 }):next_to(b.f_line, m.RIGHT, 0.15)

  b.xy_arrow = m.CurvedArrow(b.t_line:get_right() + m.vec(0.15, -0.25, 0), b.plane:get_right() + m.vec(0.25, 0.7, 0),
    { angle = -math.pi / 2, color = B.LINE_COLOR, stroke_width = 3, tip_length = 0.2 })
  b.xy_labels = m.VGroup(
    m.Tex('x(t)', { font_size = 36, color = B.D_COLOR }),
    m.Tex('y(t)', { font_size = 36, color = B.D_COLOR })
  ):arrange(m.DOWN, 0.08):next_to(b.xy_arrow, m.RIGHT, 0.1)
  b.f_arrow = m.CurvedArrow(b.plane:get_right() + m.vec(0.25, -0.5, 0), b.f_label:get_top() + m.vec(0.1, 0.15, 0),
    { angle = -math.pi / 2, color = B.LINE_COLOR, stroke_width = 3, tip_length = 0.2 })
  b.f_arrow_label = m.Tex('f(x, y)', { font_size = 36, color = B.F_COLOR }):next_to(b.f_arrow, m.RIGHT, 0.05)
  b.f_arrow_label:shift_onto_screen(0.1)

  b.t_dot = m.Dot(b.t_line:n2p(B.T0), { color = B.T_COLOR })
  b.xy_dot = m.Dot(b.plane:c2p(B.X0, B.Y0), { color = m.WHITE })
  b.f_dot = m.Dot(b.f_line:n2p(B.F0), { color = B.T_COLOR })
end

return B
