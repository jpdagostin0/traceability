-- MeanProductExample: two numbers 7 - d and 7 + d with product 40 give
-- 49 - d^2 = 40, d = 3; in general d = sqrt(m^2 - p).
--
-- Adapted from 3Blue1Brown's "A quick trick for computing eigenvalues"
-- (_2021/quick_eigen.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene, ctx)
  C.start(scene, 'Two numbers evenly spaced around 7', 202)
  -- The video keeps Example1's Randolph with the matrix, m and p at the
  -- bottom (composited from OutlineThreeFacts, parts/12).
  local o = ctx.otf
  scene:add(o.randy, o.ex)
  local nl = m.NumberLine({ x_range = { 0, 14, 1 } })
  nl:add_numbers(nil, { include_zero = true })
  nl:set_width(m.FRAME_WIDTH - 1)
  nl:to_edge(m.UP, 1.5)
  local mean = 7
  local m_dot = m.Dot(nl:n2p(mean), { color = C.MEAN_COLOR })
  local label7 = m.Tex('7', { color = C.MEAN_COLOR })
  local d = m.ValueTracker(4)
  local label_y = nl:n2p(0)[2] + 0.75

  -- manim drives d with an updater, 4 - 2.5 sin(t / 4); here a play of the
  -- same function over the waiting time.
  local function l1x() return nl:n2p(mean - d:get_value()) end
  local function l2x() return nl:n2p(mean + d:get_value()) end
  local m_label = m.Tex('m', { color = C.MEAN_COLOR })
  m_label:move_to(m.vec(m_dot:get_x(), label_y, 0))
  label7:move_to(m_label)

  local show_d = m.ValueTracker(0)
  local final3 = m.ValueTracker(0)
  local movers = m.always_redraw(function()
    local p1, p2 = l1x(), l2x()
    local g = m.VGroup(m.Dot(p1, { color = m.TEAL }), m.Dot(p2, { color = m.TEAL }))
    local t1 = m.Tex('\\lambda_1', { color = C.EIGEN_COLORS[1] })
    t1:move_to(m.vec(p1[1], label_y, 0))
    local t2 = m.Tex('\\lambda_2', { color = C.EIGEN_COLORS[2] })
    t2:move_to(m.vec(p2[1], label_y, 0))
    local a1 = m.Arrow(m.vec(m_label:get_left()[1] - 0.1, label_y, 0), m.vec(t1:get_right()[1] + 0.1, label_y, 0),
      { buff = 0, stroke_width = 3, tip_length = 0.2 })
    local a2 = m.Arrow(m.vec(m_label:get_right()[1] + 0.1, label_y, 0), m.vec(t2:get_left()[1] - 0.1, label_y, 0),
      { buff = 0, stroke_width = 3, tip_length = 0.2 })
    g:add(t1, t2, a1, a2)
    local s = show_d:get_value()
    local f = final3:get_value()
    local function words(a, b, arrow)
      local q = m.Tex(a)
      q:next_to(arrow, m.UP, m.SMALL_BUFF)
      q:set_opacity(1 - s)
      local dd = m.Tex(b)
      dd:next_to(arrow, m.UP, m.SMALL_BUFF)
      dd:set_opacity(s * (1 - f))
      g:add(q, dd)
    end
    words('-??', '-d', a1)
    words('+??', '+d', a2)
    return g
  end)
  scene:add(nl, m_dot, label7, movers)
  local d_wave = function(t) return 4 - 2.5 * math.sin(0.25 * t) end
  scene:play(m.UpdateFromAlphaFunc(d, function(mob, a) mob:set_value(d_wave(8 * a)) end,
    { run_time = 8, rate_func = m.linear }))
  scene:section('Call the distance d', { source = 210 })
  scene:play(m.ChangeValue(show_d, 1), m.UpdateFromAlphaFunc(d, function(mob, a) mob:set_value(d_wave(8 + a)) end,
    { rate_func = m.linear }))
  scene:play(m.UpdateFromAlphaFunc(d, function(mob, a) mob:set_value(d_wave(9 + 3 * a)) end,
    { run_time = 3, rate_func = m.linear }))

  scene:section('Their product is 40', { source = 213 })
  local S = function(s) return C.tc(C.MEAN_COLOR, s) end
  local D = function(s) return C.tc(m.GREY_A, s) end
  local texs = {
    C.row({ '(' .. S('7') .. ' + ' .. D('d') .. ')(' .. S('7') .. ' - ' .. D('d') .. ')' }),
    C.row({ S('7') .. '^2 - ' .. D('d') .. '^2', '=' }),
    C.row({ '40', '=' }),
    C.row({ D('d') .. '^2', '=', S('7') .. '^2', '-', '40' }),
    C.row({ D('d') .. '^2', '=', '9' }),
    C.row({ D('d'), '=', '3' }),
  }
  local top = m.VGroup(texs[3], texs[2], texs[1])
  top:arrange(m.RIGHT)
  top:next_to(nl, m.DOWN, m.MED_LARGE_BUFF):to_edge(m.LEFT, m.LARGE_BUFF)
  local eqx = texs[3][2]:get_x()
  for k = 4, 6 do
    texs[k]:next_to(texs[k - 1], m.DOWN, m.MED_LARGE_BUFF)
    texs[k]:shift((eqx - texs[k][2]:get_x()) * m.RIGHT)
  end
  texs[1]:save_state()
  texs[1]:move_to(texs[2], m.UL)
  scene:play(m.Write(m.VGroup(texs[3], texs[1])))
  scene:wait(3)
  scene:play(m.Restore(texs[1]))
  scene:play(m.TransformFromCopy(texs[1], texs[2], { path_arc = 45 * m.DEGREES }))
  scene:wait(3)
  scene:play(m.TransformFromCopy(m.VGroup(texs[3][1], texs[3][2], texs[2][1]), m.VGroup(texs[4][5], texs[4][2],
    m.VGroup(texs[4][1], texs[4][3], texs[4][4])), { path_arc = -45 * m.DEGREES }))
  scene:wait(2)
  scene:play(m.FadeIn(texs[5], { shift = m.DOWN }))
  scene:wait()
  scene:play(m.FadeIn(texs[6], { shift = m.DOWN }))

  scene:section('So the values are 4 and 10', { source = 234 })
  scene:play(m.ChangeValue(d, 3, { rate_func = m.rush_into }))
  local plus_3 = m.Tex('+3')
  plus_3:next_to(m.vec((nl:n2p(7)[1] + nl:n2p(10)[1]) / 2, label_y, 0), m.UP, 0.25)
  local minus_3 = m.Tex('-3')
  minus_3:next_to(m.vec((nl:n2p(7)[1] + nl:n2p(4)[1]) / 2, label_y, 0), m.UP, 0.25)
  scene:play(m.ChangeValue(final3, 1),
    m.LaggedStart(m.FadeIn(minus_3, { shift = 0.25 * m.UP }), m.FadeIn(plus_3, { shift = 0.25 * m.UP }),
      { lag_ratio = 0.25 }))
  scene:wait()
  local rects = m.VGroup(
    m.SurroundingRectangle(m.VGroup(m.Dot(m.vec(nl:n2p(4)[1], label_y + 0.3, 0)), nl:get_number_mobjects()[5])),
    m.SurroundingRectangle(m.VGroup(m.Dot(m.vec(nl:n2p(10)[1], label_y + 0.3, 0)), nl:get_number_mobjects()[11])))
  scene:play(m.LaggedStartMap(m.ShowCreation, rects, { lag_ratio = 0.3 }))
  scene:wait(2)
  scene:play(m.LaggedStartMap(m.FadeOut, rects, { lag_ratio = 0.3 }))

  scene:section('In general, d squared is m squared minus p', { source = 242 })
  -- AskIfThatsBetter's bubble, which the video shows over this scene.
  scene:wait(3)
  scene:play(m.PiCreatureSays(o.randy, 'Is that better?', { target_mode = 'sassy', look_at = m.UL }))
  scene:wait(1.5)
  scene:play(m.RemovePiCreatureBubble(o.randy, { target_mode = 'pondering', look_at = m.UL }))
  -- Replace 7 by m and 40 by p.
  local general = {
    C.row({ '(' .. C.M .. ' + ' .. D('d') .. ')(' .. C.M .. ' - ' .. D('d') .. ')' }),
    C.row({ C.M .. '^2 - ' .. D('d') .. '^2', '=' }),
    C.row({ C.P, '=' }),
    C.row({ D('d') .. '^2', '=', C.M .. '^2', '-', C.P }),
  }
  for k = 1, 4 do
    general[k]:move_to(texs[k])
    if k == 4 then general[k]:align_to(texs[4], m.LEFT) end
  end
  local m_label2 = m_label:copy()
  scene:play(m.FadeOut(label7, { shift = 0.25 * m.UP }), m.FadeIn(m_label2, { shift = 0.25 * m.UP }),
    m.ReplacementTransform(texs[1], general[1]), m.ReplacementTransform(texs[2], general[2]),
    m.FadeOut(texs[5]), m.FadeOut(texs[6]))
  scene:play(m.ReplacementTransform(texs[3], general[3]), m.ReplacementTransform(texs[4], general[4]))
  scene:wait()
  scene:play(m.FlashUnder(general[4]))
  scene:wait()

  local plus_form = m.Tex('+\\sqrt{\\,' .. C.M .. '^2 - ' .. C.P .. '}', { font_size = 24 })
  plus_form:move_to(plus_3, m.DOWN)
  local minus_form = m.Tex('-\\sqrt{\\,' .. C.M .. '^2 - ' .. C.P .. '}', { font_size = 24 })
  minus_form:move_to(minus_3, m.DOWN)
  local pre = m.VGroup(general[4][3], general[4][4], general[4][5])
  scene:play(m.TransformFromCopy(pre, minus_form), m.TransformFromCopy(pre, plus_form),
    m.FadeOut(m.VGroup(minus_3, plus_3), { shift = 0.25 * m.UP }))
  scene:wait()
  -- The number line and equations stay over the outline until parts/15.
  local top = {}
  for _, mob in ipairs(scene.mobjects) do
    if mob ~= o.randy and mob ~= o.ex then top[#top + 1] = mob end
  end
  ctx.mpe_top = top
end
