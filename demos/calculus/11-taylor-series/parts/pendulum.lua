-- Pendulum (chapter10.py) as steps on a state table, so
-- PendulumWithBetterApprox can rerun it with its own CONFIG: the swinging
-- pendulum, the height R(1 - cos(theta)) of its weight, Morty angry at the
-- cosine, and the substitution cos(theta) ~ 1 - theta^2/2.
--
-- Adapted from 3Blue1Brown's "Taylor series" (_2017/eoc/chapter10.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

local P = {}
local PI = math.pi

local DEFAULTS = {
  anchor_point = 3 * m.UP + 4 * m.LEFT, radius = 4, weight_radius = 0.2, angle = PI / 6,
  approx_tex = { '\\approx 1 - ', '{\\theta', '^2', '\\over', '2}' },
  leave_original_cosine = false, perform_substitution = true,
}

function P.new(config)
  local p = {}
  for k, v in pairs(DEFAULTS) do p[k] = v end
  for k, v in pairs(config or {}) do p[k] = v end
  return p
end

local function swing_rate_func(t) return (1 - math.cos(PI * t)) / 2 end

local function swing_kwargs(p)
  return { about_point = p.anchor_point, run_time = 1.7, rate_func = swing_rate_func }
end

function P.get_pendulum(p, angle)
  local line = m.Line(p.anchor_point, p.anchor_point + p.radius * m.DOWN, { color = m.WHITE })
  local weight = m.Circle({ radius = p.weight_radius, fill_color = m.GREY, fill_opacity = 1, stroke_width = 0 })
  weight:move_to(line:get_end())
  local result = m.VGroup(line, weight)
  result:rotate(angle or p.angle, { about_point = p.anchor_point })
  result.line, result.weight = line, weight
  return result
end

function P.get_ceiling(p)
  local line = m.Line(m.LEFT, m.RIGHT, { color = m.GREY })
  line:scale(m.FRAME_WIDTH / 2)
  line:move_to(p.anchor_point[2] * m.UP)
  return line
end

function P.get_trajectory_dots(p, n_dots, color)
  n_dots = n_dots or 40
  local arc_angle = PI / 6
  local dots = m.VGroup()
  for i = 0, n_dots - 1 do
    local angle = -2 * arc_angle * swing_rate_func(i / (n_dots - 1))
    dots:add(m.Dot(m.vec(math.cos(angle), math.sin(angle), 0), { radius = 0.004 }))
  end
  dots:set_color(color or m.YELLOW)
  dots:scale(p.radius, { about_point = m.ORIGIN })
  dots:rotate(-PI / 2 + arc_angle, { about_point = m.ORIGIN })
  dots:shift(p.anchor_point)
  return dots
end

function P.get_v_line(p)
  return m.DashedLine(p.anchor_point, p.anchor_point + p.radius * m.DOWN, { color = m.WHITE })
end

function P.get_h_line(p, angle, color)
  local start = p.anchor_point + p.radius * m.DOWN
  return m.Line(start, start + p.radius * math.sin(angle or p.angle) * m.RIGHT, { color = color or m.BLUE })
end

function P.get_radius_brace(p, angle)
  local brace = m.Brace(P.get_v_line(p), m.RIGHT)
  local label = brace:get_tex('R')
  local group = m.VGroup(brace, label)
  group:rotate(angle or p.angle, { about_point = p.anchor_point })
  label:rotate(-(angle or p.angle))
  return group
end

function P.get_height_brace(p, angle)
  angle = angle or p.angle
  local h_line = P.get_h_line(p, angle)
  local height = (1 - math.cos(angle)) * p.radius
  local line = m.Line(h_line:get_end(), h_line:get_end() + height * m.UP)
  return m.Brace(line, m.RIGHT)
end

function P.get_height_brace_tex(brace)
  local tex_mob = m.Tex('R', '\\big(1-', '\\cos(', '\\theta', ')', '\\big)')
  tex_mob:set_color_by_tex('theta', m.YELLOW)
  tex_mob:next_to(brace, m.RIGHT)
  return tex_mob
end

function P.get_arc_and_theta(p, angle)
  angle = angle or p.angle
  local arc = m.Arc({ start_angle = -PI / 2, angle = angle, color = m.YELLOW })
  local theta = m.Tex('\\theta'):set_color(m.YELLOW)
  theta:next_to(arc:point_from_proportion(0.5), m.DOWN, m.SMALL_BUFF)
  arc:shift(p.anchor_point)
  theta:shift(p.anchor_point)
  return arc, theta
end

function P.get_cosine_approx(p)
  local approx = m.Tex(unpack(p.approx_tex))
  approx:set_color_by_tex('theta', m.YELLOW)
  approx.theta_squared_over_two = m.VGroup(approx[2], approx[3], approx[4], approx[5])
  return approx
end

