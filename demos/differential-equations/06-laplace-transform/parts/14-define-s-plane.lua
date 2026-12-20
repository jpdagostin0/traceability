-- DefineSPlane (SPlane): every point of the s-plane stands for a whole
-- function e^{st}: imaginary parts set the oscillation, real parts decay or
-- growth.
--
-- Adapted from 3Blue1Brown's "But what is a Laplace Transform?" (_2025/laplace/exponentials.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local L = require 'parts.laplace'
local S = require 'parts.splane'

return function(scene)
  scene:section('The s-plane', { source = 292 })
  scene:clear()
  L.flat(scene)
  local st = S.build({ s0 = { 0, 0 }, s_tex = 'a' })
  S.add(scene, st)
  local ct = st.ct
  S.tick(scene, st, 3, { ct.to(-0.1, 1.5, { run_time = 3 }) })
  S.tick(scene, st, 3)
  local name = m.Text('S-plane', { font_size = 90, color = m.YELLOW }):next_to(st.s_plane, m.UP)
  local flash = m.SurroundingRectangle(st.s_plane, { buff = m.MED_SMALL_BUFF, color = m.YELLOW, stroke_width = 5 })
  S.tick(scene, st, 4, { m.ShowCreationThenDestruction(flash, { run_time = 4 }) })
  S.tick(scene, st, 1)
  S.tick(scene, st, 3, { ct.to(-0.2, -1, { run_time = 3 }) })
  scene:section('Each point is a function', { source = 306 })
  L.reorient(scene, 0, 0, { 0.49, 0.34, 0 }, 9.65, 1)
  scene:play(m.Write(name))
  S.tick(scene, st, 1)
  -- The grid of exponential pieces.
  local pieces, dots = m.VGroup(), m.VGroup()
  for a = -2, 2 do
    for b = -2, 2 do
      local icon = L.exp_icon(a, b):move_to(st.s_plane:n2p(0.85 * a, 0.85 * b))
      pieces:add(icon)
      dots:add(m.Dot(icon:get_center(), { radius = 0.1, color = m.YELLOW }))
    end
  end
  scene:remove(st.out, st.s_label, st.s_dot)
  scene:play(m.LaggedStartMap(m.FadeIn, dots, { lag_ratio = 0.05 }), { run_time = 2 })
  scene:wait()
  local trans = {}
  for i = 1, 25 do trans[#trans + 1] = m.ReplacementTransform(dots[i], pieces[i]) end
  trans[#trans + 1] = { lag_ratio = 0.05, run_time = 3 }
  scene:play(m.LaggedStart(unpack(trans)))
  scene:wait()
  local rect = m.SurroundingRectangle(pieces[7], { buff = m.SMALL_BUFF, color = m.TEAL, stroke_width = 3 })
  scene:play(m.Create(rect))
  scene:wait()
  scene:play(L.surround(rect, m.VGroup(st.exp_plane, st.exp_label), { buff = 0.2 }))
  scene:play(m.FadeOut(rect))
  -- Rows: imaginary parts; then columns: real parts.
  scene:section('Imaginary part: oscillation', { source = 322 })
  local rows, cols = {}, {}
  for j = 1, 5 do
    rows[j] = m.VGroup()
    cols[j] = m.VGroup()
    for i = 1, 5 do
      rows[j]:add(pieces[(i - 1) * 5 + j])
      cols[j]:add(pieces[(j - 1) * 5 + i])
    end
  end
  scene:play(pieces:animate():set_opacity(0.3))
  scene:play(rows[3]:animate():set_opacity(1))
  scene:play(rows[3]:animate():set_opacity(0.3), rows[2]:animate():set_opacity(1), rows[4]:animate():set_opacity(1))
  scene:play(rows[1]:animate():set_opacity(1), rows[5]:animate():set_opacity(1), rows[2]:animate():set_opacity(0.3),
    rows[4]:animate():set_opacity(0.3))
  scene:wait()
  scene:play(pieces:animate():set_opacity(1))
  scene:section('Real part: decay or growth', { source = 333 })
  scene:play(pieces:animate():set_opacity(0.3))
  local last
  for j = 1, 5 do
    if last then scene:play(last:animate():set_opacity(0.3), cols[j]:animate():set_opacity(1))
    else scene:play(cols[j]:animate():set_opacity(1)) end
    last = cols[j]
  end
  scene:play(pieces:animate():set_opacity(1))
  scene:wait()
end
