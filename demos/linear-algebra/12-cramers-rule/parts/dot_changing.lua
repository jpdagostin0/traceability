-- ShowDotProductChanging (and ShowDotProductChangingAwayFromZero, its
-- CONFIG changed): two vectors' dot product before and after a matrix.
--
-- Adapted from 3Blue1Brown's "Cramer's rule, explained geometrically"
-- (_2018/cramer.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene, cfg)
  scene:setup_linear_transformation({
    foreground_plane_kwargs = { x_radius = 2 * m.FRAME_WIDTH, y_radius = 2 * m.FRAME_HEIGHT },
  })
  local v_mob = scene:add_vector(cfg.v, { color = cfg.v_color, animate = false })
  local w_mob = scene:add_vector(cfg.w, { color = cfg.w_color, animate = false })
  local function vec_tex(s) return '\\vec{\\textbf{' .. s .. '}}' end
  local v_label = scene:add_transformable_label(v_mob, cfg.v_label, { at_tip = true, animate = false,
    new_label = 'T(' .. vec_tex(cfg.v_label) .. ')' })
  local w_label = scene:add_transformable_label(w_mob, cfg.w_label, { at_tip = true, animate = false,
    new_label = 'T(' .. vec_tex(cfg.w_label) .. ')' })

  local function get_equation(rhs)
    local equation = m.VGroup(v_label:copy(), m.Tex('\\cdot'), w_label:copy(), m.Tex(rhs))
    equation:arrange(m.RIGHT, m.SMALL_BUFF)
    equation:add_to_back(m.BackgroundRectangle(equation))
    equation:scale(1.5)
    equation:set_z_index(101)
    return equation
  end

  local start_equation = get_equation(cfg.rhs1)
  start_equation:to_corner(m.UR)
  scene:play(
    m.Write(m.VGroup(start_equation[1], start_equation[3], start_equation[5])),
    m.ReplacementTransform(v_label:copy(), start_equation[2]),
    m.ReplacementTransform(w_label:copy(), start_equation[4])
  )
  scene:wait()
  scene:add_foreground_mobject(start_equation)
  scene:apply_matrix(cfg.matrix)
  scene:wait()

  local end_equation = get_equation(cfg.rhs2)
  end_equation:next_to(start_equation, m.DOWN, nil, m.RIGHT)
  scene:play(
    m.FadeIn(end_equation[1]),
    m.ReplacementTransform(m.VGroup(start_equation[3], start_equation[5]):copy(),
      m.VGroup(end_equation[3], end_equation[5])),
    m.ReplacementTransform(v_label:copy(), end_equation[2]),
    m.ReplacementTransform(w_label:copy(), end_equation[4])
  )
  scene:wait(2)
end
