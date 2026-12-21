-- EpsilonDeltaExample: back on the hole at 12, a distance epsilon around
-- 12; for that epsilon there is a delta around 0 whose inputs all land
-- within epsilon of 12 (seen in a zoomed view of the input range); and for
-- a smaller epsilon, a smaller delta.
--
-- Adapted from 3Blue1Brown's "Limits, L'Hopital's rule, and epsilon delta
-- definitions" (_2017/eoc/chapter7.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local G = require 'parts.limit-graph'
local P = require 'parts.graph-limit-expression'
local Z = require 'parts.zoom'

local epsilon_list = { 2, 1, 0.5 }
local zoom_factor = 6

return function(scene)
  scene:section('When a limit exists', { source = 503 })
  scene:clear()
  local delta_list = {}
  for i, epsilon in ipairs(epsilon_list) do delta_list[i] = epsilon / 6 end

  -- skip_superclass_anims
  scene:force_skipping()
  local s = P.construct(scene, false)
  G.animate_change(scene, s, s.ed_group, s.big_delta)
  s.holes:restore()
  scene:add(s.holes)
  scene:revert_to_original_skipping_status()
  scene:wait(2)

  -- introduce_epsilon
  scene:section('A distance epsilon around 12', { source = 523 })
  local epsilon_group = G.get_epsilon_group(s, epsilon_list[1])
  local small_epsilon_group = G.get_epsilon_group(s, epsilon_list[2])
  local twelve_line = epsilon_group.limit_line
  local twelve = s.rhs[2]
  local twelve_copy = twelve:copy()
  twelve_copy:next_to(twelve_line)

  local distance = m.TexText('Distance')
  distance:next_to(epsilon_group.labels, m.DOWN, m.LARGE_BUFF)
  distance:to_edge(m.RIGHT)
  local arrows = m.VGroup()
  for _, label in ipairs(epsilon_group.labels.submobjects) do
    arrows:add(m.Arrow(distance:get_top(), label:get_right(), { color = m.YELLOW_C }))
  end

  scene:play(m.Create(twelve_line))
  scene:play(m.Write(twelve_copy))
  scene:play(m.ReplacementTransform(twelve_copy, twelve))
  scene:wait()
  scene:play(m.ReplacementTransform(twelve_line:copy(), epsilon_group.epsilon_lines[1]),
    m.ReplacementTransform(twelve_line:copy(), epsilon_group.epsilon_lines[2]),
    m.GrowFromCenter(epsilon_group.braces[1]), m.GrowFromCenter(epsilon_group.braces[2]))
  scene:play(m.Write(epsilon_group.labels[1]), m.Write(epsilon_group.labels[2]))
  scene:play(m.Write(distance), m.Create(arrows))
  scene:wait()
  scene:play(m.FadeOut(distance), m.FadeOut(arrows))
  scene:play(m.Transform(epsilon_group, small_epsilon_group, { run_time = 2 }))
  scene:wait()

  -- match_epsilon
  scene:section('A range of inputs within delta of 0', { source = 537 })
  G.animate_change(scene, s, s.ed_group, delta_list[2], { run_time = 2, added_anims = {
    s.holes[1]:animate({ run_time = 2 }):scale(0.25), s.holes[2]:animate({ run_time = 2 }):scale(0.25),
  } })
  s.ed_group.delta = delta_list[2]
  scene:wait()

  -- zoom_in
  local lil_rect = Z.activate(scene, { corner = m.DR, zoom_factor = zoom_factor })
  lil_rect:move_to(s.graph_origin)
  lil_rect:scale(zoom_factor)
  scene:add(s.holes)
  scene:wait()
  scene:play(lil_rect:animate():scale(1 / zoom_factor))
  scene:wait()

  -- introduce_delta
  local delta_group = G.get_delta_group(s, delta_list[2], zoom_factor, s.holes[1]:get_height())
  scene:play(m.GrowFromCenter(delta_group.braces[1]), m.GrowFromCenter(delta_group.braces[2]))
  scene:play(m.Write(delta_group.labels[1]), m.Write(delta_group.labels[2]))
  scene:wait()
  scene:play(m.ReplacementTransform(s.ed_group.input_range:copy(), s.ed_group.output_range, { run_time = 2 }))
  scene:play(m.ApplyWave(m.VGroup(s.ed_group.output_range, s.holes[2]), { direction = m.RIGHT }))
  scene:wait(2)

  -- smaller_epsilon
  scene:section('Any epsilon, however small', { source = 558 })
  scene:play(m.Transform(epsilon_group, G.get_epsilon_group(s, epsilon_list[3])))
  scene:wait()
  local new_delta = delta_list[3]
  G.animate_change(scene, s, s.ed_group, new_delta, { added_anims = {
    m.Transform(delta_group, G.get_delta_group(s, new_delta, zoom_factor, s.holes[1]:get_height() * 0.5)),
    s.holes[1]:animate():scale(0.5), s.holes[2]:animate():scale(0.5),
  } })
  scene:wait(2)
  scene:deactivate_zooming()
end
