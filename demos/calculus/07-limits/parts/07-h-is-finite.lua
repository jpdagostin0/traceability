-- DiscussLowercaseDs, second half (h_is_finite): no "infinitely small" in
-- the formal definition; h is the same finite nudge as dx, seen in a zoomed
-- view of the secant's tiny legs. The class's last lines follow
-- OtherViewsOfDx, in part 09.
--
-- Adapted from 3Blue1Brown's "Limits, L'Hopital's rule, and epsilon delta
-- definitions" (_2017/eoc/chapter7.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local Z = require 'parts.zoom'

return function(scene, ctx)
  scene:section('No infinitely small', { source = 191 })
  local r, l = ctx.refresh, ctx.lowercase
  local axes, ss_group, pi_creature = r.axes, r.ss_group, l.pi_creature
  local definition_group = l.definition_group

  scene:play(m.FadeOut(r.graph_label), definition_group:animate():center():to_corner(m.UR),
    pi_creature:animate():change('sassy', pi_creature:get_center() + m.UP * 4))
  scene:wait()

  local words = m.TexText("No ``infinitely small''")
  words:next_to(definition_group, m.DOWN, m.LARGE_BUFF)
  local arrow = m.Arrow(words:get_top(), l.rhs_rect:get_bottom(), { color = m.WHITE })

  local h_group = m.VGroup(l.rhs[2]:get_part_by_tex('dx'))
  for _, part in ipairs(l.rhs[3]:get_parts_by_tex('dx').submobjects) do h_group:add(part) end
  local moving_h = h_group[1]
  local original_center = moving_h:get_center()
  local dx_group = m.VGroup()
  for _, h in ipairs(h_group.submobjects) do
    local dx = m.Tex('dx')
    dx:set_color(h:get_color())
    dx:set_height(h:get_height())
    dx:move_to(h)
    dx_group:add(dx)
  end
  local moving_dx = dx_group[1]

  scene:play(m.Write(words), m.Create(arrow))
  scene:wait(2)

  scene:section('h is the same as dx', { source = 197 })
  scene:play(moving_h:animate():next_to(pi_creature:get_corner(m.UR), m.UP),
    pi_creature:animate():change_mode('raise_left_hand'))
  scene:wait()
  moving_dx:move_to(moving_h)
  h_group:save_state()
  scene:play(m.Transform(h_group, dx_group, { path_arc = math.pi }))
  scene:wait(2)
  scene:play(m.Restore(h_group, { path_arc = math.pi }))
  scene:play(moving_h:animate():move_to(original_center), pi_creature:animate():change_mode('plain'))
  scene:wait()

  -- Zoom in
  scene:section('A finitely small nudge', { source = 205 })
  local lil_rect = Z.activate(scene, { corner = m.UL })
  lil_rect:move_to(ss_group)
  lil_rect:scale(3)
  lil_rect:save_state()
  scene:wait()
  scene:add(l.rhs)
  scene:play(lil_rect:animate():set_width(ss_group.dx_line:get_width() * 4), { run_time = 4 })
  scene:wait()
  local dx = ss_group.dx_label
  dx:save_state()
  local h = m.Tex('h')
  h:set_color(dx:get_color())
  h:set_height(dx:get_height())
  h:move_to(dx)
  scene:play(m.Transform(dx, h, { path_arc = math.pi }))
  scene:play(m.Indicate(dx))
  scene:wait()
  scene:play(m.Restore(dx, { path_arc = math.pi }))
  scene:play(m.Restore(lil_rect, { run_time = 4 }))
  scene:wait()
  scene:deactivate_zooming()
  scene:wait()

  -- The video cuts to OtherViewsOfDx here and comes back for the rest.
  l.saved = require('parts.resume').stash(scene)
end