function P.draw_pendulum(scene, p)
  local pendulum = P.get_pendulum(p)
  scene:add(P.get_ceiling(p))
  scene:play(m.Create(pendulum.line))
  scene:play(m.DrawBorderThenFill(pendulum.weight, { run_time = 1 }))
  p.pendulum = pendulum
end

function P.show_oscillation(scene, p)
  local kwargs = swing_kwargs(p)
  local dots = P.get_trajectory_dots(p)
  scene:play(m.Create(dots, { rate_func = m.linear, run_time = kwargs.run_time }),
    m.Rotate(p.pendulum, -2 * p.angle, kwargs))
  for _, k in ipairs({ 2, -2, 2 }) do scene:play(m.Rotate(p.pendulum, k * p.angle, kwargs)) end
  scene:wait()
end

function P.show_height(scene, p)
  local v_line, h_line = P.get_v_line(p), P.get_h_line(p)
  local radius_brace, height_brace = P.get_radius_brace(p), P.get_height_brace(p)
  local height_tex = P.get_height_brace_tex(height_brace)
  local arc, theta = P.get_arc_and_theta(p)
  local R, th = height_tex[1], height_tex[4]
  local to_write = m.VGroup(height_tex[2], height_tex[3], height_tex[5], height_tex[6])
  scene:play(m.Create(h_line), m.GrowFromCenter(height_brace))
  scene:play(m.Create(v_line), m.Create(arc), m.Write(theta))
  scene:play(m.GrowFromCenter(radius_brace))
  scene:wait(2)
  scene:play(m.Write(to_write), m.ReplacementTransform(radius_brace[2]:copy(), R),
    m.ReplacementTransform(theta:copy(), th), { run_time = 2 })
  scene:wait(2)
  p.arc, p.theta, p.height_tex_R = arc, theta, R
  p.h_line, p.v_line, p.radius_brace, p.height_brace = h_line, v_line, radius_brace, height_brace
  p.height_tex = height_tex
  p.cosine = m.VGroup(height_tex[3], height_tex[4], height_tex[5])
  p.one_minus = m.VGroup(height_tex[2], height_tex[6])
end

function P.get_angry_at_cosine(scene, p)
  local cosine = p.cosine
  local morty = m.Mortimer():to_corner(m.DR)
  if p.leave_original_cosine then
    local cosine_copy = cosine:copy()
    scene:add(cosine_copy)
    p.one_minus:add(cosine_copy)
  end
  scene:play(m.FadeIn(morty))
  scene:play(cosine:animate():next_to(morty, m.UP), morty:animate():change('angry', morty:get_top() + m.UP))
  scene:wait()
  scene:play(m.Blink(morty))
  scene:wait()
  p.morty = morty
end

function P.substitute_approximation(scene, p)
  local morty, cosine = p.morty, p.cosine
  local cosine_approx = P.get_cosine_approx(p)
  cosine_approx:next_to(cosine, m.UR)
  cosine_approx:to_edge(m.RIGHT)
  local target = cosine:copy():next_to(cosine_approx, m.LEFT)
  scene:play(m.FadeIn(cosine_approx, { run_time = 2, lag_ratio = 0.5 }), m.Transform(cosine, target),
    morty:animate():change('pondering', cosine_approx))
  scene:wait()
  if not p.perform_substitution then return end
  local moved = cosine_approx.theta_squared_over_two:copy()
  scene:play(moved:animate():next_to(p.height_tex_R, m.RIGHT, m.SMALL_BUFF), m.FadeOut(p.one_minus),
    morty:animate():look_at(p.height_tex_R), { run_time = 2 })
  scene:play(morty:animate():change('thinking', p.height_tex_R))
  -- transition_to_alt_config(angle = pi/12): every piece takes its place
  -- for the smaller angle.
  local angle = PI / 12
  local arc, theta = P.get_arc_and_theta(p, angle)
  local new_brace = P.get_height_brace(p, angle)
  local shift = new_brace:get_center() - p.height_brace:get_center()
  scene:play(
    m.Transform(p.pendulum, P.get_pendulum(p, angle)), m.Transform(p.h_line, P.get_h_line(p, angle)),
    m.Transform(p.radius_brace, P.get_radius_brace(p, angle)), m.Transform(p.height_brace, new_brace),
    m.Transform(p.arc, arc), m.Transform(p.theta, theta),
    m.VGroup(p.height_tex_R, moved):animate():shift(shift), { run_time = 2 })
  p.angle = angle
end

function P.show_confusion(scene, p)
  local randy = m.Randolph({ color = m.BLUE_C })
  randy:scale(0.8)
  randy:next_to(p.cosine, m.DL)
  randy:to_edge(m.DOWN)
  scene:play(m.FadeIn(randy))
  scene:play(randy:animate():change('confused', p.cosine))
  scene:play(randy:animate():look_at(p.height_tex_R))
  scene:wait()
  scene:play(randy:animate():look_at(p.cosine))
  scene:play(m.Blink(randy))
  scene:wait()
end

return P
