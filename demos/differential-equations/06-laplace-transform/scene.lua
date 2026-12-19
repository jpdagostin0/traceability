-- But what is a Laplace transform?
--
-- Adapted from 3Blue1Brown's "But what is a Laplace Transform?" (scenes in
-- _2025/laplace/main_equations.py and integration.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- 1. The integral that defines F(s) for f(t) = 1 and s = 0.3 + i: the
--    integrand e^{-st} is an arrow turning and shrinking, the running
--    integral adds those arrows tip to tail and spirals into 1/s.
-- 2. |F(s)| as a surface over the s-plane, height capped: f = e^{-t} gives one
--    spike at s = -1, f = cos 2t two at +-2i, and their sum all three
--    (linearity). The camera ends looking down on the poles.

local m = require 'manim'
local PI = math.pi

local FW, FH = 10, 8
local scene = m.ThreeDScene({ title = 'But what is a Laplace transform?', fit = 'contain', frame_width = FW })

--- `to_corner` for this frame (the library's places against 14.22 x 8).
local function corner(mob, dir, buff)
  buff = buff or 0.25
  return mob:move_to(m.vec(dir[1] * (FW / 2 - buff), dir[2] * (FH / 2 - buff), 0), dir)
end
local function hud(tex, opts, dir)
  local t = m.Tex(tex, opts):add_background_rectangle({ buff = 0.1, fill_opacity = 0.85 }):fix_in_frame()
  return corner(t, dir)
end

---------------------------------------------------------------------------
-- Part 1: the defining integral as a sum of turning arrows.
local SR, SI = 0.3, 1 -- s
local U = 1.8
local plane = m.NumberPlane({
  x_range = { -1.5, 2, 0.5 }, y_range = { -2, 1, 0.5 }, x_length = 3.5 * U, y_length = 3 * U,
  background_line_style = { stroke_color = m.BLUE_D, stroke_width = 1.5, stroke_opacity = 0.6 },
  faded_line_ratio = 0,
})
plane:shift(m.vec(-0.5, 0.9, 0) - plane:c2p(0, 0))
local O = plane:c2p(0, 0)
local function P(x, y) return m.vec(O[1] + U * x, O[2] + U * y, 0) end
local plane_labels = m.VGroup(
  m.Tex('1', { font_size = 24 }):next_to(P(1, 0), m.DR, 0.05),
  m.Tex('-1', { font_size = 24 }):next_to(P(-1, 0), m.DL, 0.05),
  m.Tex('i', { font_size = 24 }):next_to(P(0, 1), m.UL, 0.05)
)

--- e^{-s t} and the running integral (1 - e^{-s t}) / s.
local function integrand(t)
  local r = math.exp(-SR * t)
  return r * math.cos(-SI * t), r * math.sin(-SI * t)
end
local S2 = SR * SR + SI * SI
local LR, LI = SR / S2, -SI / S2 -- 1/s
local function running(t)
  local er, ei = integrand(t)
  local nr, ni = 1 - er, -ei
  return (nr * SR + ni * SI) / S2, (ni * SR - nr * SI) / S2
end

local T = m.ValueTracker(0)
local integral = m.always_redraw(function()
  local t = T:get_value()
  local n = math.max(2, math.floor(24 * t))
  local trail, sum = {}, {}
  for k = 0, n do
    local u = t * k / n
    local x, y = integrand(u)
    trail[#trail + 1] = P(x, y)
    x, y = running(u)
    sum[#sum + 1] = P(x, y)
  end
  local ex, ey = integrand(t)
  local ix, iy = running(t)
  local g = m.VGroup(
    m.VMobject(trail, { color = m.GOLD, stroke_width = 2, opacity = 0.5 }),
    m.VMobject(sum, { color = m.TEAL, stroke_width = 5 }),
    m.Arrow(O, P(ex, ey), { buff = 0, color = m.GOLD, stroke_width = 5, tip_length = 0.18 })
  )
  if ex * ex + ey * ey > 0.004 then
    g:add(m.Arrow(P(ix, iy), P(ix + 0.6 * ex, iy + 0.6 * ey),
      { buff = 0, color = m.GOLD, stroke_width = 4, tip_length = 0.14 }))
  end
  g:add(m.Dot(P(ix, iy), { radius = 0.08, color = m.TEAL_A }))
  return g
end)
local limit_dot = m.Dot(P(LR, LI), { radius = 0.1, color = m.YELLOW })
-- The label sits left of the spiral, with a leader line to the limit.
local limit_label = m.VGroup(
  m.Line(P(LR - 0.08, LI), P(-0.75, LI), { color = m.YELLOW, stroke_width = 2 }),
  m.Tex('\\tfrac{1}{s}', { font_size = 34, color = m.YELLOW }):next_to(P(-0.75, LI), m.LEFT, 0.1)
)

local hud_def = hud('F(s) = \\int_0^\\infty f(t)\\,e^{-st}\\,dt', { font_size = 32 }, m.UL)
local hud_f1 = hud('f(t) = 1,\\ \\ s = 0.3 + i', { font_size = 30, color = m.YELLOW }, m.UR)
local hud_sum = hud('\\int_0^T e^{-st}\\,dt \\to \\frac{1}{s}', { font_size = 32, color = m.TEAL }, m.DL)

---------------------------------------------------------------------------
-- Part 2: |F(s)| over the s-plane.
local CAP = 2.6
local axes = m.ThreeDAxes({
  x_range = { -3, 2, 1 }, y_range = { -3.5, 3.5, 1 }, z_range = { 0, 3, 1 },
  x_length = 5, y_length = 7, z_length = 3,
  axis_config = { include_tip = false, stroke_width = 2 },
})
axes:shift(m.vec(0, 0, 0) - axes:c2p(0, 0, 0))

-- Complex helpers on pairs.
local function cdiv(ar, ai, br, bi)
  local d = br * br + bi * bi
  return (ar * br + ai * bi) / d, (ai * br - ar * bi) / d
end
local transforms = {
  exp = function(x, y) return cdiv(1, 0, x + 1, y) end,                 -- 1/(s+1)
  cos = function(x, y) return cdiv(x, y, x * x - y * y + 4, 2 * x * y) end, -- s/(s^2+4)
}
transforms.sum = function(x, y)
  local ar, ai = transforms.exp(x, y)
  local br, bi = transforms.cos(x, y)
  return ar + br, ai + bi
end
local function height(F, x, y)
  local r, i = F(x, y)
  local a = math.sqrt(r * r + i * i)
  if a ~= a or a > 1e6 then return CAP end
  -- Saturates smoothly at CAP, so the poles are rounded peaks.
  return CAP * (1 - math.exp(-a / CAP))
end
local COLORS = { { m.BLUE_E, 0 }, { m.BLUE_E, 0.4 }, { m.BLUE_D, 0.9 }, { m.TEAL, 1.4 }, { m.YELLOW, 2 }, { m.RED, CAP } }
local function surface(F)
  local s = m.Surface(function(u, v) return axes:c2p(u, v, height(F, u, v)) end,
    { u_range = { -3, 2 }, v_range = { -3.5, 3.5 }, resolution = { 60, 84 }, opacity = 1 })
  s:set_fill_by_value(axes, COLORS, 3)
  return s
end
local surf_exp, surf_cos, surf_sum = surface(transforms.exp), surface(transforms.cos), surface(transforms.sum)
local boundary = m.ParametricCurve(function(v)
  return axes:c2p(-1, v, height(transforms.exp, -1, v) + 0.03)
end, { t_range = { -3.5, 3.5 }, samples = 200, color = m.WHITE, stroke_width = 3 })

local floor_labels = m.VGroup(
  m.Tex('\\operatorname{Re} s', { font_size = 28 }):next_to(axes:c2p(2, 0, 0), m.RIGHT, 0.1),
  m.Tex('\\operatorname{Im} s', { font_size = 28 }):next_to(axes:c2p(0, 3.5, 0), m.UP, 0.1)
)
-- Pole labels floating flat above the peaks, for the view from above.
local pole_labels = m.VGroup(
  m.Tex('-1', { font_size = 30, color = m.YELLOW }):move_to(axes:c2p(-1.45, 0.45, CAP + 0.1)),
  m.Tex('2i', { font_size = 30, color = m.YELLOW }):move_to(axes:c2p(0.5, 2.4, CAP + 0.1)),
  m.Tex('-2i', { font_size = 30, color = m.YELLOW }):move_to(axes:c2p(0.6, -2.4, CAP + 0.1))
)
-- Where the integral itself converges for e^{-t}: right of Re s = -1,
-- drawn on the surface (the floor is hidden under it).

-- Inset graphs of f(t), fixed in frame at the lower right.
local inset = m.Axes({ x_range = { 0, 8, 1 }, y_range = { -1.2, 2.2, 1 }, x_length = 3.2, y_length = 1.6,
  axis_config = { include_tip = false, stroke_width = 2 } })
corner(inset, m.DR, 0.45)
inset:fix_in_frame()
local inset_back = m.BackgroundRectangle(inset, { buff = 0.3, fill_opacity = 0.85 }):fix_in_frame()
local function fgraph(f)
  return inset:plot(f, { color = m.TEAL, stroke_width = 3, samples = 120 }):fix_in_frame()
end
local g_exp = fgraph(function(t) return math.exp(-t) end)
local g_cos = fgraph(function(t) return math.cos(2 * t) end)
local g_sum = fgraph(function(t) return math.exp(-t) + math.cos(2 * t) end)
local inset_label = m.Tex('f(t)', { font_size = 24, color = m.TEAL }):next_to(inset:c2p(0, 2.2), m.RIGHT, 0.1)
  :fix_in_frame()

local hud_exp = hud('f(t) = e^{-t} \\;\\mapsto\\; F(s) = \\frac{1}{s + 1}', { font_size = 30 }, m.UL)
local hud_cos = hud('f(t) = \\cos 2t \\;\\mapsto\\; F(s) = \\frac{s}{s^2 + 4}', { font_size = 30 }, m.UL)
local hud_sum2 = hud('e^{-t} + \\cos 2t \\;\\mapsto\\; \\frac{1}{s + 1} + \\frac{s}{s^2 + 4}', { font_size = 30 }, m.UL)
local hud_height = hud('\\text{height } |F(s)|', { font_size = 28, color = m.GREY_A }, m.UR)
local hud_poles = hud('\\text{poles at } -1,\\ \\pm 2i', { font_size = 30, color = m.YELLOW }, m.DL)

---------------------------------------------------------------------------
-- Timeline.
scene:set_camera_orientation({ phi = 0, theta = -90 * m.DEGREES, zoom = 1, focus = { 0, 0, 0 } })

-- 0-1.8: the definition, f = 1.
scene:play(m.Create(plane, { lag_ratio = 0.02 }), m.FadeIn(plane_labels), m.Write(hud_def), { run_time = 1.2 })
scene:play(m.FadeIn(hud_f1), m.FadeIn(integral), { run_time = 0.6 })
-- 1.8-10.8: the arrows add up and spiral in.
scene:play(m.ChangeValue(T, 14, { rate_func = m.linear }), { run_time = 9 })
-- 10.8-13: the limit 1/s.
scene:play(m.FadeIn(limit_dot, { scale = 2 }), m.FadeIn(limit_label), m.FadeIn(hud_sum), { run_time = 1 })
scene:wait(1.2)
-- 13-14: to the s-plane.
scene:play(m.FadeOut(plane), m.FadeOut(plane_labels), m.FadeOut(integral), m.FadeOut(limit_dot),
  m.FadeOut(limit_label), m.FadeOut(hud_f1), m.FadeOut(hud_sum), { run_time = 1 })
-- 14-17: e^{-t}: one pole at -1.
scene:move_camera({ phi = 62 * m.DEGREES, theta = -108 * m.DEGREES, zoom = 0.92, focus = { -0.3, 0, 0.45 }, run_time = 2.5,
  added_anims = { m.Create(axes), m.FadeIn(floor_labels), m.FadeOut(hud_def), m.FadeIn(hud_exp), m.FadeIn(hud_height),
    m.FadeIn(inset_back), m.FadeIn(inset), m.FadeIn(inset_label), m.Create(g_exp), m.FadeIn(surf_exp) } })
scene:play(m.Create(boundary), { run_time = 0.6 })
scene:begin_ambient_camera_rotation(0.07)
scene:wait(4)
-- 21-27: cos 2t: poles at +-2i.
scene:play(m.Transform(surf_exp, surf_cos), m.FadeOut(boundary), m.FadeOut(hud_exp), m.FadeIn(hud_cos),
  m.Transform(g_exp, g_cos), { run_time = 2 })
scene:wait(4)
-- 27-33: the sum: all three.
scene:play(m.Transform(surf_exp, surf_sum), m.FadeOut(hud_cos), m.FadeIn(hud_sum2), m.Transform(g_exp, g_sum),
  { run_time = 2 })
scene:wait(3.5)
scene:stop_ambient_camera_rotation()
-- 33-38: look down on the poles.
scene:move_camera({ phi = 0, theta = -90 * m.DEGREES, zoom = 0.74, focus = { -0.5, -0.1, 0 }, run_time = 2.5,
  added_anims = { m.FadeOut(hud_height), m.FadeIn(hud_poles), m.FadeOut(inset_back), m.FadeOut(inset),
    m.FadeOut(inset_label), m.FadeOut(g_exp), m.FadeIn(pole_labels) } })
scene:wait(2.5)

scene:describe('A teal path spirals into a point as turning, shrinking arrows add up; then a surface over the complex '
  .. 's-plane rises into spikes, one for e^{-t}, two for cos 2t, three for their sum, seen from above at the end.')
scene:install()
