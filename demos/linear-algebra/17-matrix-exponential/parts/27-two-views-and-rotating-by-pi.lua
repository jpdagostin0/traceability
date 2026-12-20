-- TwoDifferetViewsWrapper (the geometric and the analytic view side by
-- side), then AnalyzeRomeoAndJulietSpace: the system implies e^{Mt} times
-- the initial condition, which is the rotation matrix; the state turns at
-- one radian per unit of time, so after pi units it is turned 180 degrees,
-- which is e^{pi M} = -I.
--
-- Adapted from 3Blue1Brown's "How (and why) to raise e to the power of a
-- matrix | DE6" (_2021/matrix_exp.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Two different views', { source = 1147 })
  scene:clear()
  scene:add(m.FullScreenRectangle({ fill_color = m.GREY_E, fill_opacity = 1, stroke_width = 0 }))
  local screens = m.VGroup(m.ScreenRectangle(), m.ScreenRectangle())
  screens:arrange(m.RIGHT)
  screens:set_width(m.FRAME_WIDTH - 1)
  screens:set_fill(m.BLACK, 1)
  screens[1]:set_stroke(m.BLUE, 2)
  screens[2]:set_stroke(m.GREY_BROWN, 2)
  scene:add(screens)
  local titles = m.VGroup(m.Text('Geometric'), m.Text('Analytic'))
  for i, title in ipairs(titles.submobjects) do
    title:next_to(screens[i], m.UP)
    scene:play(m.Write(title))
    scene:wait(2)
  end
  local cards = m.VGroup(m.TexText('velocity $\\perp$ position'):move_to(screens[1]),
    m.Tex('\\sum_{n=0}^\\infty \\frac{(Mt)^n}{n!}'):move_to(screens[2]))
  cards:set_color(m.GREY_B)
  scene:play(m.FadeIn(cards))
  scene:wait(4)

  -- AnalyzeRomeoAndJulietSpace
  scene:section('Rotating by pi', { source = 1175 })
  scene:clear()
  local axes = m.Axes({ x_range = { -5, 5 }, y_range = { -5, 5 }, height = 5, width = 5,
    axis_config = { include_tip = false } })
  axes:to_edge(m.LEFT)
  local origin = axes:c2p(0, 0)
  local start = axes:c2p(4, 3)
  local shadow = m.Arrow(origin, start, { buff = 0, color = m.BLUE }):set_opacity(0.5)
  scene:add(axes, shadow)

  local equation = C.get_2d_equation({ { '0', '-1' }, { '1', '0' } })
  equation:to_corner(m.UR)
  local implies = m.Tex('\\Downarrow', { font_size = 72 })
  implies:next_to(equation, m.DOWN, 0.3)
  local ic = m.Matrix({ { 'x_0' }, { 'y_0' } }, { bracket_h_buff = 0.1 })
  ic:set_color(m.BLUE_B)
  local mat_exp = C.get_matrix_exponential({ { '0', '-1' }, { '1', '0' } }, { matrix_config = { h_buff = 0.8 } })
  mat_exp[2]:set_color(m.TEAL)
  local solution = m.VGroup(equation[2]:copy(), m.Tex('='), mat_exp, ic)
  solution:arrange(m.RIGHT)
  solution:scale(0.8)
  solution:next_to(implies, m.DOWN, 0.3)
  local rot_matrix = m.Matrix({ { '\\cos(t)', '-\\sin(t)' }, { '\\sin(t)', '\\cos(t)' } }, { bracket_h_buff = 0.2, h_buff = 2.0 })
  local solution2 = m.VGroup(solution[1]:copy(), solution[2]:copy(), rot_matrix, solution[4]:copy())
  rot_matrix:match_height(solution[1])
  solution2:arrange(m.RIGHT)
  solution2:next_to(solution, m.DOWN, 0.7)
  local brace = m.Brace(rot_matrix, m.DOWN)
  local rot_label = m.TexText('Rotate by angle $t$')
  rot_label:next_to(brace, m.DOWN, m.SMALL_BUFF)
  scene:add(equation)
  scene:play(m.FlashAround(equation, { run_time = 2 }))
  scene:play(m.Write(implies), m.TransformFromCopy(equation[2], solution[1], { path_arc = -20 * m.DEGREES }),
    m.TransformFromCopy(equation[3], solution[2]))
  scene:play(m.Write(mat_exp[1]), m.TransformFromCopy(equation[4], mat_exp[2]))
  scene:play(m.Write(mat_exp[3]))
  scene:play(m.FadeIn(ic, { shift = m.LEFT }))
  scene:play(m.TransformFromCopy(m.VGroup(solution[1], solution[2], solution[4]),
    m.VGroup(solution2[1], solution2[2], solution2[4])), m.FadeTransform(mat_exp:copy(), rot_matrix))
  scene:play(m.GrowFromCenter(brace), m.FadeIn(rot_label))

  -- Rotate vector: t grows at half a unit per second.
  scene:section('Half a turn is negative one', { source = 1189 })
  local start_angle = math.atan2(3, 4)
  local t0 = scene.time
  local function get_t() return math.max(0, 0.5 * (m.frame_time(t0) - t0)) end
  local moving = m.always_redraw(function()
    local t = get_t()
    local a = start_angle + t
    local tip = axes:c2p(5 * math.cos(a), 5 * math.sin(a))
    local pts = {}
    for i = 0, 30 do
      local s = i / 30
      local r = 1 + 0.2 * s
      local p = axes:c2p(r * math.cos(start_angle + s * t), r * math.sin(start_angle + s * t))
      pts[#pts + 1] = { p[1], p[2], 0 }
    end
    local mid = axes:c2p(1.1 * math.cos(start_angle + t / 2), 1.1 * math.sin(start_angle + t / 2))
    local label = m.VGroup(m.Tex('t = ', { font_size = 30 }), m.DecimalNumber(t, { font_size = 24, num_decimal_places = 1 }))
    label:arrange(m.RIGHT, m.SMALL_BUFF)
    label:move_to(mid + (mid - origin) * 0.75)
    label:set_opacity(math.min(2 * t, 1))
    return m.VGroup(m.VMobject(pts, { stroke_width = 2 }), m.Arrow(origin, tip, { buff = 0, color = m.BLUE }), label)
  end)
  scene:add(moving)
  scene:wait(2 * math.pi + 4)
end
