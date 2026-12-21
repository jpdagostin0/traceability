-- BringTwoRodsTogether (_2019/diffyq/part2/heat_equation.py): a rod at 90
-- degrees and one at 10 come together on the temperature axes, and the
-- graph of temperature along them evens out while the clock runs.
--
-- Adapted from 3Blue1Brown's "But what is a partial differential
-- equation? | DE2" (github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local H = require 'parts.heat'

return function(scene)
  C.start(scene, 'Two rods brought together', 39)
  local h = H.new({ kind = 'step', alpha = 1.0 })
  local axes = h.axes
  h:setup_clock(true)

  -- show_rods
  local function solid_rod(x0, x1, T)
    local a, b = h:P(x0, 0), h:P(x1, 0)
    return m.Rectangle({ width = b[1] - a[1], height = 0.2, fill_color = h:y_to_color(T), fill_opacity = 1,
      stroke_color = m.WHITE, stroke_width = 1 }):move_to((a + b) / 2)
  end
  local rod1, rod2 = solid_rod(0, 5, 90), solid_rod(5, 10, 10)
  local rods = m.VGroup(rod1, rod2)
  -- Their places on the axis, apart and together (built fresh: a copy of a
  -- group does not carry save_state, so restoring copies left the rods
  -- floating mid-screen).
  local function home() return m.VGroup(solid_rod(0, 5, 90), solid_rod(5, 10, 10)) end
  rods:space_out_submobjects(1.5)
  rods:center()
  local label1, label2 = m.Tex('90^\\circ'), m.Tex('10^\\circ')
  label1:next_to(rod1, m.DOWN)
  label2:next_to(rod2, m.DOWN)
  scene:play(m.FadeIn(rod1, { shift = m.UP }), m.Write(label1))
  scene:play(m.FadeIn(rod2, { shift = m.DOWN }), m.Write(label2))
  scene:wait()

  -- show_equilibration: the rods take their places, a little apart.
  local spaced = home()
  spaced:space_out_submobjects(1.1)
  scene:play(m.Write(h.axes_group), m.Transform(rods, spaced), m.FadeIn(h.clock), m.FadeIn(h.time_label),
    label1:animate():next_to(spaced[1], m.DOWN), label2:animate():next_to(spaced[2], m.DOWN))

  local graph = h:live_graph()
  scene:play(m.Create(graph),
    label1:animate():move_to(m.vec(label1:get_x(), axes:c2p(0, 87)[2] - 0.25, 0)),
    label2:animate():move_to(m.vec(label2:get_x(), axes:c2p(0, 13)[2] + 0.25, 0)))
  local together = home()
  scene:play(m.Transform(rods, together, { rate_func = m.rush_into }))
  local rod = h:live_rod(0, 10)
  scene:remove(rods)
  scene:add(rod)
  h:run_clock(scene, 13, { m.FadeOut(m.VGroup(label1, label2)) })
end
