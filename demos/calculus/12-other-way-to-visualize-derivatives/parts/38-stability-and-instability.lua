-- StabilityAndInstability: phi is a stable fixed point, -1/phi an
-- unstable one; |df/dx| < 1 versus > 1 decides.
--
-- Adapted from 3Blue1Brown's "The other way to visualize derivatives"
-- (_2018/alt_calc.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local A = require 'parts.analyze'

return function(scene)
  scene:section('Stable and unstable fixed points', { source = 743 })
  local s = A.setup(scene, { num_initial_applications = 0 })
  scene:force_skipping()
  A.add_function_title(s)
  A.repeatedly_apply_function(s)
  A.show_phi_and_phi_bro(s)
  scene:revert_to_original_skipping_status()

  -- label_stability
  s.title:to_corner(m.UL)
  local stable_label = m.TexText('Stable fixed point'):scale(0.8)
  local unstable_label = m.TexText('Unstable fixed point'):scale(0.8)
  stable_label:next_to(s.phi_label, m.UP)
  unstable_label:next_to(s.phi_bro_label, m.UP)
  local arrow_groups = {}
  for k, point in ipairs({ s.input_phi_point, s.input_phi_bro_point }) do
    local arrows = m.VGroup()
    for _, a in ipairs(s.all_arrows.submobjects) do
      local d = a:get_start() - point
      if math.sqrt(d[1] * d[1] + d[2] * d[2]) < 0.75 then
        arrows:add(a:copy():set_stroke(m.PINK, 3, 1):set_fill(m.PINK, 1))
      end
    end
    arrow_groups[k] = arrows
  end
  local function flash(arrows)
    return m.LaggedStartMap(function(a)
      return m.ApplyMethod(a, function(c) c:set_color(m.YELLOW) end, { rate_func = m.there_and_back_with_pause })
    end, arrows, { lag_ratio = 0.7, run_time = 2 })
  end
  s.phi_arrow:set_z_index(100)
  s.phi_bro_arrow:set_z_index(100)
  scene:play(m.Write(stable_label), m.LaggedStartMap(m.GrowArrow, arrow_groups[1], { lag_ratio = 0 }))
  scene:play(flash(arrow_groups[1]))
  scene:play(m.Write(unstable_label), m.LaggedStartMap(m.GrowArrow, arrow_groups[2], { lag_ratio = 0 }))
  scene:play(flash(arrow_groups[2]))
  scene:wait()

  -- write_derivative_fact
  scene:section('The size of the derivative decides', { source = 758 })
  for k, char in ipairs({ '<', '>' }) do
    local label = k == 1 and stable_label or unstable_label
    local deriv_label = m.Tex('\\big|', '\\frac{df}{dx}(', 'x', ')', '\\big|', char, '1', { display = true })
    deriv_label[3]:set_color(m.YELLOW)
    deriv_label:next_to(label, m.UP)
    local dot_group = m.VGroup()
    local moves = {}
    for _, a in ipairs(arrow_groups[k].submobjects) do
      local start_point = s.input_line:n2p(s.input_line:p2n(a:get_start()))
      local end_point = s.output_line:n2p(s.output_line:p2n(a:get_end()))
      local dot = m.Dot(start_point, { radius = 0.05, color = m.YELLOW })
      dot_group:add(dot)
      moves[#moves + 1] = dot:animate({ run_time = 2 }):move_to(end_point)
    end
    scene:play(m.FadeInFromDown(deriv_label))
    scene:play(m.LaggedStartMap(m.GrowFromCenter, dot_group, { run_time = 2 }))
    scene:play(unpack(moves))
    scene:wait()
  end
end
