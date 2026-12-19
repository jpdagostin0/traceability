-- DiscussLowercaseDs, first half: RefreshOnDerivativeDefinition's graph
-- moves aside for a pi creature, the dx in the limit becomes Delta x, then
-- h, and the formal definition on the right is compared with df/dx on the
-- left, whose lowercase d's have the limit built in. The rest of the class
-- (h_is_finite) follows the rant's opening, in part 07.
--
-- Adapted from 3Blue1Brown's "Limits, L'Hopital's rule, and epsilon delta
-- definitions" (_2017/eoc/chapter7.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene, ctx)
  scene:section('Lowercase d: the variable h', { source = 138 })
  local r = ctx.refresh
  local axes, ss_group = r.axes, r.ss_group

  -- skip_superclass_anims: RefreshOnDerivativeDefinition has just played.
  local pi_creature = m.Mortimer():to_corner(m.DR)
  axes:animate_secant_slope_group_change(scene, ss_group, { target_dx = r.start_dx, run_time = 1,
    added_anims = { m.Restore(r.nudged_x_v_line) } })
  local everything = m.VGroup(axes, r.graph, r.graph_label, ss_group, r.start_x_v_line, r.nudged_x_v_line,
    r.input_copy, r.lim, r.dx_to_0, r.new_deriv)
  scene:play(everything:animate():shift(m.LEFT * 2.5), m.FadeIn(pi_creature))

  -- replace_dx_terms
  local dx_list = { r.dx_to_0[1] }
  for _, part in ipairs(r.new_deriv:get_parts_by_tex('dx').submobjects) do dx_list[#dx_list + 1] = part end
  local mover = dx_list[1]
  local initial_right = mover:get_right()
  scene:play(mover:animate():scale(1.5):next_to(pi_creature:get_corner(m.UL), m.UP, m.MED_SMALL_BUFF),
    pi_creature:animate():change_mode('sassy'), { path_arc = math.pi / 2 })
  scene:play(m.Blink(pi_creature))
  scene:wait()
  for _, tex in ipairs({ '\\Delta x', 'h' }) do
    local replacements = {}
    for i, dx in ipairs(dx_list) do
      replacements[i] = m.Tex(tex):set_color(r.dx_color):move_to(dx, m.DOWN)
    end
    scene:play(m.Transform(m.VGroup(unpack(dx_list)), m.VGroup(unpack(replacements))),
      pi_creature:animate():change_mode('raise_right_hand'))
    scene:wait()
  end
  scene:play(mover:animate():scale(0.9):move_to(initial_right, m.RIGHT), pi_creature:animate():change_mode('happy'))
  scene:play(r.dx_to_0:animate():next_to(r.lim, m.DOWN, m.SMALL_BUFF))
  scene:wait()

  -- compare_rhs_and_lhs
  scene:section('df/dx and the formal definition', { source = 151 })
  r.derivative:restore()
  local lhs = r.derivative
  local equals = m.Tex('=')
  local rhs = m.VGroup(r.lim, r.dx_to_0, r.new_deriv)
  rhs:generate_target()
  rhs.target:next_to(pi_creature, m.UP, m.MED_LARGE_BUFF)
  rhs.target:to_edge(m.RIGHT)
  equals:next_to(rhs.target, m.LEFT)
  lhs:next_to(equals, m.LEFT)

  -- Circles around the d of df and of dx (the parts' first glyphs).
  local d_circles = m.VGroup()
  for _, tex in ipairs({ 'df', 'dx' }) do
    local part = lhs:get_part_by_tex(tex)
    local w, h = part:get_width() * 0.5, part:get_height()
    local circle = m.Circle({ color = m.BLUE_B })
    circle:stretch_to_fit_width(w)
    circle:stretch_to_fit_height(h)
    circle:move_to(part:get_left() + m.RIGHT * (w / 2))
    circle:scale(1.5):rotate(-math.pi / 12)
    d_circles:add(circle)
  end
  local d_words = m.TexText('Limit idea is built in')
  d_words:next_to(d_circles, m.DOWN)
  d_words:set_color(m.BLUE_B)

  local function rect_around(lo, hi)
    local b = m.MED_SMALL_BUFF
    return m.Rectangle({ width = hi[1] - lo[1] + 2 * b, height = hi[2] - lo[2] + 2 * b, color = m.GREEN_B })
      :move_to((lo + hi) / 2)
  end
  local lhs_rect = rect_around(lhs:get_bounds())
  local rhs_rect = rect_around(rhs.target:get_bounds())
  local formal_definition_words = m.TexText('Formal derivative definition')
  formal_definition_words:set_width(rhs_rect:get_width())
  formal_definition_words:next_to(rhs_rect, m.UP)
  formal_definition_words:set_color(m.GREEN_B)
  formal_definition_words:add_background_rectangle()

  local df = m.VGroup(lhs:get_part_by_tex('df'))
  local df_target = r.new_deriv:get_parts_by_tex('f')

  scene:play(m.MoveToTarget(rhs), m.Write(lhs), m.Write(equals))
  scene:play(m.Create(d_circles, { run_time = 2 }), pi_creature:animate():change_mode('pondering'))
  scene:play(m.Write(d_words))
  axes:animate_secant_slope_group_change(scene, ss_group, { target_dx = 0.01,
    added_anims = { m.Transform(r.nudged_x_v_line, r.start_x_v_line, { run_time = 3 }) } })
  pi_creature:change_mode('thinking')
  scene:wait(2)
  scene:play(m.Create(lhs_rect), m.FadeOut(d_circles), m.FadeOut(d_words))
  scene:wait(2)
  scene:play(m.ReplacementTransform(lhs_rect, rhs_rect), pi_creature:animate():change_mode('raise_right_hand'))
  scene:wait(2)
  scene:play(m.ReplacementTransform(df:copy(), df_target, { path_arc = -math.pi / 2, run_time = 2 }))
  scene:wait(2)
  scene:play(m.Indicate(m.VGroup(rhs[1], rhs[2]), { run_time = 2 }))
  scene:wait()

  scene:play(m.Write(formal_definition_words))
  scene:play(pi_creature:animate():change('happy', formal_definition_words))
  scene:wait(2)

  lhs:add_background_rectangle()
  scene:add(rhs_rect, rhs)
  ctx.lowercase = {
    pi_creature = pi_creature, lhs = lhs, rhs = rhs, rhs_rect = rhs_rect,
    definition_group = m.VGroup(lhs, equals, rhs_rect, rhs, formal_definition_words),
  }
end
