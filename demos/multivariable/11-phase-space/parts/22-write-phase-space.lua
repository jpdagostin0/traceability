-- HighAmplitudePendulum and WritePhaseSpace (phase_space.py,
-- wordy_scenes.py), PhysicistPhaseSpace (pi_scenes.py),
-- ReferencePiCollisionStateSpaces (staging.py): "phase space" written
-- over a pendulum swinging from 175 degrees, a physicist's position and
-- momentum axes, and the block collision video's state spaces (its clips
-- are placeholders here).
--
-- Adapted from 3Blue1Brown's "Differential equations, a tourist's guide"
-- (_2019/diffyq/part1/ of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local P = require 'parts.phase'

local DEG = math.pi / 180

return function(scene)
  scene:section('Phase space', { source = 1101 })
  C.reset(scene)
  -- HighAmplitudePendulum: damping 0.02, from 175 degrees at rest.
  local cfg = {}
  for k, v in pairs(P.BIG) do cfg[k] = v end
  cfg.damping, cfg.max_velocity_vector_length_to_length_ratio = 0.02, 1
  local plane = P.plane()
  local field = m.VectorField(P.field_func(plane, cfg), { max_magnitude = 3 })
  scene:add(plane, field)
  local th_tr, om_tr = m.ValueTracker(175 * DEG), m.ValueTracker(0)
  local driver = P.driver(scene, th_tr, om_tr, cfg)
  driver:track()
  local state = P.state_picture(scene, driver, cfg)
  state:to_edge(m.DOWN, m.SMALL_BUFF)
  P.show_state(scene, state, driver)
  local seg = driver:flow(40)
  scene:add(P.trajectory(scene, plane, seg, { color = m.WHITE, stroke_width = 2 }), P.state_dot(plane, driver))

  -- WritePhaseSpace
  local word = m.TexText('Phase space'):scale(2):shift(m.FRAME_WIDTH * m.LEFT / 4):to_edge(m.UP)
  word:add_background_rectangle()
  scene:add(word)
  local lines = m.VGroup()
  for i = 0, 49 do
    local a = 2 * math.pi * i / 50
    local v = m.vec(math.cos(a), math.sin(a), 0)
    lines:add(m.Line(v, v * 1.3, { color = m.YELLOW }))
  end
  lines:stretch_to_fit_width(word:get_width() * 1.5):stretch_to_fit_height(word:get_height() * 1.5):move_to(word)
  scene:play(m.ShowCreationThenDestruction(lines, { lag_ratio = 0.002, run_time = 1.5 }))
  scene:wait(10)
  state.pendulum:unfollow(scene)

  -- PhysicistPhaseSpace
  scene:section('Position and momentum', { source = 1113 })
  C.reset(scene)
  local name = m.TexText('Physicist'):scale(1.5):to_corner(m.DL, m.MED_SMALL_BUFF)
  local physy = m.Randolph({ color = m.GREY }):next_to(name, m.UP, m.SMALL_BUFF)
  m.VGroup(name, physy):shift_onto_screen()
  local axes = m.Axes({ x_range = { -1, 10, 1 }, y_range = { -1, 7, 1 }, x_length = 11, y_length = 8,
    axis_config = { stroke_width = 1 } })
  axes:set_height(6):next_to(physy, m.RIGHT):to_edge(m.UP)
  local x_label = m.TexText('Position'):next_to(axes.x_axis:get_right(), m.UP)
  local y_label = m.TexText('Momentum'):next_to(axes.y_axis:get_top(), m.RIGHT)
  local title = m.TexText('Phase space'):scale(1.5):set_color(m.YELLOW):move_to(axes)
  scene:add(name, physy)
  scene:play(physy:animate():change('angry'), m.Write(axes), m.FadeInFromDown(title))
  scene:wait(2)
  scene:play(m.GrowFromPoint(x_label, physy:get_corner(m.UR)),
    physy:animate():change('raise_right_hand', axes.x_axis:get_right()))
  scene:play(m.GrowFromPoint(y_label, physy:get_corner(m.UR)), physy:animate():look_at(axes.y_axis:get_top()))
  scene:wait(14)

  -- ReferencePiCollisionStateSpaces
  scene:section('The block collision puzzle', { source = 1134 })
  C.reset(scene)
  scene:add(C.grey_background())
  local ptitle = m.TexText('The block collision puzzle'):scale(1.5):to_edge(m.UP)
  local frames = m.VGroup()
  for i, caption in ipairs({ 'Sliding blocks', 'Their state space' }) do
    local f = m.ScreenRectangle({ height = 3.5, fill_opacity = 1, fill_color = m.BLACK, stroke_width = 1,
      stroke_color = m.WHITE })
    local label = m.TexText(caption):set_color(m.GREY_B):move_to(f)
    frames:add(m.VGroup(f, label))
  end
  frames:arrange(m.RIGHT, m.LARGE_BUFF)
  -- The second frame's picture: the circle of constant energy with the
  -- collision lines bouncing inside it.
  local circle = m.Circle({ radius = 1.3, color = m.YELLOW, stroke_width = 2 }):move_to(frames[2])
  local bounce = { circle:get_center() + m.vec(-1.3, 0, 0) }
  local c = circle:get_center()
  for k = 1, 12 do
    local a = math.pi + k * 0.48 * ((k % 2 == 0) and 1 or -1) * (k / 12 + 0.3)
    bounce[#bounce + 1] = c + m.vec(1.3 * math.cos(a), 1.3 * math.sin(a), 0)
  end
  local lines2 = m.VMobject(bounce, { color = m.WHITE, stroke_width = 1 })
  frames[2]:remove(frames[2][2])
  scene:add(ptitle, frames, circle, lines2)
  scene:wait(13)

  scene:section('Thinking of dynamics spatially', { source = 1147 })
  scene:wait(16)
end
