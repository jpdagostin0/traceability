-- AskAboutShadowRelation: the surface area 4 pi R^2 next to four circles
-- of radius R, the sphere and the circles cut into little pieces.
--
-- Adapted from 3Blue1Brown's "But why is a sphere's surface area four times
-- its shadow?" (_2018/sphere_area.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local DEG = m.DEGREES
local R_COLOR = m.YELLOW
local SPACE_OUT_FACTOR = 1.15

local function show_area_pieces(scene, mobjects)
  local anims = {}
  for _, mob in ipairs(mobjects) do
    mob:generate_target()
    mob.target:space_out_submobjects(SPACE_OUT_FACTOR)
    anims[#anims + 1] = m.MoveToTarget(mob)
  end
  scene:play(unpack(anims))
  anims = {}
  for _, mob in ipairs(mobjects) do
    anims[#anims + 1] = m.LaggedStartMap(function(piece, o)
      o.rate_func = m.there_and_back
      return m.ApplyMethod(piece, function(x) x:set_fill(m.YELLOW, 1) end, o)
    end, mob, { lag_ratio = 0.25, run_time = 1.5 })
  end
  scene:play(unpack(anims))
end

local function unshow_area_pieces(scene, mobjects)
  local anims = {}
  for _, mob in ipairs(mobjects) do
    anims[#anims + 1] = mob:animate():space_out_submobjects(1 / SPACE_OUT_FACTOR)
  end
  scene:play(unpack(anims))
end

return function(scene)
  scene:section('Surface area 4 pi R squared', { source = 0 })
  scene:clear()

  -- show_surface_area
  local sphere = C.get_sphere()
  sphere:set_fill(m.BLUE_E, 0.5)
  local sa_equation = m.Tex('\\text{Surface area} = 4\\pi ', 'R', '^2')
  sa_equation:set_color_by_tex('R', m.BLUE)
  sa_equation:scale(1.5)
  sa_equation:to_edge(m.UP)
  scene:set_camera_orientation({ phi = 70 * DEG, theta = -90 * DEG, zoom = 1, focus = m.ORIGIN })
  scene:add_fixed_in_frame_mobjects(sa_equation)
  scene:play(m.Write(sphere), m.FadeInFromDown(sa_equation))
  scene:play(m.LaggedStartMap(function(piece, o)
    o.rate_func = m.there_and_back
    return m.UpdateFromAlphaFunc(piece, function(mob, a)
      mob:set_fill(m.interpolate_color(m.BLUE_E, m.YELLOW, a), 0.5 + 0.5 * a)
    end, o)
  end, sphere, { lag_ratio = 0.1, run_time = 4 }))
  -- The title is wider than the shift leaves room for: keep it in frame.
  sa_equation:generate_target()
  sa_equation.target:shift(3 * m.LEFT):shift_onto_screen()
  scene:play(
    sphere:animate():scale(0.75):shift(3 * m.LEFT),
    m.MoveToTarget(sa_equation)
  )
  scene:wait(2)

  -- show_four_circles
  scene:section('Four circles', { source = 16 })
  local shadow = m.Circle({ radius = sphere:get_width() / 2, stroke_color = m.WHITE, stroke_width = 1,
    fill_color = m.BLUE_E, fill_opacity = 1 })
  local radial_line = m.Line(shadow:get_center(), shadow:get_right(), { color = m.YELLOW })
  local R_label = m.Tex('R'):set_color(R_COLOR):scale(0.8)
  R_label:next_to(radial_line, m.DOWN, m.SMALL_BUFF)
  shadow:add(radial_line, R_label)
  -- Where the camera shows the sphere's centre.
  shadow:move_to(3 * m.LEFT)

  local shadows = m.VGroup()
  for _ = 1, 4 do shadows:add(shadow:copy()) end
  shadows:arrange_in_grid({ rows = 2, cols = 2, buff = m.MED_LARGE_BUFF })
  shadows:to_edge(m.RIGHT)
  local area_labels = m.VGroup()
  for _, mob in ipairs(shadows.submobjects) do
    local label = m.Tex('\\pi ', 'R', '^2'):set_color_by_tex('R', R_COLOR):scale(1.2)
    label:move_to((mob:get_center() + mob:get_top()) / 2)
    area_labels:add(label)
  end

  scene:add_fixed_in_frame_mobjects(shadow)
  scene:play(m.DrawBorderThenFill(shadow))
  local anims = {}
  for _, new_shadow in ipairs(shadows.submobjects) do
    local old_shadow = shadow:copy()
    scene:add_fixed_in_frame_mobjects(old_shadow)
    anims[#anims + 1] = m.ReplacementTransform(old_shadow, new_shadow)
  end
  scene:remove(shadow)
  scene:play(unpack(anims))
  scene:add_fixed_in_frame_mobjects(shadows, area_labels)
  scene:play(m.LaggedStartMap(function(label, o)
    o.scale = 2
    return m.FadeIn(label, o)
  end, area_labels, { lag_ratio = 0.3, run_time = 2 }))
  scene:wait()

  -- show_all_pieces
  local shadow_pieces_group = m.VGroup()
  for _, s in ipairs(shadows.submobjects) do
    local pieces = m.FacetedSurface(function(u, v)
      return { u * math.cos(2 * math.pi * v), u * math.sin(2 * math.pi * v), 0 }
    end, { resolution = { 12, 24 }, checkerboard_colors = false, fill_color = m.BLUE_E, fill_opacity = 0.5,
      stroke_width = 0.5, shade_in_3d = false })
    pieces:replace(s[1] or s)
    pieces:set_width(s:get_width() - 0.02)
    pieces:move_to(s)
    shadow_pieces_group:add(pieces)
  end
  scene:add_fixed_in_frame_mobjects(shadow_pieces_group)
  scene:play(m.FadeOut(shadows), m.FadeOut(area_labels), m.FadeIn(shadow_pieces_group))
  show_area_pieces(scene, { sphere })
  scene:wait()
  show_area_pieces(scene, shadow_pieces_group.submobjects)
  scene:wait(2)
  local all = { sphere }
  for _, p in ipairs(shadow_pieces_group.submobjects) do all[#all + 1] = p end
  unshow_area_pieces(scene, all)
  scene:wait(3)
end
